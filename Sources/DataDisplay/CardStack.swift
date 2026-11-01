import SwiftUI

/// Direction an `IMCardStack`'s top card flew off in. Semantics are the
/// caller's job — the stack just reports which way the gesture went.
/// Top-level (rather than nested in `IMCardStack`) because the stack is
/// generic and Swift can't name a nested type of a generic without spelling
/// its type arguments; `IMCardStack.SwipeDirection` aliases it.
public enum IMCardStackSwipeDirection: Sendable, Hashable {
    case left, right
}

/// Tinder-style swipeable card stack. Renders the top item plus a couple of
/// peeks behind it; the top card is draggable and flings off on horizontal
/// swipe past a distance or velocity threshold, springing back otherwise.
///
/// Visual mechanics only — the primitive owns the gesture and stack animation
/// because that's its whole point. It works one of two ways:
///
/// - **Event mode** (`onSwipe:`): the first item is the top card. The stack
///   emits "swiped left / swiped right" and lets the caller decide what a
///   swipe means (skip, save, etc.). Remove items from your `@State` in the
///   callback to advance the stack.
/// - **Bound mode** (`currentIndex:`): the deck stays whole and the card at
///   `currentIndex` is on top. A left swipe flings it off and moves
///   `currentIndex` to the next card; a right swipe brings the previous card
///   back in from the left, over the one you swiped. Your own writes to
///   `currentIndex` animate the same way, so buttons beside the stack step
///   it too. `wraps` steps from the last card to the first and back.
///
/// Cards are forced to fill the available width and height via an internal
/// `GeometryReader` so every layer is uniform — that uniformity is what makes
/// the depth peek read as a "stack." Give the `IMCardStack` an explicit frame
/// from the outside.
///
/// Like `ForEach`, `Identifiable` items need no `id:`; pass an `id:` key path
/// for anything else.
///
/// ```
/// IMCardStack(episodes, onSwipe: { episode, _ in
///     episodes.removeAll { $0.id == episode.id }
/// }) { episode in
///     EpisodeCardView(episode: episode)
/// }
/// .frame(height: 440)
/// ```
///
/// Bound to an index, with Previous / Next buttons beside the stack:
///
/// ```
/// IMCardStack(tracks, currentIndex: $index) { track in
///     CoverView(track: track)
/// }
/// .frame(height: 320)
///
/// HStack {
///     Button("Previous") { index -= 1 }
///         .disabled(index == 0)
///     Button("Next") { index += 1 }
///         .disabled(index == tracks.count - 1)
/// }
/// .buttonStyle(.imSecondary)
/// ```
public struct IMCardStack<Item, ID, Content>: View where ID: Hashable, Content: View {

    /// Nested spelling of `IMCardStackSwipeDirection` for contexts where
    /// `IMCardStack`'s generic parameters are known.
    public typealias SwipeDirection = IMCardStackSwipeDirection

    // MARK: - Per-fling tuning
    //
    // Bespoke geometry and motion, deliberately *not* tokenized (NOTES.md
    // calls this out): the stack's physicality is tuned as one piece —
    // depth peek, tilt, commit thresholds, and the fling ease all lean on
    // each other, and shouldn't drift under theme overrides.

    /// Each card behind the top shrinks by this factor per depth step.
    private static var depthScaleFactor: Double { 0.96 }

    /// Vertical drop per depth step — what makes the layers peek out below
    /// the top card.
    private static var depthYOffset: CGFloat { 8 }

    /// Each card behind the top fades by this factor per depth step.
    private static var depthOpacityFactor: Double { 0.72 }

    /// Tilt clamp for the dragged card. Maxes out at ±12° — punchy enough
    /// to feel physical, restrained enough for the system's quiet aesthetic
    /// (Tinder uses closer to ±20°).
    private static var maxTiltDegrees: Double { 12 }

    /// Fraction of the card width at which the tilt reaches `maxTiltDegrees`.
    private static var tiltFullAtWidthFraction: CGFloat { 0.5 }

    /// Drag distance, as a fraction of width, past which release commits.
    private static var commitDistanceFraction: CGFloat { 0.25 }

    /// Predicted (velocity-driven) travel, as a fraction of width, past
    /// which a quick flick commits even on a short drag.
    private static var commitVelocityFraction: CGFloat { 0.6 }

