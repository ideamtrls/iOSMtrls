import SwiftUI

/// How a `IMModalBackdrop` reacts to input that misses its content.
///
/// The two states the modal overlays actually need — named instead of
/// overloading an optional closure. `.blocking` swallows input but never
/// dismisses (`.imAlert`, `.imLoadingOverlay`); `.dismiss` adds tap-outside,
/// downward-drag, and VoiceOver/keyboard escape dismissal (`.imActionsOverlay`).
enum IMModalDismissMode {
    /// Blocks input to whatever's underneath without ever dismissing — the
    /// alert (forces a yes/no) and the loading overlay (waits on async work).
    case blocking
    /// Dismisses on tap-outside, a downward drag past the dismiss threshold, or
    /// the VoiceOver / keyboard escape action.
    case dismiss(onDismiss: () -> Void)
}

/// A modal backdrop's wash toward the mode: white at `light` in light mode,
/// black at `dark` in dark mode, over the blur.
struct IMModalModeWash: Equatable {
    let light: Double
    let dark: Double
}

/// The shared "paused world" chrome every modal overlay renders under its
/// content: a pure `IMBackdropBlur` (no vibrancy tint), the dark-mode-only
/// `IMDarkScrim`, a full-screen catcher, and the `.isModal` VoiceOver trait.
///
/// **Internal.** `.imAlert`, `.imLoadingOverlay`, and `.imActionsOverlay` each
/// present it, supplying ONLY their content,
/// that content's transition, and their present animation — the backdrop
/// layers, their order and opacities, the catcher, and the modal trait live
/// here once so a change to the modal look happens in a single place.
///
/// The scaffold only exists in the tree while its overlay is presented (each
/// modifier wraps it in an `if presented`), so `.isModal` applies
/// unconditionally on the body — it's in the accessibility tree exactly when
/// the modal is up.
struct IMModalBackdrop<Content: View>: View {
    /// Gaussian blur radius passed to `IMBackdropBlur`. Defaults to the
    /// signature `IMTheme.Overlay.blurRadius` token.
    var blurRadius: CGFloat = IMTheme.Overlay.blurRadius
    /// Opacity of the dark-mode-only black scrim layered over the blur.
    /// Defaults to `IMTheme.Overlay.scrimOpacity`.
    var scrimOpacity: Double = IMTheme.Overlay.scrimOpacity
    /// A wash toward the mode in place of the scrim — white at `light` in
    /// light mode, black at `dark` in dark mode — for an overlay that sets
    /// text directly on the blur (the spotlight's title). `nil` keeps the
    /// scrim.
    var modeWash: IMModalModeWash? = nil
    /// Whether outside input dismisses the overlay, and how.
    let dismiss: IMModalDismissMode
    /// Content slot the presenting overlay fills — the alert card, the loading
    /// spinner, or a grid of `IMActionGridButton`s.
    @ViewBuilder let content: () -> Content

    @Environment(\.imTokens) private var tokens
    @Environment(\.colorScheme) private var colorScheme

    /// Drag travel before the dismissal gesture engages — high enough that
    /// stray touches don't grab the gesture away from taps on the content.
    private let dragActivationDistance: CGFloat = 24

    var body: some View {
        ZStack {
            IMBackdropBlur(radius: blurRadius)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            if let modeWash {
                (colorScheme == .dark ? Color.black.opacity(modeWash.dark) : Color.white.opacity(modeWash.light))
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            } else {
                IMDarkScrim(opacity: scrimOpacity)
            }

            catcher

            content()
        }
        // The backdrop is only in the tree while its overlay is presented, so
        // treat it as a modal for VoiceOver — content behind the blur is
        // skipped for the duration.
        .accessibilityAddTraits(.isModal)
    }

    @ViewBuilder private var catcher: some View {
        switch dismiss {
        case .blocking:
            // Blocks input to whatever's underneath while the overlay is up —
            // no dismissal, just an input wall.
            Color.clear
                .contentShape(Rectangle())
                .ignoresSafeArea()
        case .dismiss(let onDismiss):
            // Transparent dismissal layer covering the full screen. Catches
            // taps + downward drags that don't hit the explicit content, and
            // exposes the VoiceOver / keyboard escape action (the two-finger
            // Z-scrub / hardware Esc) so a modal is never a dead end for
            // assistive tech.
            Color.clear
                .imTapCatcher { onDismiss() }
                .ignoresSafeArea()
                .accessibilityAction(.escape) { onDismiss() }
                .gesture(
                    DragGesture(minimumDistance: dragActivationDistance)
                        .onEnded { value in
                            if value.translation.height > tokens.motion.dismissThreshold {
                                onDismiss()
                            }
                        }
                )
        }
    }
}
