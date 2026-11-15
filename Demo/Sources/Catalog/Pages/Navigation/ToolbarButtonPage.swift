import SwiftUI
import iOSMtrls

struct ToolbarButtonPage: View {
    static let entry = ComponentEntry(
        id: "toolbarButton",
        category: .navigation,
        title: "Toolbar Button",
        summary: "Round surface chip for toolbar actions",
        systemImage: "circle.circle",
        keywords: ["IMToolbarButton", "chip", "icon", "frosted", "frost", "IMSurfaceFill"]
    ) { ToolbarButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, loadedLayout: .fullBleed) {
            IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedOverArt {
                    BrooklynToolbar(overArt: true)
                        .padding(.vertical, IMTheme.Spacing.xl)
                }
                .padding(.horizontal, StageLayout.pageGutter)

                BrooklynToolbar()
                    .background(IMTheme.Surface.primary)
            }
        }
    }

}

// Stand-ins for your own actions.
private func compose() {}
private func goBack() {}
private func share() {}
private func delete() {}

/// A photo's toolbar: Back, the title, Share (off) and Delete. Over a photo
/// the title, which stands on the picture itself, takes the art's text.
private struct BrooklynToolbar: View {
    var overArt = false

    var body: some View {
        IMToolbar {
            IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: goBack)
        } trailing: {
            HStack(spacing: IMTheme.Spacing.sm) {
                IMToolbarButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                    .disabled(true)
                IMToolbarButton(systemImage: "trash", role: .destructive, accessibilityLabel: "Delete Photo", action: delete)
            }
        } center: {
            if overArt {
                Text("Brooklyn")
                    .font(.headline)
                    .imArtText()
            } else {
                Text("Brooklyn")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
            }
        }
    }
}