    /// How far off-screen the flung card travels, as a fraction of width —
    /// comfortably past the edge so no corner lingers in view mid-rotation.
    private static var flingDistanceFraction: CGFloat { 1.6 }

    /// How much of the gesture's predicted vertical travel carries into the
    /// fling, so the exit follows the finger's diagonal without sailing.
    private static var flingVerticalCarry: CGFloat { 0.3 }

    /// Re-settle spring for the stack when the drawn window changes (depth
    /// promotion after a swipe, a card stepping back in).
    private static var stackSettleSpring: Animation {
        .spring(response: 0.42, dampingFraction: 0.82)
    }

    /// Snap-home spring for a drag released short of the commit thresholds.
    /// Slightly bouncier than the settle spring — the rejection should feel
    /// like elastic pulling the card back.
    private static var snapBackSpring: Animation {
        .spring(response: 0.35, dampingFraction: 0.78)
    }

    /// Fling-off ease. Ease-out (not a spring): the card is leaving, so it
    /// should decelerate off-screen, never overshoot back inward.
    private static var flingAnimation: Animation { .easeOut(duration: 0.28) }

    /// What the stack does with a swipe.
    private enum Mode {
        /// Hands each swipe to the caller.
        case event((Item, SwipeDirection) -> Void)
        /// Steps through the deck by writing `currentIndex`.
        case bound(wraps: Bool)
    }

    private let items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    private let visibleDepth: Int
    private let mode: Mode
    // The top card's index in bound mode; a constant 0 in event mode, where
    // the first item is always the top.
    @Binding private var currentIndex: Int
    private let content: (Item) -> Content

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // The current top card (and, bound, where a step from it goes), mirrored
    // from the window so a fling's completion (which captured an older copy
    // of this view) can read the live top. Never read in `body`, so writing
    // it re-renders nothing.
    @State private var liveTop: TopCard? = nil

    // Bound mode only. The window as of the last render the stack has caught
    // up with: `body` compares the window it's drawing against it to tell a
    // step back from a step forward, and `settle(on:)` advances it right
    // after, so the comparison holds for exactly one render.
    @State private var settledWindow: [ID] = []
    // The zIndex floor: up one per step back, down one per step forward, so a
    // card leaving the top (which keeps the zIndex of its last render) stays
    // above the card taking its place, and an arriving card lands above it.
    @State private var stackFloor = 0
    // The card the stack's own right swipe stepped back from, so a two-card
    // wrapping deck (where the new window reads both ways) steps back.
    @State private var swipedBackFrom: ID? = nil

