import SwiftUI

// The actions overlay: a full-screen layer that surfaces "everything I can do
// here" over the current screen — a `IMBackdropBlur` (pure Gaussian blur, no
// vibrancy tint) plus the dark-mode scrim, a tap-outside / drag-down dismissal
// catcher, and a content slot the caller fills with the screen's actions
// (typically a grid of `IMActionGridButton`s). Its "paused world" chrome comes
// from the shared internal `IMModalBackdrop`.
//
// Presentation surfaces are modifier-only, so the only public entry is the
// `.imActionsOverlay(isPresented:)` modifier — the package keeps the
// present/dismiss animation and the `IMOverlayActivePreferenceKey` report
// inside itself.

extension View {
    /// Present a iOSMtrls actions overlay over the receiver. The overlay
    /// applies a `IMBackdropBlur`, a dark-mode scrim, and a tap/drag
    /// dismissal layer. `isPresented` flips to `false` when the user
    /// dismisses. Fade transition and animation are baked in. Attach to
    /// your scene-root view so the blur covers the full screen.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the way — like every iOSMtrls overlay, the
    /// actions grid takes the user's attention and never renders beneath a
    /// floating button.
    public func imActionsOverlay<C: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> C
    ) -> some View {
        modifier(IMActionsOverlayModifier(isPresented: isPresented, overlayContent: content))
    }
}

/// Modifier form of `.imActionsOverlay(isPresented:content:)`. Wraps a
/// dismissable `IMModalBackdrop` in an `if isPresented` block so the opacity
/// transition fires on present/dismiss and the `overlayFade` animation
/// token drives the timing.
private struct IMActionsOverlayModifier<C: View>: ViewModifier {
    @Binding var isPresented: Bool
    let overlayContent: () -> C
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            // Report presentation UP the tree (preference, not environment)
            // so an enclosing `.imFloatingActions` hub hides its button no
            // matter where in the scene this overlay is attached. ORed into
            // the subtree's value (`transformPreference`, not `.preference`)
            // so the reports of stacked overlay modifiers compose instead of
            // the outermost clobbering the rest.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || isPresented }
            .overlay {
                ZStack {
                    if isPresented {
                        // The whole backdrop (blur + scrim + catcher + content)
                        // fades as one, exactly as before — the content rides
                        // the group opacity, no separate content transition.
                        IMModalBackdrop(dismiss: .dismiss(onDismiss: { isPresented = false })) {
                            overlayContent()
                        }
                        .transition(.opacity)
                    }
                }
                // `overlayFade` is already a gentle ease and the transition is a
                // straight opacity fade, so this reads correctly under Reduce
                // Motion with no further softening.
                .animation(tokens.motion.overlayFade, value: isPresented)
            }
    }
}

// MARK: - Previews

private struct ActionsOverlayPreviewContent: View {
    @State private var presented = true

    var body: some View {
        ScrollView {
            VStack(spacing: IMTheme.Spacing.lg) {
                ForEach(0..<20, id: \.self) { i in
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(height: 64)
                        .overlay(
                            Text("Placeholder row \(i + 1)")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                        )
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
        .imActionsOverlay(isPresented: $presented) {
            VStack(spacing: IMTheme.Spacing.md) {
                Spacer()
                HStack(spacing: IMTheme.Spacing.md) {
                    IMActionGridButton(systemImage: "magnifyingglass", title: "Find") {}
                    IMActionGridButton(systemImage: "trash.fill",      title: "Clean", role: .destructive) {}
                    IMActionGridButton(systemImage: "gearshape.fill",  title: "Settings") {}
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.bottom, IMTheme.Spacing.xl)
            }
        }
    }
}

#Preview("IMActionsOverlay") {
    ActionsOverlayPreviewContent()
}

#Preview("IMActionsOverlay · Dark") {
    ActionsOverlayPreviewContent()
        .preferredColorScheme(.dark)
}
