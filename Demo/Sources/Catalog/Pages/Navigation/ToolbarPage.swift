import SwiftUI
import iOSMtrls

struct ToolbarPage: View {
    static let entry = ComponentEntry(
        id: "toolbar",
        category: .navigation,
        title: "Toolbar",
        summary: "Floating action strip with a centered title",
        systemImage: "menubar.rectangle",
        keywords: ["IMToolbar", "navigation bar", "header", "title bar", "leading", "trailing", "center"]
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
            IMToolbar {
                IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: goBack)
            } trailing: {
                HStack(spacing: IMTheme.Spacing.sm) {
                    IMToolbarButton(systemImage: "magnifyingglass", accessibilityLabel: "Search", action: search)
                    IMToolbarButton(systemImage: "ellipsis", accessibilityLabel: "More", action: openMenu)
                }
            } center: {
                VStack(spacing: 0) {
                    Text("Now Playing")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Recently Added")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            .background(IMTheme.Surface.primary)
        }
    }

}

// Stand-ins for your own actions.
private func openMenu() {}
private func compose() {}
private func goBack() {}
private func search() {}