    /// Creates a card stack that hands each swipe to `onSwipe`; the first
    /// item is the top card. `visibleDepth` is how many cards render at once
    /// (top plus peeks behind it) and is clamped to at least 1; items beyond
    /// it simply don't draw until the stack advances.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        visibleDepth: Int = 3,
        onSwipe: @escaping (Item, SwipeDirection) -> Void,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items: items, id: id, currentIndex: .constant(0), visibleDepth: visibleDepth, mode: .event(onSwipe), content: content)
    }

    private init(
        items: [Item],
        id: KeyPath<Item, ID>,
        currentIndex: Binding<Int>,
        visibleDepth: Int,
        mode: Mode,
        content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.idKeyPath = id
        self._currentIndex = currentIndex
        self.visibleDepth = max(1, visibleDepth)
        self.mode = mode
        self.content = content
    }

    public var body: some View {
        // Drag state lives in each card's `CardDrag`, so this body (and the
        // window arrays it builds) runs on window/size changes only — never
        // per drag frame.
        let entries = visibleEntries
        let windowIDs = entries.map(\.id)
        let step = step(to: windowIDs)
        let floor = isBound ? stackFloor + (step.map { $0 == .back ? 1 : -1 } ?? 0) : 0
        let top = topCard(of: entries)
        let releases = releases(from: top)

        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                ForEach(entries, id: \.id) { entry in
                    cardView(
                        for: entry,
                        arrives: entry.depth == 0 && step == .back,
                        zFloor: floor,
                        releases: releases,
                        width: width,
                        height: height
                    )
                }
            }
            .frame(width: width, height: height)
            // Depth promotion, insertions and removals when the window moves.
            // Softened to the gentle `overlayFade` ease under Reduce Motion.
            //
            // Keyed off the rendered window only, not the full deck: a
            // 500-card stack would otherwise map every id on each body pass
            // though only `visibleDepth` cards can move. A change inside the
            // window changes these ids and animates; one beyond it leaves the
            // window ids untouched, so nothing animates — correct, since no
            // rendered card moved.
            .animation(
                tokens.motion.resolved(Self.stackSettleSpring, reduceMotion: reduceMotion),
                value: windowIDs
            )
        }
        .onChange(of: top, initial: true) { _, top in
            liveTop = top
        }
        .onChange(of: isBound ? windowIDs : [], initial: true) { _, windowIDs in
            settle(on: windowIDs)
        }
    }

    private var isBound: Bool {
        if case .bound = mode { true } else { false }
    }

    // MARK: - Window

    private struct Entry {
        let depth: Int
        let item: Item
        let id: ID
    }

    /// The cards to draw, top first: `items.prefix(visibleDepth)` in event
    /// mode; from the clamped `currentIndex` (wrapping round to the start
    /// when `wraps`) in bound mode. When the deck is smaller than the window
    /// this is the whole deck, so it still reflects insertions/removals that
    /// bring a new peek into view; once the deck exceeds the window, edits
    /// beyond it don't touch it (and don't animate).
    private var visibleEntries: [Entry] {
        let indices = switch mode {
        case .event:
            IMCardStackWindow.indices(count: items.count, currentIndex: 0, visibleDepth: visibleDepth, wraps: false)
        case .bound(let wraps):
            IMCardStackWindow.indices(count: items.count, currentIndex: currentIndex, visibleDepth: visibleDepth, wraps: wraps)
        }
        return indices.enumerated().map { depth, index in
            let item = items[index]
            return Entry(depth: depth, item: item, id: item[keyPath: idKeyPath])
        }
    }

    /// The top card's id and, bound, the indices a step from it writes.
    private struct TopCard: Equatable {
        let id: ID
        let next: Int?
        let previous: Int?
    }

    private func topCard(of entries: [Entry]) -> TopCard? {
        guard let top = entries.first else { return nil }
        guard case .bound(let wraps) = mode else {
            return TopCard(id: top.id, next: nil, previous: nil)
        }
        let index = imClampIndex(currentIndex, count: items.count)
        return TopCard(
            id: top.id,
            next: IMCardStackWindow.next(after: index, count: items.count, wraps: wraps),
            previous: IMCardStackWindow.previous(before: index, count: items.count, wraps: wraps)
        )
    }

    /// What a release does in each direction. Event mode flings both ways
    /// and reports; bound mode flings left to the next card and settles
    /// right onto the previous one, and rejects a direction with nowhere to
    /// go.
    private func releases(from top: TopCard?) -> CardReleases {
        guard isBound else { return CardReleases(left: .fling, right: .fling) }
        return CardReleases(
            left: top?.next == nil ? .reject : .fling,
            right: top?.previous == nil ? .reject : .settle
        )
    }

    /// Bound mode: how the window being drawn moved from the settled one, or
    /// `nil` when it didn't move (or there was nothing before it).
    private func step(to windowIDs: [ID]) -> IMCardStackStep? {
        guard isBound, let settledTop = settledWindow.first, settledWindow != windowIDs else { return nil }
        return IMCardStackStep.between(settledWindow, windowIDs, preferBack: settledTop == swipedBackFrom)
    }

    /// Bound mode: catches the bookkeeping up with a window the stack just
    /// drew, which ends the arriving card's jump to its entry pose (it now
    /// settles to rest) and keeps its zIndex.
    private func settle(on windowIDs: [ID]) {
        guard isBound else { return }
        if let step = step(to: windowIDs) {
            stackFloor += step == .back ? 1 : -1
        }
        settledWindow = windowIDs
        swipedBackFrom = nil
    }

    // MARK: - Cards

    // One unconditional chain for every depth, so a promoted card keeps its
    // identity (caller state, `.task`, loaded images) and rides the settle
    // spring to the top instead of being torn down and rebuilt. `CardDrag`
    // arms the gesture and swipe actions on the top card only.
    private func cardView(
        for entry: Entry,
        arrives: Bool,
        zFloor: Int,
        releases: CardReleases,
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        let isTop = (entry.depth == 0)
        return content(entry.item)
            .frame(width: width, height: height)
            .scaleEffect(pow(Self.depthScaleFactor, Double(entry.depth)))
            .modifier(CardDrag(
                isTop: isTop,
                width: width,
                restingYOffset: CGFloat(entry.depth) * Self.depthYOffset,
                restingOpacity: pow(Self.depthOpacityFactor, Double(entry.depth)),
                releases: releases,
                stepsThroughDeck: isBound,
                arrives: arrives,
                onRelease: { direction in report(direction: direction, item: entry.item, id: entry.id) }
            ))
            // Only the top card can act, so only the top card is read.
            .accessibilityHidden(!isTop)
            .zIndex(Double(zFloor - entry.depth))
            .allowsHitTesting(isTop)
            .transition(transition(isTop: isTop, arrives: arrives, width: width))
    }

    /// Every card comes and goes with `.opacity`, except the bound top: it
    /// leaves to the left (`.opacity` under Reduce Motion), so a forward
    /// write sends it off the way a swipe would, and a card stepping back
    /// arrives by `CardDrag`'s entry pose instead of a fade. A removal is
    /// fixed at the card's last render, before the stack knows why it left,
    /// so any jump that drops the top sends it off to the left.
    private func transition(isTop: Bool, arrives: Bool, width: CGFloat) -> AnyTransition {
        guard isBound, isTop else { return .opacity }
        let departure = AnyTransition(CardDeparture(
            distance: width * Self.flingDistanceFraction,
            tilt: .degrees(-Self.maxTiltDegrees)
        ))
        return .asymmetric(
            insertion: arrives ? .identity : .opacity,
            removal: reduceMotion ? .opacity : departure
        )
    }

    /// Acts on a release once the card's own motion allows: after the fling
    /// (or the Reduce Motion fade) for a fling, at once for a settle. Shared
    /// by the drag and the VoiceOver actions so both move the stack
    /// identically.
    ///
    /// `cardID` is the card that was released. `liveTop` is `@State`, so this
    /// reads the top as of the call — if the window changed mid-fling and
    /// that card is no longer the top, the release is dropped: the caller is
    /// never handed a stale card as the "swiped" item, and the bound index
    /// never steps from a card that's gone. A bound step writes the index
    /// the live top computed, so it's always inside `0..<items.count`.
    private func report(direction: SwipeDirection, item: Item, id cardID: ID) {
        guard let top = liveTop, top.id == cardID else { return }
        switch mode {
        case .event(let onSwipe):
            onSwipe(item, direction)
        case .bound:
            switch direction {
            case .left:
                guard let next = top.next else { return }
                swipedBackFrom = nil
                currentIndex = next
            case .right:
                guard let previous = top.previous else { return }
                swipedBackFrom = cardID
                currentIndex = previous
            }
        }
    }

    // MARK: - Gesture

    /// Owns one card's drag: offset, tilt, the Reduce Motion fade-out, the
    /// entry pose of a card stepping back, the gesture and the VoiceOver
    /// actions. Its `@State` re-runs only this `body(content:)`, so a drag
    /// frame re-renders the dragged card alone — the caller's `content(item)`
    /// and the peeks behind it are left alone. The state belongs to the
    /// card's identity: once the swiped item leaves the window it goes with
    /// it, and a promoted card arrives at rest.
    private struct CardDrag: ViewModifier {
        let isTop: Bool
        let width: CGFloat
        let restingYOffset: CGFloat
        let restingOpacity: Double
        let releases: CardReleases
        /// Names the VoiceOver actions "Next" / "Previous" (bound mode)
        /// instead of "Swipe Right" / "Swipe Left".
        let stepsThroughDeck: Bool
        /// True for the one render in which a card stepping back takes the
        /// top: it jumps to the pose a left fling leaves at (transparent, at
        /// rest, under Reduce Motion), then settles from there.
        let arrives: Bool
        let onRelease: (SwipeDirection) -> Void

        @Environment(\.imTokens) private var tokens
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        @State private var dragOffset: CGSize = .zero
        // Under Reduce Motion a committed card is dismissed by fading in
        // place rather than flinging across the screen.
        @State private var isFadingOut = false

        // `Self.Content`: the stack's generic `Content` shadows
        // `ViewModifier.Content` inside this nested type.
        func body(content: Self.Content) -> some View {
            content
                .rotationEffect(rotation(for: dragOffset.width))
                .offset(x: dragOffset.width, y: restingYOffset + dragOffset.height)
                .opacity(isFadingOut ? 0 : restingOpacity)
                // The entry pose, scoped to its own modifiers: no animation on
                // the jump out (the render where `arrives` is set), the settle
                // spring on the way back to rest (the render after). Drag
                // tracking and the release motion above are untouched.
                .animation(arrives ? nil : tokens.motion.resolved(IMCardStack.stackSettleSpring, reduceMotion: reduceMotion)) { card in
                    card
                        .modifier(EntryPose(
                            progress: arrives && !reduceMotion ? 1 : 0,
                            distance: width * IMCardStack.flingDistanceFraction,
                            tilt: .degrees(-IMCardStack.maxTiltDegrees)
                        ))
                        .opacity(arrives && reduceMotion ? 0 : 1)
                }
                // Peeks keep the gesture in the chain, masked off.
                .gesture(dragGesture, including: isTop ? .all : .subviews)
                // VoiceOver can't perform the drag, so name the directions as
                // custom actions that route into the same `release` path a
                // gesture would take. There's no gesture velocity to read, so
                // predictedY is 0 and the card flings/fades from its measured
                // `width` exactly like a released swipe. Bound, each step is
                // offered only when there's a card to move to.
                .accessibilityActions {
                    if isTop {
                        if stepsThroughDeck {
                            if releases.left != .reject {
                                Button("Next") { release(.left, predictedY: 0) }
                            }
                            if releases.right != .reject {
                                Button("Previous") { release(.right, predictedY: 0) }
                            }
                        } else {
                            Button("Swipe Right") { release(.right, predictedY: 0) }
                            Button("Swipe Left") { release(.left, predictedY: 0) }
                        }
                    }
                }
        }

        /// Tilt the card toward the drag direction — see `maxTiltDegrees`
        /// and `tiltFullAtWidthFraction` for the clamp rationale.
        private func rotation(for dx: CGFloat) -> Angle {
            guard width > 0 else { return .zero }
            let normalized = max(-1, min(1, dx / (width * IMCardStack.tiltFullAtWidthFraction)))
            return .degrees(normalized * IMCardStack.maxTiltDegrees)
        }

        private var dragGesture: some Gesture {
            DragGesture()
                .onChanged { value in
                    // Direct manipulation — tracks 1:1 in every case (exempt from
                    // Reduce Motion); only the release choreography softens under RM.
                    dragOffset = value.translation
                }
                .onEnded { value in
                    let dx = value.translation.width
                    let predictedDX = value.predictedEndTranslation.width
                    let beyondDistance = abs(dx) > width * IMCardStack.commitDistanceFraction
                    let beyondVelocity = abs(predictedDX) > width * IMCardStack.commitVelocityFraction

                    if beyondDistance || beyondVelocity {
                        let direction: SwipeDirection = dx >= 0 ? .right : .left
                        release(direction, predictedY: value.predictedEndTranslation.height)
                    } else {
                        snapHome()
                    }
                }
        }

        /// Carries out what the stack handed this card for `direction`.
        private func release(_ direction: SwipeDirection, predictedY: CGFloat) {
            switch direction == .left ? releases.left : releases.right {
            case .fling:
                flingOff(direction: direction, predictedY: predictedY)
            case .settle:
                // The card springs home as it drops behind the card stepping
                // back in, which the report brings in at once.
                snapHome()
                onRelease(direction)
            case .reject:
                snapHome()
            }
        }

        /// Elastic snap home; gentle ease under RM.
        private func snapHome() {
            withAnimation(tokens.motion.resolved(IMCardStack.snapBackSpring, reduceMotion: reduceMotion)) {
                dragOffset = .zero
            }
        }

        private func flingOff(direction: SwipeDirection, predictedY: CGFloat) {
            if reduceMotion {
                // Reduce Motion: no cross-screen fling — fade the card out in place,
                // then advance the stack the moment the fade finishes. Drag tracking
                // already landed 1:1; from here it's a straight opacity dissolve, no
                // large translation. The completion fires at the fade's own end
                // (~180ms), not a hand-tuned delay, so the stack advances as soon as
                // the card is gone.
                withAnimation(tokens.motion.overlayFade) {
                    isFadingOut = true
                } completion: {
                    finish(direction)
                }
                return
            }

            let exitDistance = width * IMCardStack.flingDistanceFraction
            let target = CGSize(
                width: direction == .right ? exitDistance : -exitDistance,
                height: dragOffset.height + predictedY * IMCardStack.flingVerticalCarry
            )
            // `withAnimation(_:completion:)` fires the report exactly when the
            // fling ease finishes — the swipe is handed on (and the window
            // moves) the instant the card is fully off-screen, with no separate
            // settle delay to keep in lockstep with the animation's duration.
            withAnimation(IMCardStack.flingAnimation) {
                dragOffset = target
            } completion: {
                finish(direction)
            }
        }

        /// Hands the release up, then clears this card's drag/fade state.
        /// When the report was dropped or the card stays in the window, it
        /// returns to rest (riding the settle spring to its new depth if the
        /// window moved). When the card leaves, the reset lands on it as it
        /// goes: a bound top's departure to the left cancels it, so the card
        /// stays off-screen; under an event card's removal fade it shows as
        /// a faint drift back while the card fades out.
        private func finish(_ direction: SwipeDirection) {
            defer {
                dragOffset = .zero
                isFadingOut = false
            }
            onRelease(direction)
        }
    }
}

