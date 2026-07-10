import SwiftUI

/// Tinder-style swipeable card stack. Renders the top item plus a couple of
/// peeks behind it; the top card is draggable and flings off on horizontal
/// swipe past a distance or velocity threshold, springing back otherwise.
///
/// Visual mechanics only — the primitive owns the gesture and stack animation
/// because that's its whole point, but emits "swiped left / swiped right" via
/// `onSwipe` and lets the caller decide what a swipe means (skip, save, etc.).
/// Remove items from your `@State` in the callback to advance the stack.
///
/// Cards are forced to fill the available width and height via an internal
/// `GeometryReader` so every layer is uniform — that uniformity is what makes
/// the depth peek read as a "stack." Give the `IMCardStack` an explicit frame
/// from the outside.
///
/// ```
/// IMCardStack(episodes, id: \.id, onSwipe: { episode, _ in
///     episodes.removeAll { $0.id == episode.id }
/// }) { episode in
///     EpisodeCardView(episode: episode)
/// }
/// .frame(height: 440)
/// ```
public struct IMCardStack<Item, ID, Content>: View where ID: Hashable, Content: View {

    /// Direction the top card flew off in. Semantics are the caller's job —
    /// the primitive just reports which way the gesture went.
    public enum SwipeDirection: Sendable {
        case left, right
    }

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

    /// Re-settle spring for the stack when `items` changes (depth promotion
    /// after a swipe).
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

    private let items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    private let visibleDepth: Int
    private let onSwipe: (Item, SwipeDirection) -> Void
    private let content: (Item) -> Content

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var dragOffset: CGSize = .zero
    // Tagged with the id of the card the user picked up. When the swiped
    // item leaves `items`, dragOffset stops applying to anything (no card
    // matches the tag anymore), so the new top card renders at rest without
    // a fragile reset-in-lockstep dance.
    @State private var draggingID: ID? = nil
    // Under Reduce Motion the top card is dismissed by fading in place rather
    // than flinging across the screen; this tags the card being faded out.
    @State private var fadingOutID: ID? = nil

