import SwiftUI
import iOSMtrls

/// Overlays cover the whole screen only when they are attached to a
/// scene-root view, and a catalog example sits inside a scrolling page. So an
/// overlay example is a small "screen" view (shown in its code region), and
/// this launcher presents that screen full-screen, the way an app's own
/// scene root would host it.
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
            .fullScreenCover(isPresented: $isOpen) {
                screen
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(IMTheme.Surface.page.ignoresSafeArea())
                    .overlay(alignment: .topLeading) {
                        Button("Close Demo") { isOpen = false }
                            .buttonStyle(.imGhost)
                            .fixedSize()
                            .padding(.leading, IMTheme.Spacing.sm)
                    }
            }
    }
}