extension IMCardStack {
    /// Creates a card stack bound to an index: the card at `currentIndex` is
    /// on top and the deck stays whole. A left swipe flings the top card off,
    /// then moves `currentIndex` to the next card; a right swipe springs the
    /// card home and moves `currentIndex` back at once, while the previous
    /// card comes in from the left, over it. A direction with no card to
    /// move to snaps back. Writes from outside animate the same way: a step
    /// back brings the previous card in from the left, a step forward sends
    /// the top card off to the left, and anything else cross-fades.
    ///
    /// The stack only writes indices inside `0..<items.count`, and draws an
    /// out-of-range index clamped. `wraps` steps from the last card to the
    /// first and back, and draws the start of the deck behind the last card
    /// (never one card twice); a single card never steps. `visibleDepth`
    /// behaves as in `init(_:id:visibleDepth:onSwipe:content:)`.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        currentIndex: Binding<Int>,
        visibleDepth: Int = 3,
        wraps: Bool = false,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items: items, id: id, currentIndex: currentIndex, visibleDepth: visibleDepth, mode: .bound(wraps: wraps), content: content)
    }
}

extension IMCardStack where Item: Identifiable, ID == Item.ID {
    /// Creates a card stack keyed on each item's `Identifiable` id — the
    /// `ForEach(_:content:)` shape. `visibleDepth` and `onSwipe` behave as in
    /// `init(_:id:visibleDepth:onSwipe:content:)`.
    public init(
        _ items: [Item],
        visibleDepth: Int = 3,
        onSwipe: @escaping (Item, SwipeDirection) -> Void,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items, id: \.id, visibleDepth: visibleDepth, onSwipe: onSwipe, content: content)
    }

    /// Creates a bound card stack keyed on each item's `Identifiable` id.
    /// `currentIndex`, `visibleDepth` and `wraps` behave as in
    /// `init(_:id:currentIndex:visibleDepth:wraps:content:)`.
    public init(
        _ items: [Item],
        currentIndex: Binding<Int>,
        visibleDepth: Int = 3,
        wraps: Bool = false,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items, id: \.id, currentIndex: currentIndex, visibleDepth: visibleDepth, wraps: wraps, content: content)
    }
}

