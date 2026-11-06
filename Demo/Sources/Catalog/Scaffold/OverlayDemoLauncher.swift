import SwiftUI
import iOSMtrls

/// The way the catalog demos a screen-level overlay (`.imBanner`, `.imToast`,
/// `.imLoadingOverlay`, `.imSheet`, `.imAlert`, `.imActionsOverlay`).
///
/// Those overlays cover the screen only when they sit on a scene-root view,
/// and a page's demos sit inside a scrolling page. So an overlay demo is a
/// small "screen" view whose root carries the real modifier, and this launcher presents it
/// full-screen, the way an app's scene root hosts it:
///
/// ```swift
/// ComponentPage(Self.entry, …) {
///     OverlayDemoLauncher("Open Banner Demo") { SaveChangesScreen() }
/// } loaded: {
///     OverlayDemoLauncher("Open Inbox Demo") { InboxScreen() }
/// }
/// …
/// private struct SaveChangesScreen: View {
///     @State private var banner: IMBanner.Item?
///
///     var body: some View {
///         Button("Save Changes") { banner = IMBanner.Item(…) }
///             .buttonStyle(.imPrimary)
///             .frame(maxWidth: .infinity, maxHeight: .infinity)
///             .imBanner(item: $banner)
///     }
/// }
/// ```
///
/// The screen gets the page substrate and a Close Demo button in its top
/// leading corner. The button steps aside while any overlay is up — it reads
/// `IMOverlayActivePreferenceKey`, the same signal the floating action hub
/// uses — so it never sits on top of the overlay being shown. Each
/// presentation starts the screen with fresh state.
///
/// `-catalogPresent preview` (or `loaded`) opens the matching launcher's
/// screen on launch.
struct OverlayDemoLauncher<Screen: View>: View {
    private let title: String
    private let screen: Screen
    @State private var isOpen = false

    init(_ title: String = "Try It", @ViewBuilder screen: () -> Screen) {
        self.title = title
        self.screen = screen()
    }

    var body: some View {
        Button(title) { isOpen = true }
            .buttonStyle(.imSecondary)
            .catalogAutoPresent($isOpen)
            .fullScreenCover(isPresented: $isOpen) {
                screen
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(IMTheme.Surface.page.ignoresSafeArea())
                    .overlayPreferenceValue(IMOverlayActivePreferenceKey.self, alignment: .topLeading) { overlayIsUp in
                        if !overlayIsUp {
                            Button("Close Demo") { isOpen = false }
                                .buttonStyle(.imGhost)
                                .fixedSize()
                                .padding(.leading, IMTheme.Spacing.sm)
                        }
                    }
                    // A cover is a fresh presentation context; re-apply the
                    // inspection settings, as the Showcase cover does.
                    .catalogInspection()
            }
    }
}

extension View {
    /// Debug hook for screenshots: sets `isPresented` to `true` shortly after
    /// this view appears when `-catalogPresent` names its section (`preview`
    /// or `loaded`). At most one demo per launch.
    ///
    /// For catalog-owned demo views (`OverlayDemoLauncher`, a page's preview
    /// scene).
    func catalogAutoPresent(_ isPresented: Binding<Bool>) -> some View {
        modifier(AutoPresentModifier(isPresented: isPresented))
    }
}

private struct AutoPresentModifier: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(\.catalogTarget) private var target

    func body(content: Content) -> some View {
        content.task {
            guard LaunchOptions.claimPresentation(for: target) else { return }
            // Let the push and any `-catalogScrollTo` jump settle first.
            try? await Task.sleep(for: .milliseconds(800))
            isPresented = true
        }
    }
}
