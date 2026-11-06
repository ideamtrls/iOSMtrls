import SwiftUI
import iOSMtrls

struct ToolbarButtonPage: View {
    static let entry = ComponentEntry(
        id: "toolbarButton",
        category: .navigation,
        title: "Toolbar Button",
        summary: "Round surface chip for toolbar actions",
        systemImage: "circle.circle",
        keywords: ["IMToolbarButton", "chip", "icon"]
    ) { ToolbarButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, loadedLayout: .fullBleed) {
            IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
        } loaded: {
            IMToolbar(title: "Brooklyn") {
                IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: goBack)
            } trailing: {
                HStack(spacing: IMTheme.Spacing.sm) {
                    IMToolbarButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                        .disabled(true)
                    IMToolbarButton(systemImage: "trash", role: .destructive, accessibilityLabel: "Delete Photo", action: delete)
                }
            }
            .background(IMTheme.Surface.primary)
        }
    }

}

// Stand-ins for your own actions.
private func compose() {}
private func goBack() {}
private func share() {}
private func delete() {}