// MARK: - Release data

/// What releasing the top card in one direction does. The stack hands each
/// card a pair, so both modes run the one `CardDrag`.
private enum CardRelease {
    /// Fling off (fade in place under Reduce Motion), then report.
    case fling
    /// Spring home and report at once — a bound step back.
    case settle
    /// Spring home; nothing to report — a bound end with nowhere to go.
    case reject
}

private struct CardReleases {
    let left: CardRelease
    let right: CardRelease
}

/// The entry pose of a card stepping back, as one transform driven by one
/// animatable progress: 1 at the pose a left fling leaves at (tilted about
/// the card's center, then `distance` to the left), 0 at rest. A single
/// projection, not `.rotationEffect` + `.offset`: a separate offset effect
/// here loses its per-frame value to the card's own offset when that one is
/// animating too (a peek rising to the top), and the card would tilt in
/// place instead of coming in from the left.
private struct EntryPose: GeometryEffect {
    nonisolated var progress: Double
    let distance: CGFloat
    let tilt: Angle

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    nonisolated func effectValue(size: CGSize) -> ProjectionTransform {
        let center = CGAffineTransform(translationX: size.width / 2, y: size.height / 2)
        let pose = center
            .rotated(by: CGFloat(tilt.radians * progress))
            .translatedBy(x: -size.width / 2, y: -size.height / 2)
            .concatenating(CGAffineTransform(translationX: -distance * progress, y: 0))
        return ProjectionTransform(pose)
    }
}

