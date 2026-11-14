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
    /// (`IMBanner`, `IMToast`, `.imSheet`). Tracks drags in `direction` only —
    /// offsets the receiver by the signed translation while the user drags,
    /// invokes `onDismiss` if they pass `threshold`, otherwise springs the
    /// offset back to rest via the inherited `snapSpring` motion token.
    /// `springsBack` also springs a drag that passed `threshold` home, for a
    /// caller whose `onDismiss` may decline to close (a sheet that asks
    /// before discarding changes).
    ///
    /// The modifier owns the drag offset and applies it to the receiver, so a
    /// drag frame re-runs only this modifier — never the presenter or the
    /// caller's content. Apply it to the presented surface (inside the
    /// `if`), so the offset is discarded with the surface and every fresh
    /// presentation starts at rest. A surface that stays in the tree while it
    /// leaves (`IMPresence`) passes `isPresented`, so one presented again
    /// before it has left springs home from where a dismissing drag let go.
    func imDragDismiss(
        direction: IMDragDismissDirection,
        threshold: CGFloat,
        springsBack: Bool = false,
        isPresented: Bool = true,
        onDismiss: @escaping () -> Void
    ) -> some View {
        modifier(
            IMDragDismissModifier(
                direction: direction,
                threshold: threshold,
                springsBack: springsBack,
                isPresented: isPresented,
                onDismiss: onDismiss
            )
        )
    }
}

/// Modifier form of `imDragDismiss` — owns the drag offset (so drag frames
/// stay scoped to this modifier's body) and reads the inherited `\.imTokens`
/// motion set for the return-to-rest spring.
private struct IMDragDismissModifier: ViewModifier {
    /// Axis along which the drag is recognized.
    let direction: IMDragDismissDirection
    /// Translation in the dismiss direction that triggers `onDismiss`.
    let threshold: CGFloat
    /// Whether a drag past `threshold` also springs the offset home after
    /// calling `onDismiss` — for a surface that may stay up (a sheet asking
    /// before it discards changes), so it settles at rest rather than
    /// staying where the finger let go.
    let springsBack: Bool
    /// Whether the surface is presented. One that leaves in the tree keeps
    /// its offset as it goes; presented again before it has left, it springs
    /// home.
    let isPresented: Bool
    /// Called once when the drag crosses `threshold`. A committed dismissal
    /// leaves the offset where the finger released it — so only the
    /// surface's exit plays, from the dragged position — unless
    /// `springsBack` is set. A rejected drag springs the offset home
    /// (softened to a gentle ease under Reduce Motion).
    let onDismiss: () -> Void
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Live drag offset, clamped to the dismiss direction. Lives with the
    /// presented surface, so a surface cleared mid-drag (auto-dismiss,
    /// external dismissal — `onEnded` never runs) takes it along and the next
    /// presentation starts at 0.
    @State private var dragOffset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            // Offset before the gesture so the translation is measured in the
            // un-offset frame — the surface tracks the finger without feedback.
            .offset(y: dragOffset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        // Direct manipulation — the surface tracks the finger 1:1.
                        // Exempt from Reduce Motion (Apple treats live drag tracking
                        // as manipulation, not motion); only the release settles.
                        // Clamped at rest, so a drag that crosses back past its
                        // start pins there and resumes tracking on the way out.
                        let h = value.translation.height
                        switch direction {
                        case .up:   dragOffset = min(0, h)
                        case .down: dragOffset = max(0, h)
                        }
                    }
                    .onEnded { value in
                        let crossed: Bool = switch direction {
                        case .up:   value.translation.height < -threshold
                        case .down: value.translation.height > threshold
                        }
                        if crossed {
                            // Committed dismissal: hand off entirely to the
                            // surface's way out. The offset is NOT reset — the
                            // surface leaves from the dragged position and the
                            // state goes with it. Any reset here would be a
                            // snap-back fighting the exit (two curves, opposite
                            // directions).
                            onDismiss()
                            // Unless the caller may keep the surface up: then it
                            // settles home exactly as a rejected drag does.
                            if springsBack { springHome() }
                        } else {
                            springHome()
                        }
                    }
            )
            .onChange(of: isPresented) { _, isPresented in
                if isPresented, dragOffset != 0 { springHome() }
            }
    }

    /// Springs the surface back to rest on `snapSpring`, softened to the
    /// gentle `overlayFade` ease under Reduce Motion.
    private func springHome() {
        withAnimation(tokens.motion.resolved(tokens.motion.snapSpring, reduceMotion: reduceMotion)) {
            dragOffset = 0
        }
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
    ///     combine slide + fade; `.imSheet` slides without a fade.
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
/// (`IMBanner`), `.down` for bottom-anchored ones (`IMToast`, `.imSheet`).
/// Internal — `imDragDismiss` is an internal helper consumed only by the
/// overlay primitives in this module.
enum IMDragDismissDirection {
    /// Upward drag — used by top-anchored surfaces such as `IMBanner`.
    case up
    /// Downward drag — used by bottom-anchored surfaces such as `IMToast`
    /// and `.imSheet`.
    case down
}
