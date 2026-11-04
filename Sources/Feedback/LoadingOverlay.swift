import SwiftUI

/// Full-screen blocking spinner for "don't let the user touch anything while
/// this completes" moments — a save, an upload, an account creation step. A
/// `IMBackdropBlur` covers the underlying view; an invisible tap-catcher blocks
/// input; a centered card hosts the spinner and its caption ("Loading" with no message).
///
/// No dismissal gesture — the caller controls `isPresented` by setting it back
/// to `false` when the async work finishes. Attach `.imLoadingOverlay(...)` to
/// your scene-root view so the blur covers the whole screen.
extension View {
    /// Present a full-screen blocking loading overlay over the receiver while
    /// `isPresented` is `true`. Caller manages `isPresented` — there is no
    /// user-driven dismissal.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the way — overlays take the user's
    /// attention and always render above a floating hub.
    public func imLoadingOverlay(
        isPresented: Binding<Bool>,
        message: String? = nil
    ) -> some View {
        modifier(
            IMLoadingOverlayModifier(
                isPresented: isPresented,
                message: message
            )
        )
    }
}

/// Modifier that applies the loading overlay. Separate from the public
/// `View` extension so the spinner card and tap-blocker can read the
/// inherited `\.imTokens` spacing without threading them through the call
/// site.
private struct IMLoadingOverlayModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String?
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            // Report presentation UP the tree so an enclosing
            // `.imFloatingActions` hub moves its button out of the way. ORed
            // into the subtree's value (`transformPreference`) so stacked
            // overlay modifiers' reports compose.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || isPresented }
            .overlay {
                ZStack {
                    if isPresented {
                        // `.blocking` — the catcher swallows all input; unlike
                        // sheets and action overlays the loading overlay is
                        // mandatory while it's up.
                        IMModalBackdrop(dismiss: .blocking) {
                            ProgressView {
                                if let message {
                                    Text(message)
                                } else {
                                    Text("Loading")
                                }
                            }
                            .progressViewStyle(.imSpinner)
                            .padding(.horizontal, tokens.spacing.xl)
                        }
                        // Whole backdrop (blur + scrim + catcher + spinner)
                        // fades as one; the `.isModal` trait lives on
                        // `IMModalBackdrop`, applied exactly while it's up.
                        .transition(.opacity)
                    }
                }
                // `overlayFade` + opacity already read correctly under Reduce
                // Motion, so no resolver is needed here.
                .animation(tokens.motion.overlayFade, value: isPresented)
            }
    }
}

// MARK: - Previews

struct LoadingOverlayPreviewContent: View {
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
        .imLoadingOverlay(isPresented: $presented, message: "Saving…")
    }
}

#Preview("IMLoadingOverlay") {
    LoadingOverlayPreviewContent()
}

#Preview("IMLoadingOverlay · Dark") {
    LoadingOverlayPreviewContent()
        .preferredColorScheme(.dark)
}