/// A bound top card's removal: the pose a left fling leaves at, so a card
/// that leaves the top goes off to the left.
private struct CardDeparture: Transition {
    let distance: CGFloat
    let tilt: Angle

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .rotationEffect(phase.isIdentity ? .zero : tilt)
            .offset(x: phase.isIdentity ? 0 : -distance)
    }
}

// MARK: - Index math

/// The bound card stack's index rules, apart from the view so they're
/// unit-tested.
enum IMCardStackWindow {
    /// The indices the stack draws, top first: from the clamped
    /// `currentIndex`, up to `visibleDepth` cards (at least 1), continuing
    /// from the start of the deck when `wraps`, and never one card twice.
    /// Empty for an empty deck.
    static func indices(count: Int, currentIndex: Int, visibleDepth: Int, wraps: Bool) -> [Int] {
        guard count > 0 else { return [] }
        let start = imClampIndex(currentIndex, count: count)
        let available = wraps ? count : count - start
        return (0..<min(max(1, visibleDepth), available)).map { (start + $0) % count }
    }

    /// The card after `index`, wrapping from the last to the first when
    /// `wraps`; `nil` when there's nowhere to go. A single card never steps.
    static func next(after index: Int, count: Int, wraps: Bool) -> Int? {
        guard count > 1 else { return nil }
        let index = imClampIndex(index, count: count)
        if index < count - 1 { return index + 1 }
        return wraps ? 0 : nil
    }

