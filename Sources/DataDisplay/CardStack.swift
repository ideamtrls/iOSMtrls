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
/// Only a horizontal drag moves the card, so a vertical swipe that starts on
/// the stack scrolls an enclosing `ScrollView`.
///
/// Visual mechanics only — the primitive owns the gesture and stack animation
/// because that's its whole point. It works one of two ways:
///
/// - **Event mode** (`onSwipe:`): the first item is the top card. The stack
///   emits "swiped left / swiped right" and lets the caller decide what a
///   swipe means (skip, save, etc.), and `accessibilityLeftAction` /
///   `accessibilityRightAction` name the two for VoiceOver. Remove items
///   from your `@State` in the callback to advance the stack.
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
/// IMCardStack(
///     episodes,
///     accessibilityLeftAction: "Skip",
///     accessibilityRightAction: "Save",
///     onSwipe: { episode, direction in
///         if direction == .right { saved.append(episode) }
///         episodes.removeAll { $0.id == episode.id }
///     }
/// ) { episode in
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

    // The commit thresholds live in `IMCardStackCommit`, apart from the
    // view so the release rule is unit-tested.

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
        /// Hands each swipe to the caller, and names the left and right
        /// swipes for VoiceOver.
        case event(onSwipe: (Item, SwipeDirection) -> Void, leftAction: String, rightAction: String)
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
    // The zIndex floor: up one per step back, down one per step forward. A
    // card removed from the window keeps the zIndex of its last render, so
    // on a step back the peek fading out at the back stays under the card
    // taking its place.
    @State private var stackFloor = 0
    // The card the stack's own right swipe stepped back from, so a two-card
    // wrapping deck (where the new window reads both ways) steps back.
    @State private var swipedBackFrom: ID? = nil
    // The lap each drawn card is on, and the next unused one. A card entering
    // the window (or going round a deck no deeper than it) starts a new lap,
    // so no identity is drawn twice. See `IMCardStackPass`.
    @State private var laps: [ID: Int] = [:]
    @State private var nextLap = 0
    // The top card as of the settled window, so it can still be drawn when
    // it leaves (a forward step can take it out of the window entirely).
    @State private var settledTop: Shown? = nil
    // Top cards that have left the window, still drawn while they fly off.
    // Each goes when its own exit animation completes.
    @State private var departures: [Departure] = []

    /// Creates a card stack that hands each swipe to `onSwipe`; the first
    /// item is the top card. `visibleDepth` is how many cards render at once
    /// (top plus peeks behind it) and is clamped to at least 1; items beyond
    /// it simply don't draw until the stack advances.
    /// `accessibilityLeftAction` and `accessibilityRightAction` name the two
    /// swipes in VoiceOver's actions rotor — say what they mean, such as
    /// "Pass" and "Like".
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        visibleDepth: Int = 3,
        accessibilityLeftAction: String = "Swipe Left",
        accessibilityRightAction: String = "Swipe Right",
        onSwipe: @escaping (Item, SwipeDirection) -> Void,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(
            items: items,
            id: id,
            currentIndex: .constant(0),
            visibleDepth: visibleDepth,
            mode: .event(onSwipe: onSwipe, leftAction: accessibilityLeftAction, rightAction: accessibilityRightAction),
            content: content
        )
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
        let window = windowIndices
        let windowIDs = window.map { items[$0][keyPath: idKeyPath] }
        let step = step(to: windowIDs)
        let pass = pass(to: windowIDs, step: step)
        let cards = cards(in: window, pass: pass)
        let floor = isBound ? stackFloor + (step.map { $0 == .back ? 1 : -1 } ?? 0) : 0
        // A card stepping back comes in from the left over the old top — or,
        // when the old top isn't drawn any more (one deep), fades in as it
        // leaves to the right.
        let entersFromLeft = step == .back && pass.leaving == nil
        let top = topCard(of: window)
        let releases = releases(from: top)
        let actions = accessibilityActions(for: releases)

        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                ForEach(cards, id: \.key) { card in
                    cardView(
                        for: card,
                        arrives: card.isTop && entersFromLeft,
                        zFloor: floor,
                        releases: releases,
                        actions: actions,
                        width: width,
                        height: height
                    )
                }
            }
            .frame(width: width, height: height)
            // Depth promotion, insertions and removals when the window moves.
            // Softened to the gentle `overlayFade` ease under Reduce Motion.
            //
            // Keyed off the drawn cards only, not the full deck: a 500-card
            // stack would otherwise map every id on each body pass though
            // only `visibleDepth` cards can move. A change inside the window
            // changes these keys and animates; one beyond it leaves them
            // untouched, so nothing animates — correct, since no drawn card
            // moved.
            .animation(
                tokens.motion.resolved(Self.stackSettleSpring, reduceMotion: reduceMotion),
                value: cards.map(\.key)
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

    /// A drawn card's identity (the item's id plus the lap it's on) and item.
    private struct Shown {
        let key: IMCardStackPass<ID>.Card
        let item: Item
    }

    /// A top card that has left the window, drawn while it flies off.
    private struct Departure {
        let shown: Shown
        let toward: SwipeDirection
    }

    /// One card the stack draws.
    private struct Entry {
        let key: IMCardStackPass<ID>.Card
        let depth: Int
        let item: Item
        /// Set on a top card that has left the window: the side it flies
        /// off to. It keeps its top pose (depth 0) as it goes.
        let leaving: SwipeDirection?

        var id: ID { key.id }
        var isTop: Bool { depth == 0 && leaving == nil }
    }

    /// The window's indices, top first: `items.prefix(visibleDepth)` in
    /// event mode; from the clamped `currentIndex` (wrapping round to the
    /// start when `wraps`) in bound mode. When the deck is smaller than the
    /// window this is the whole deck, so it still reflects
    /// insertions/removals that bring a new peek into view; once the deck
    /// exceeds the window, edits beyond it don't touch it (and don't
    /// animate). A bound window reads at least two cards, so a one-deep
    /// stack can still tell a step back from a step forward; only
    /// `visibleDepth` of them draw.
    private var windowIndices: [Int] {
        switch mode {
        case .event:
            IMCardStackWindow.indices(count: items.count, currentIndex: 0, visibleDepth: visibleDepth, wraps: false)
        case .bound(let wraps):
            IMCardStackWindow.indices(count: items.count, currentIndex: currentIndex, visibleDepth: max(2, visibleDepth), wraps: wraps)
        }
    }

    /// The cards to draw from `window`: its first `visibleDepth`, keyed as
    /// `pass` says, then the top cards flying off — the ones already going,
    /// and the old top if this render is the one it leaves in.
    private func cards(in window: [Int], pass: IMCardStackPass<ID>) -> [Entry] {
        var cards = zip(pass.cards, window).enumerated().map { depth, card in
            Entry(key: card.0, depth: depth, item: items[card.1], leaving: nil)
        }
        for departure in departures + [departure(in: pass)].compactMap({ $0 }) {
            cards.append(Entry(key: departure.shown.key, depth: 0, item: departure.shown.item, leaving: departure.toward))
        }
        return cards
    }

    /// The old top, set to fly off, when `pass` leaves it out of the window.
    private func departure(in pass: IMCardStackPass<ID>) -> Departure? {
        guard let leaving = pass.leaving, let top = settledTop, top.key == leaving else { return nil }
        return Departure(shown: top, toward: pass.leavesToward)
    }

    /// A departing card's exit finished: stop drawing it. SwiftUI may still
    /// fade its view out for a moment; its key is never drawn again, so a
    /// card coming back gets a view of its own.
    private func departed(_ key: IMCardStackPass<ID>.Card) {
        departures.removeAll { $0.shown.key == key }
    }

    /// The top card's id and, bound, the indices a step from it writes.
    private struct TopCard: Equatable {
        let id: ID
        let next: Int?
        let previous: Int?
    }

    private func topCard(of window: [Int]) -> TopCard? {
        guard let top = window.first.map({ items[$0][keyPath: idKeyPath] }) else { return nil }
        guard case .bound(let wraps) = mode else {
            return TopCard(id: top, next: nil, previous: nil)
        }
        let index = imClampIndex(currentIndex, count: items.count)
        return TopCard(
            id: top,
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

    /// The top card's VoiceOver actions, in rotor order. Event mode offers
    /// the caller's names for a right and a left swipe; bound mode offers
    /// "Next" (the left swipe) and "Previous" (the right one), each only
    /// when there's a card to move to.
    private func accessibilityActions(for releases: CardReleases) -> [CardAction] {
        switch mode {
        case .event(_, let leftAction, let rightAction):
            [CardAction(name: rightAction, direction: .right), CardAction(name: leftAction, direction: .left)]
        case .bound:
            [CardAction(name: "Next", direction: .left), CardAction(name: "Previous", direction: .right)]
                .filter { releases[$0.direction] != .reject }
        }
    }

    /// Bound mode: how the window moved from the settled one, or `nil` when
    /// the drawn cards didn't move (or there was nothing before them).
    private func step(to windowIDs: [ID]) -> IMCardStackStep? {
        guard isBound, let settledTop = settledWindow.first,
              settledWindow.prefix(visibleDepth) != windowIDs.prefix(visibleDepth) else { return nil }
        return IMCardStackStep.between(settledWindow, windowIDs, preferBack: settledTop == swipedBackFrom)
    }

    /// Which instance of each drawn card this render draws after `step`,
    /// and whether the old top leaves. Event mode never steps: it draws its
    /// window as it stands, every card on lap 0.
    private func pass(to windowIDs: [ID], step: IMCardStackStep?) -> IMCardStackPass<ID> {
        let drawn = Array(windowIDs.prefix(visibleDepth))
        return IMCardStackPass(
            from: isBound ? Array(settledWindow.prefix(visibleDepth)) : drawn,
            to: drawn,
            step: step,
            laps: laps,
            nextLap: nextLap
        )
    }

    /// Bound mode: catches the bookkeeping up with a window the stack just
    /// drew, which ends the arriving card's jump to its entry pose (it now
    /// settles to rest), keeps its zIndex and its lap, and keeps a top card
    /// that left drawn until it has flown off.
    private func settle(on windowIDs: [ID]) {
        guard isBound else { return }
        let step = step(to: windowIDs)
        let pass = pass(to: windowIDs, step: step)
        if let step {
            stackFloor += step == .back ? 1 : -1
        }
        if let departure = departure(in: pass) {
            departures.append(departure)
        }
        laps = pass.laps
        nextLap = pass.nextLap
        if let key = pass.cards.first, let index = windowIndices.first {
            settledTop = Shown(key: key, item: items[index])
        } else {
            settledTop = nil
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
        actions: [CardAction],
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        let isTop = entry.isTop
        return content(entry.item)
            .frame(width: width, height: height)
            .scaleEffect(pow(Self.depthScaleFactor, Double(entry.depth)))
            .modifier(CardDrag(
                isTop: isTop,
                width: width,
                restingYOffset: CGFloat(entry.depth) * Self.depthYOffset,
                restingOpacity: pow(Self.depthOpacityFactor, Double(entry.depth)),
                releases: releases,
                actions: actions,
                arrives: arrives,
                leaving: entry.leaving,
                onRelease: { direction in report(direction: direction, item: entry.item, id: entry.id) },
                onGone: { departed(entry.key) }
            ))
            // Only the top card can act, so only the top card is read.
            .accessibilityHidden(!isTop)
            // A top card flying off stays above the cards left in the window.
            .zIndex(Double(entry.leaving == nil ? zFloor - entry.depth : zFloor + 1))
            .allowsHitTesting(isTop)
            // A card stepping back arrives by `CardDrag`'s entry pose instead
            // of a fade.
            .transition(isBound && arrives ? .asymmetric(insertion: .identity, removal: .opacity) : .opacity)
    }

    // Every card leaves the window with `.opacity`, which only ever shows on
    // a peek: a top card that leaves (a step forward, a jump, a one-deep step
    // back) stays drawn as a departure and flies off by `CardDrag`'s exit,
    // going only once it's off. A removal transition can't send it: SwiftUI
    // removes a view with the transition it was inserted with, and a card
    // promoted to the top was inserted as a peek.

    /// The pose a fling toward `side` leaves the card at: tilted
    /// `maxTiltDegrees` toward that side about its center, then moved
    /// `flingDistanceFraction` of `width` off it. A top card leaving flies
    /// off to it, and a card stepping back comes in from the left one.
    private static func flingPose(toward side: SwipeDirection, width: CGFloat) -> FlingPose {
        let sign: Double = side == .left ? -1 : 1
        return FlingPose(
            progress: 1,
            offset: CGFloat(sign) * width * flingDistanceFraction,
            tilt: .degrees(sign * maxTiltDegrees)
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
    ///
    /// Returns whether the card leaves the top: true when a bound step's
    /// write took (the binding now reads it back), so the card's departure
    /// carries it on from where the release left it. False when the report
    /// was dropped, the binding refused the write, or in event mode, where
    /// the caller decides what a swipe does; the card then returns to rest.
    @discardableResult
    private func report(direction: SwipeDirection, item: Item, id cardID: ID) -> Bool {
        guard let top = liveTop, top.id == cardID else { return false }
        switch mode {
        case .event(let onSwipe, _, _):
            onSwipe(item, direction)
            return false
        case .bound:
            switch direction {
            case .left:
                guard let next = top.next else { return false }
                swipedBackFrom = nil
                currentIndex = next
                return currentIndex == next
            case .right:
                guard let previous = top.previous else { return false }
                swipedBackFrom = cardID
                currentIndex = previous
                return currentIndex == previous
            }
        }
    }

    // MARK: - Gesture

    /// Owns one card's drag: offset, tilt, the Reduce Motion fade-out, the
    /// entry pose of a card stepping back, the exit of a top card that left,
    /// the gesture and the VoiceOver actions. Its `@State` re-runs only this
    /// `body(content:)`, so a drag frame re-renders the dragged card alone —
    /// the caller's `content(item)` and the peeks behind it are left alone.
    /// The state belongs to the card's identity: a top card that leaves
    /// flies on from where its release left it, and a promoted card arrives
    /// at rest.
    private struct CardDrag: ViewModifier {
        let isTop: Bool
        let width: CGFloat
        let restingYOffset: CGFloat
        let restingOpacity: Double
        let releases: CardReleases
        /// The VoiceOver actions the card offers while it's on top.
        let actions: [CardAction]
        /// True for the one render in which a card stepping back takes the
        /// top: it jumps to the pose a left fling leaves at (transparent, at
        /// rest, under Reduce Motion), then settles from there.
        let arrives: Bool
        /// Set once this top card has left the window: it flies off to that
        /// side (fades out in place under Reduce Motion), then calls
        /// `onGone`.
        let leaving: SwipeDirection?
        /// Hands a release to the stack; true when the card leaves the top.
        let onRelease: (SwipeDirection) -> Bool
        let onGone: () -> Void

        @Environment(\.imTokens) private var tokens
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        @State private var dragOffset: CGSize = .zero
        // Under Reduce Motion a committed card is dismissed by fading in
        // place rather than flinging across the screen.
        @State private var isFadingOut = false
        // 0 → 1 as a top card that left the window flies off.
        @State private var exitProgress: Double = 0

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
                        .modifier(IMCardStack.flingPose(toward: .left, width: width).at(arrives && !reduceMotion ? 1 : 0))
                        .opacity(arrives && reduceMotion ? 0 : 1)
                }
                // The exit, driven by `exitProgress` from wherever the card
                // is: off the side it leaves to, or a fade under RM.
                .modifier(IMCardStack.flingPose(toward: leaving ?? .left, width: width).at(reduceMotion ? 0 : exitProgress))
                .opacity(reduceMotion ? 1 - exitProgress : 1)
                .onChange(of: leaving != nil, initial: true) { _, isLeaving in
                    guard isLeaving else { return }
                    withAnimation(tokens.motion.resolved(IMCardStack.stackSettleSpring, reduceMotion: reduceMotion)) {
                        exitProgress = 1
                    } completion: {
                        onGone()
                    }
                }
                // Only the top card takes touches (the stack turns hit
                // testing off for the rest), so only it can begin a pan.
                .gesture(dragGesture)
                // VoiceOver can't perform the drag, so name the directions as
                // custom actions that route into the same `release` path a
                // gesture would take. There's no gesture velocity to read, so
                // predictedY is 0 and the card flings/fades from its measured
                // `width` exactly like a released swipe. The card is one
                // element, so the actions sit on it once rather than on each
                // of its parts. SwiftUI lists the actions a view declares
                // last first, so they're declared in reverse to reach the
                // rotor in `actions` order.
                .accessibilityElement(children: .combine)
                .accessibilityActions {
                    if isTop {
                        ForEach(actions.reversed(), id: \.direction) { action in
                            Button(action.name) { release(action.direction, predictedY: 0) }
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

        /// Begins only on a horizontal-leaning move, so a vertical swipe that
        /// starts on the card still scrolls an enclosing `ScrollView`. Once
        /// begun it tracks both axes, so the card follows the finger and a
        /// fling keeps its diagonal.
        private var dragGesture: IMHorizontalPanGesture {
            IMHorizontalPanGesture { translation in
                // Direct manipulation — tracks 1:1 in every case (exempt from
                // Reduce Motion); only the release choreography softens under RM.
                dragOffset = translation
            } onEnded: { translation, predicted in
                if let side = IMCardStackCommit.side(dx: translation.width, predictedDX: predicted.width, width: width) {
                    release(side, predictedY: predicted.height)
                } else {
                    snapHome()
                }
            }
        }

        /// Carries out what the stack handed this card for `direction`.
        private func release(_ direction: SwipeDirection, predictedY: CGFloat) {
            switch releases[direction] {
            case .fling:
                flingOff(direction: direction, predictedY: predictedY)
            case .settle:
                // A step back, which the report makes at once. The card
                // springs home — on the stack's settle spring, which the
                // step's window change brings — as it drops behind the card
                // stepping back in, or, one deep, as it flies off to the
                // right.
                snapHome()
                _ = onRelease(direction)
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

        /// Hands the release up. A bound card that leaves the top stays
        /// where the fling left it (off-screen, or faded under RM) and its
        /// exit carries it on. Otherwise — the report was dropped, the
        /// binding refused the step, or event mode — its drag/fade state is
        /// cleared and it returns to rest (riding the settle spring to its
        /// new depth if the window moved). In event mode a card the caller
        /// removes takes that reset with it as it goes, which shows under
        /// its removal fade as a faint drift back.
        private func finish(_ direction: SwipeDirection) {
            guard !onRelease(direction) else { return }
            dragOffset = .zero
            isFadingOut = false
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
    /// forward sends the top card off to the left, and a step back brings
    /// the previous card in from the left. Any other change moves the cards
    /// that stay to their new places and fades the rest in and out, except
    /// that a top card leaving the window goes off to the left.
    ///
    /// The stack only writes indices inside `0..<items.count`, and draws an
    /// out-of-range index clamped. `wraps` steps from the last card to the
    /// first and back, and draws the start of the deck behind the last card
    /// (never one card twice); a single card never steps. In a wrapping deck
    /// no deeper than the window, the card going round from the top to the
    /// back still leaves to the left while a fresh copy fades in behind, and
    /// stepping back, the card coming round to the top comes in from the
    /// left. `visibleDepth` behaves as in
    /// `init(_:id:visibleDepth:accessibilityLeftAction:accessibilityRightAction:onSwipe:content:)`;
    /// at 1, a step back sends the top card off to the right while the
    /// previous one fades in. VoiceOver offers "Next" and "Previous", each
    /// only when there's a card to move to.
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
    /// `ForEach(_:content:)` shape. `visibleDepth`, the two action names and
    /// `onSwipe` behave as in
    /// `init(_:id:visibleDepth:accessibilityLeftAction:accessibilityRightAction:onSwipe:content:)`.
    public init(
        _ items: [Item],
        visibleDepth: Int = 3,
        accessibilityLeftAction: String = "Swipe Left",
        accessibilityRightAction: String = "Swipe Right",
        onSwipe: @escaping (Item, SwipeDirection) -> Void,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(
            items,
            id: \.id,
            visibleDepth: visibleDepth,
            accessibilityLeftAction: accessibilityLeftAction,
            accessibilityRightAction: accessibilityRightAction,
            onSwipe: onSwipe,
            content: content
        )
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

    subscript(direction: IMCardStackSwipeDirection) -> CardRelease {
        direction == .left ? left : right
    }
}

/// A VoiceOver action on the top card: what it's called, and the swipe it
/// performs.
private struct CardAction {
    let name: String
    let direction: IMCardStackSwipeDirection
}

/// The pose a fling leaves a card at, as one transform driven by one
/// animatable progress: 1 tilted by `tilt` about the card's center, then
/// moved `offset` sideways; 0 at rest. A card stepping back comes in from
/// the left one, and a top card that left flies off to either. A single
/// projection, not `.rotationEffect` + `.offset`: a separate offset effect
/// loses its per-frame value to the card's own offset when that one is
/// animating too (a peek rising to the top, a dragged card springing home
/// as it goes), and the card would tilt in place instead of moving.
private struct FlingPose: GeometryEffect {
    nonisolated var progress: Double
    let offset: CGFloat
    let tilt: Angle

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    /// The same pose at `progress`.
    nonisolated func at(_ progress: Double) -> FlingPose {
        FlingPose(progress: progress, offset: offset, tilt: tilt)
    }

    nonisolated func effectValue(size: CGSize) -> ProjectionTransform {
        let center = CGAffineTransform(translationX: size.width / 2, y: size.height / 2)
        let pose = center
            .rotated(by: CGFloat(tilt.radians * progress))
            .translatedBy(x: -size.width / 2, y: -size.height / 2)
            .concatenating(CGAffineTransform(translationX: offset * progress, y: 0))
        return ProjectionTransform(pose)
    }
}

// MARK: - Release rule

/// Whether a released drag commits, and to which side. The predicted end
/// (the travel plus the velocity's coast) picks the side: the pan counts
/// from where it began, so a quick flick can end with next to no travel,
/// and only its velocity says which way it went. The release then commits
/// only past a threshold on that side — travel past `distanceFraction` of
/// the width, or a predicted end past `velocityFraction` of it — so a drag
/// that reverses before lift commits only if it clears its new side, and
/// otherwise snaps home.
enum IMCardStackCommit {
    /// Drag distance, as a fraction of width, past which a release commits.
    static let distanceFraction: CGFloat = 0.25

    /// Predicted (velocity-driven) travel, as a fraction of width, past
    /// which a quick flick commits even on a short drag.
    static let velocityFraction: CGFloat = 0.6

    /// The side a release with travel `dx` and predicted end `predictedDX`
    /// on a card `width` wide commits to, or `nil` to snap home.
    static func side(dx: CGFloat, predictedDX: CGFloat, width: CGFloat) -> IMCardStackSwipeDirection? {
        let side: IMCardStackSwipeDirection = predictedDX >= 0 ? .right : .left
        let sign: CGFloat = side == .right ? 1 : -1
        let beyondDistance = dx * sign > width * distanceFraction
        let beyondVelocity = predictedDX * sign > width * velocityFraction
        return beyondDistance || beyondVelocity ? side : nil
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

/// Which instance of each card a bound stack draws after a step, and
/// whether the old top leaves. A card keeps its identity while it stays in
/// the drawn window. Each time a card enters the window it starts a new lap,
/// taken from a counter that only goes up, so **no identity is ever drawn
/// twice**: a card coming back can never meet a view of its own that is
/// still on its way out (a departure flying off, or one SwiftUI is still
/// fading out after it went), which would hand it that view's `@State`. A
/// card going round between the top and the back of a deck no deeper than
/// the window starts a new lap too, without leaving: on a step forward its
/// old instance leaves the top the way any top card does (flying off to the
/// left) while the new one fades in at the back, and on a step back the old
/// instance fades from the back while the new one comes in on top.
struct IMCardStackPass<ID: Hashable> {
    /// A drawn card's identity: its id and the lap it's on.
    struct Card: Hashable {
        let id: ID
        let lap: Int
    }

    /// The drawn window, top first.
    let cards: [Card]
    /// The old top, when it isn't among `cards` any more: the stack flies it
    /// off toward `leavesToward`. `nil` when it stays drawn.
    let leaving: Card?
    /// Right on a step back (only a one-deep stack's old top leaves then),
    /// left otherwise.
    let leavesToward: IMCardStackSwipeDirection
    /// The laps to carry into the next render, for the drawn cards only.
    let laps: [ID: Int]
    /// The lap the next card to enter (or go round) starts.
    let nextLap: Int

    /// The pass for `step` from the drawn window `old` to `new`, given the
    /// laps the drawn cards are on and the next unused lap. A card in both
    /// windows keeps its lap (0 when it has none, as in event mode, which
    /// passes the same window twice); every other card in `new` takes the
    /// next lap.
    init(from old: [ID], to new: [ID], step: IMCardStackStep?, laps: [ID: Int], nextLap: Int) {
        let wentRound: ID? = switch step {
        case .forward?: old.first.flatMap { new.dropFirst().contains($0) ? $0 : nil }
        case .back?: new.first.flatMap { old.dropFirst().contains($0) ? $0 : nil }
        default: nil
        }
        var carried: [ID: Int] = [:]
        var next = nextLap
        for id in new {
            if old.contains(id), id != wentRound {
                carried[id] = laps[id] ?? 0
            } else {
                carried[id] = next
                next += 1
            }
        }
        let cards = new.map { Card(id: $0, lap: carried[$0] ?? 0) }
        let oldTop = old.first.map { Card(id: $0, lap: laps[$0] ?? 0) }
        self.cards = cards
        self.leaving = oldTop.flatMap { cards.contains($0) ? nil : $0 }
        self.leavesToward = step == .back ? .right : .left
        self.laps = carried
        self.nextLap = next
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
