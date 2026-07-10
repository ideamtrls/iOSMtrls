import SwiftUI

extension View {
    /// Make the receiver an invisible tap target across its full bounds —
    /// used behind sheets and overlays so taps that miss the foreground
    /// content dismiss it. Typical call site is
    /// `Color.clear.imTapCatcher { ... }`. Pair with `.ignoresSafeArea()` at
    /// the call site when the catcher needs to span the full screen.
    ///
    /// Internal — presentation plumbing the package owns; overlays compose it,
    /// apps present through the `.imX` modifiers.
    func imTapCatcher(action: @escaping () -> Void) -> some View {
        contentShape(Rectangle()).onTapGesture(perform: action)
    }

    /// Auto-dismiss timer shared by the transient overlays `IMBanner` and
    /// `IMToast`: when `item` becomes non-nil the closure sleeps for its
    /// `duration`, then clears the binding. Keyed to `item?.id` so SwiftUI
    /// cancels and restarts the closure on every new item (a fresh banner/toast
    /// gets a fresh duration) and on view disappearance — no leaked task
    /// continues in the background.
    func imAutoDismiss<Item: IMTransientItem>(_ item: Binding<Item?>) -> some View {
        task(id: item.wrappedValue?.id) {
            guard let current = item.wrappedValue else { return }
            do {
                try await Task.sleep(for: current.duration)
            } catch {
                return
            }
            item.wrappedValue = nil
        }
    }

    /// Single-axis drag-to-dismiss gesture used by transient overlays
    /// (`IMBanner`, `IMToast`, `IMSheet`). Tracks drags in `direction` only —
    /// writes the signed translation into `dragOffset` while the user drags,
    /// invokes `onDismiss` if they pass `threshold`, otherwise springs the
    /// offset back to rest via the inherited `snapSpring` motion token.
    ///
    /// Caller owns the `@State var dragOffset: CGFloat`. Apply
    /// `.offset(y: dragOffset)` to the surface so the drag movement is visible.
    func imDragDismiss(
        direction: IMDragDismissDirection,
        threshold: CGFloat,
        dragOffset: Binding<CGFloat>,
        onDismiss: @escaping () -> Void
    ) -> some View {
        modifier(
            IMDragDismissModifier(
                direction: direction,
                threshold: threshold,
                dragOffset: dragOffset,
                onDismiss: onDismiss
            )
        )
    }
}

/// Modifier form of `imDragDismiss` — exists so the return-to-rest spring can
/// read the inherited `\.imTokens` motion set.
private struct IMDragDismissModifier: ViewModifier {
    /// Axis along which the drag is recognized.
    let direction: IMDragDismissDirection
    /// Translation in the dismiss direction that triggers `onDismiss`.
    let threshold: CGFloat
    /// Caller-owned state that this modifier writes to during dragging.
    /// Apply `.offset(y: dragOffset)` to the surface so movement is visible.
    @Binding var dragOffset: CGFloat
    /// Called once when the drag crosses `threshold`. When the drag commits a
    /// dismissal the modifier zeroes `dragOffset` *without animation* — so only
    /// the surface's removal transition plays. A rejected drag springs the
    /// offset home (softened to a gentle ease under Reduce Motion).
    let onDismiss: () -> Void
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.gesture(
            DragGesture()
                .onChanged { value in
                    // Direct manipulation — the surface tracks the finger 1:1.
                    // Exempt from Reduce Motion (Apple treats live drag tracking
                    // as manipulation, not motion); only the release settles.
                    let h = value.translation.height
                    switch direction {
                    case .up:   if h < 0 { dragOffset = h }
                    case .down: if h > 0 { dragOffset = h }
                    }
                }
                .onEnded { value in
                    let crossed: Bool = switch direction {
                    case .up:   value.translation.height < -threshold
                    case .down: value.translation.height > threshold
                    }
                    if crossed {
                        // Committed dismissal: hand off entirely to the removal
                        // transition. Resetting the offset here WITHOUT animation
                        // is the fix for the drag-dismiss conflict — an animated
                        // snap-back would fight the removal transition (two
                        // curves, opposite directions, on the same view).
                        onDismiss()
                        dragOffset = 0
                    } else {
                        // Rejected drag: spring the surface back to rest. Softened
                        // to the gentle `overlayFade` ease under Reduce Motion.
                        withAnimation(tokens.motion.resolved(tokens.motion.snapSpring, reduceMotion: reduceMotion)) {
                            dragOffset = 0
                        }
                    }
                }
        )
    }
}

extension AnyTransition {
    /// Presentation-edge transition for a transient overlay that collapses to a
    /// plain opacity fade under Reduce Motion. Normal motion slides the surface
    /// in from `edge` (optionally combined with a fade); Reduce Motion replaces
    /// the slide with a straight cross-dissolve so the package respects the
    /// accessibility setting without every call site branching.
    ///
    /// - Parameters:
    ///   - edge: Edge the surface slides from under normal motion.
    ///   - reduceMotion: The ambient `\.accessibilityReduceMotion` value.
    ///   - fade: Whether the normal-motion slide also fades. `IMBanner`/`IMToast`
    ///     combine slide + fade; `IMSheet` slides without a fade.
    static func imPresentationEdge(
        _ edge: Edge,
        reduceMotion: Bool,
        fade: Bool = true
    ) -> AnyTransition {
        if reduceMotion { return .opacity }
        return fade ? .move(edge: edge).combined(with: .opacity) : .move(edge: edge)
    }
}

/// An item bound to a transient overlay that dwells for a fixed time then
/// dismisses itself — `IMBanner.Item` and `IMToast.Item`. `imAutoDismiss` reads
/// `duration` to time the dwell and the `Identifiable` `id` to restart the
/// timer whenever the item changes. Internal — the two conforming items are
/// public, but the protocol is package plumbing.
protocol IMTransientItem: Identifiable, Sendable {
    /// How long the item stays up before the overlay clears the binding.
    var duration: Duration { get }
}

/// Axis a drag-to-dismiss surface uses: `.up` for top-anchored overlays
/// (`IMBanner`), `.down` for bottom-anchored ones (`IMToast`, `IMSheet`).
/// Internal — `imDragDismiss` is an internal helper consumed only by the
/// overlay primitives in this module.
enum IMDragDismissDirection {
    /// Upward drag — used by top-anchored surfaces such as `IMBanner`.
    case up
    /// Downward drag — used by bottom-anchored surfaces such as `IMToast`
    /// and `IMSheet`.
    case down
}