    /// The card before `index`, wrapping from the first to the last when
    /// `wraps`; `nil` when there's nowhere to go. A single card never steps.
    static func previous(before index: Int, count: Int, wraps: Bool) -> Int? {
        guard count > 1 else { return nil }
        let index = imClampIndex(index, count: count)
        if index > 0 { return index - 1 }
        return wraps ? count - 1 : nil
    }
}

/// How a bound stack's drawn window moved, read from its ids.
enum IMCardStackStep: Equatable {
    /// The new top was the old second card.
    case forward
    /// The new second card is the old top: the new top stepped back in.
    case back
    /// Anything else (a jump, a reorder, a new deck).
    case other

    /// Reads the move from `old` to `new`. When both a step back and a step
    /// forward fit (a two-card wrapping deck), `preferBack` decides — the
    /// stack sets it only right after its own right swipe.
    static func between<ID: Equatable>(_ old: [ID], _ new: [ID], preferBack: Bool) -> IMCardStackStep {
        let isBack = new.count > 1 && old.first == new[1]
        let isForward = old.count > 1 && new.first == old[1]
        switch (isBack, isForward) {
        case (true, true): return preferBack ? .back : .forward
        case (true, false): return .back
        case (false, true): return .forward
        case (false, false): return .other
        }
    }
}

// MARK: - Previews

struct CardStackPreviewContent: View {
    struct Episode: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
    }

    @State private var episodes: [Episode] = [
        Episode(id: 1, title: "The Long Way Round", subtitle: "Episode 1 · 42 min"),
        Episode(id: 2, title: "Signals in the Noise", subtitle: "Episode 2 · 38 min"),
        Episode(id: 3, title: "Quiet Machines", subtitle: "Episode 3 · 45 min"),
        Episode(id: 4, title: "Half-Life of Ideas", subtitle: "Episode 4 · 41 min")
    ]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCardStack(episodes, onSwipe: { episode, _ in
                episodes.removeAll { $0.id == episode.id }
            }) { episode in
                RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                    .fill(IMTheme.Surface.primary)
                    .overlay(
                        VStack(spacing: IMTheme.Spacing.sm) {
                            Text(episode.title)
                                .font(.headline)
                                .foregroundStyle(IMTheme.Text.primary)
                            Text(episode.subtitle)
                                .font(.caption)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    )
                    .imElevation(.medium)
            }
            .frame(height: 360)

            Text("Swipe the top card left or right")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMCardStack") {
    CardStackPreviewContent()
}

#Preview("IMCardStack · Dark") {
    CardStackPreviewContent()
        .preferredColorScheme(.dark)
}
