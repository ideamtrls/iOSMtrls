import SwiftUI
import iOSMtrls

struct ToolbarPage: View {
    static let entry = ComponentEntry(
        id: "toolbar",
        category: .navigation,
        title: "Toolbar",
        summary: "Floating action strip with a centered title",
        systemImage: "menubar.rectangle",
        keywords: ["IMToolbar", "navigation bar", "header", "title bar", "leading", "trailing", "center", "frosted", "frost", "IMSurfaceFill"]
    ) { ToolbarPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed, loadedLayout: .fullBleed) {
            IMToolbar(title: "Inbox") {
                IMToolbarButton(systemImage: "line.3.horizontal", accessibilityLabel: "Menu", action: openMenu)
            } trailing: {
                IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
            }
            .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedOverArt {
                    NowPlayingToolbar(overArt: true)
                        .padding(.vertical, IMTheme.Spacing.xl)
                }
                .padding(.horizontal, StageLayout.pageGutter)

                NowPlayingToolbar()
                    .background(IMTheme.Surface.primary)
            }
        }
    }

}

// Stand-ins for your own actions.
private func openMenu() {}
private func compose() {}
private func goBack() {}
private func search() {}

/// A player's toolbar: Back, a two-line title, Search and More.
private struct NowPlayingToolbar: View {
    var overArt = false

    var body: some View {
        IMToolbar {
            IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: goBack)
        } trailing: {
            HStack(spacing: IMTheme.Spacing.sm) {
                IMToolbarButton(systemImage: "magnifyingglass", accessibilityLabel: "Search", action: search)
                IMToolbarButton(systemImage: "ellipsis", accessibilityLabel: "More", action: openMenu)
            }
        } center: {
            if overArt {
                // On the photo itself, the title takes the art's text.
                VStack(spacing: 0) {
                    Text("Now Playing")
                        .font(.headline)
                    Text("Recently Added")
                        .font(.caption)
                }
                .imArtText()
            } else {
                VStack(spacing: 0) {
                    Text("Now Playing")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Recently Added")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        }
    }
}
