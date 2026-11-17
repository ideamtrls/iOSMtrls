import SwiftUI
import iOSMtrls

struct ToolbarButtonPage: View {
    static let entry = ComponentEntry(
        id: "toolbarButton",
        category: .navigation,
        title: "Toolbar Button",
        summary: "Round surface chip for toolbar actions",
        systemImage: "circle.circle",
        keywords: ["IMToolbarButton", "chip", "icon", "frosted", "frost", "IMSurfaceFill", "art", "backdrop", "destructive"]
    ) { ToolbarButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, loadedLayout: .fullBleed) {
            IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedOverArt {
                    BrooklynToolbar()
                        .padding(.vertical, IMTheme.Spacing.xl)
                }
                .padding(.horizontal, StageLayout.pageGutter)

                PhotoScreen()
            }
        }
    }

}

// Stand-ins for your own actions.
private func compose() {}
private func goBack() {}
private func share() {}
private func delete() {}

private let photo = catalogPhoto(.brooklyn, 800, 600)

/// The top of a photo's screen: its toolbar over the photo's blurred, washed
/// colors, then the photo itself, full width.
private struct PhotoScreen: View {
    var body: some View {
        VStack(spacing: 0) {
            BrooklynToolbar()
            IMRemoteImage(url: photo, cornerRadius: 0)
                .aspectRatio(4 / 3, contentMode: .fit)
        }
        .imArtBackdrop(url: photo)
        .clipped()
    }
}

/// A photo's toolbar: Back, the title, Share (off) and Delete. The title
/// stands on the picture itself, so it takes the art's text.
private struct BrooklynToolbar: View {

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
            Text("Brooklyn")
                .font(.headline)
                .imArtText()
        }
    }
}