    /// `visibleDepth` is how many cards render at once (top plus peeks
    /// behind it) and is clamped to at least 1; items beyond it simply
    /// don't draw until the stack advances.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        visibleDepth: Int = 3,
        onSwipe: @escaping (Item, SwipeDirection) -> Void,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.idKeyPath = id
        self.visibleDepth = max(1, visibleDepth)
        self.onSwipe = onSwipe
        self.content = content
    }

    public var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                ForEach(visibleEntries, id: \.id) { entry in
                    cardView(
                        for: entry.item,
                        id: entry.id,
                        depth: entry.depth,
                        width: width,
                        height: height
                    )
                }
            }
            .frame(width: width, height: height)
            // Depth promotion after a swipe. Softened to the gentle `overlayFade`
            // ease under Reduce Motion.
            //
            // Keyed off the rendered window only (`visibleWindowIDs`), not the
            // full deck: a 500-card stack would otherwise map every id on each
            // body pass though only `visibleDepth` cards can move. Removing a
            // card inside the window changes these ids and animates the depth
            // promotion; removing one beyond the window leaves the window ids
            // untouched, so nothing animates — correct, since no rendered card
            // moved.
            .animation(
                tokens.motion.resolved(Self.stackSettleSpring, reduceMotion: reduceMotion),
                value: visibleWindowIDs
            )
        }
    }

    /// Ids of the cards currently rendered (`items.prefix(visibleDepth)`),
    /// used as the depth-settle animation key. When `items.count` is below
    /// `visibleDepth` this is the whole deck, so it still reflects tail
    /// insertions/removals that bring a new peek into view; once the deck
    /// exceeds the window, tail edits don't touch it (and don't animate).
    private var visibleWindowIDs: [ID] {
        items.prefix(visibleDepth).map { $0[keyPath: idKeyPath] }
    }

    // MARK: - Layout

    private struct Entry {
        let depth: Int
        let item: Item
        let id: ID
    }

    private var visibleEntries: [Entry] {
        items.prefix(visibleDepth).enumerated().map { offset, item in
            Entry(depth: offset, item: item, id: item[keyPath: idKeyPath])
        }
    }

    @ViewBuilder
    private func cardView(for item: Item, id cardID: ID, depth: Int, width: CGFloat, height: CGFloat) -> some View {
        let isTop = (depth == 0)
        let scale = pow(Self.depthScaleFactor, Double(depth))
        let yOffset = CGFloat(depth) * Self.depthYOffset
        // Under Reduce Motion a committed card fades in place — drop its opacity
        // to zero instead of translating it off-screen.
        let opacity = (fadingOutID == cardID) ? 0 : pow(Self.depthOpacityFactor, Double(depth))
        let isDragTarget = (draggingID == cardID)
        let translation = isDragTarget ? dragOffset : .zero
        let angle = isDragTarget ? rotation(for: dragOffset.width, width: width) : .zero

        let base = content(item)
            .frame(width: width, height: height)
            .scaleEffect(scale)
            .rotationEffect(angle)
            .offset(x: translation.width, y: yOffset + translation.height)
            .opacity(opacity)
            .zIndex(Double(-depth))
            .allowsHitTesting(isTop)

        if isTop {
            // VoiceOver can't perform the drag, so name the two directions as
            // custom actions that route into the same `flingOff` path a gesture
            // would take. There's no gesture velocity to read, so predictedY is
            // 0 and the card flings/fades from its measured `width` exactly like
            // a released swipe.
            base
                .gesture(dragGesture(width: width, topID: cardID))
                .accessibilityAction(named: "Swipe Right") {
                    flingOff(direction: .right, width: width, predictedY: 0, topID: cardID)
                }
                .accessibilityAction(named: "Swipe Left") {
                    flingOff(direction: .left, width: width, predictedY: 0, topID: cardID)
                }
        } else {
            base
        }
    }

    /// Tilt the top card toward the drag direction — see `maxTiltDegrees`
    /// and `tiltFullAtWidthFraction` for the clamp rationale.
    private func rotation(for dx: CGFloat, width: CGFloat) -> Angle {
        guard width > 0 else { return .zero }
        let normalized = max(-1, min(1, dx / (width * Self.tiltFullAtWidthFraction)))
        return .degrees(normalized * Self.maxTiltDegrees)
    }

    // MARK: - Gesture

    private func dragGesture(width: CGFloat, topID: ID) -> some Gesture {
        DragGesture()
            .onChanged { value in
                // Direct manipulation — tracks 1:1 in every case (exempt from
                // Reduce Motion); only the release choreography softens under RM.
                if draggingID == nil { draggingID = topID }
                dragOffset = value.translation
            }
            .onEnded { value in
                let dx = value.translation.width
                let predictedDX = value.predictedEndTranslation.width
                let beyondDistance = abs(dx) > width * Self.commitDistanceFraction
                let beyondVelocity = abs(predictedDX) > width * Self.commitVelocityFraction

                if beyondDistance || beyondVelocity {
                    let direction: SwipeDirection = dx >= 0 ? .right : .left
                    flingOff(
                        direction: direction,
                        width: width,
                        predictedY: value.predictedEndTranslation.height,
                        topID: topID
                    )
                } else {
                    // Rejected drag: elastic snap home; gentle ease under RM.
                    withAnimation(tokens.motion.resolved(Self.snapBackSpring, reduceMotion: reduceMotion)) {
                        dragOffset = .zero
                    }
                    draggingID = nil
                }
            }
    }

    private func flingOff(direction: SwipeDirection, width: CGFloat, predictedY: CGFloat, topID: ID) {
        if reduceMotion {
            // Reduce Motion: no cross-screen fling — fade the card out in place,
            // then advance the stack the moment the fade finishes. Drag tracking
            // already landed 1:1; from here it's a straight opacity dissolve, no
            // large translation. The completion fires at the fade's own end
            // (~180ms), not a hand-tuned delay, so the stack advances as soon as
            // the card is gone.
            withAnimation(tokens.motion.overlayFade) {
                fadingOutID = topID
            } completion: {
                report(direction: direction, topID: topID)
            }
            return
        }

        let exitDistance = width * Self.flingDistanceFraction
        let target = CGSize(
            width: direction == .right ? exitDistance : -exitDistance,
            height: dragOffset.height + predictedY * Self.flingVerticalCarry
        )
        // `withAnimation(_:completion:)` fires `report` exactly when the fling
        // ease finishes — the swipe is handed to the caller (and `items`
        // mutates) the instant the card is fully off-screen, with no separate
        // settle delay to keep in lockstep with the animation's duration.
        withAnimation(Self.flingAnimation) {
            dragOffset = target
        } completion: {
            report(direction: direction, topID: topID)
        }
    }

    /// Reports the swipe to the caller once its exit animation completes, then
    /// clears the drag/fade state for the next card. Shared by the normal fling
    /// and the Reduce Motion fade so both advance the stack identically.
    ///
    /// `topID` is the card that was flung. If `items` was mutated externally
    /// mid-fling so that card is no longer the current top, the report is
    /// dropped — the caller is never handed a stale top as the "swiped" item.
    private func report(direction: SwipeDirection, topID: ID) {
        defer {
            // The swiped item is (or already was) gone from `items`; the
            // drag/fade tags still name it but now apply to nothing. Reset for
            // the next card — this changes no visible output.
            draggingID = nil
            fadingOutID = nil
            dragOffset = .zero
        }
        guard let top = items.first, top[keyPath: idKeyPath] == topID else { return }
        onSwipe(top, direction)
    }
}

// MARK: - Previews

private struct CardStackPreviewContent: View {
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
            IMCardStack(episodes, id: \.id, onSwipe: { episode, _ in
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
