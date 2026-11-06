import SwiftUI
import iOSMtrls

struct ActionsOverlayPage: View {
    static let entry = ComponentEntry(
        id: "actionsOverlay",
        category: .overlays,
        title: "Actions Overlay",
        summary: "Blurred layer holding a grid of actions",
        systemImage: "square.grid.3x3.fill",
        keywords: ["imActionsOverlay", "IMActionGrid", "IMActionGridRow", "IMActionGridButton", "share sheet", "blur", "scrim"]
    ) { ActionsOverlayPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            OverlayDemoLauncher("Open Actions Demo") { ShareActionsScreen() }
        } loaded: {
            OverlayDemoLauncher("Open Photo Actions Demo") { PhotoActionsScreen() }
        }
    }

}

private struct ShareActionsScreen: View {
    @State private var showsActions = false

    var body: some View {
        Button("Share") { showsActions = true }
            .buttonStyle(.imPrimary)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .imActionsOverlay(isPresented: $showsActions) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "message", title: "Message") { showsActions = false },
                    IMActionGridButton(systemImage: "envelope", title: "Mail") { showsActions = false },
                    IMActionGridButton(systemImage: "link", title: "Copy Link") { showsActions = false }
                )
                IMActionGridRow(
                    IMActionGridButton(systemImage: "airplayaudio", title: "AirPlay") { showsActions = false },
                    IMActionGridButton(systemImage: "square.and.arrow.down", title: "Save") { showsActions = false },
                    IMActionGridButton(systemImage: "printer", title: "Print") { showsActions = false }
                )
            }
        }
    }
}

private struct PhotoActionsScreen: View {
    @State private var showsActions = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMRemoteImage(
                url: URL(string: "https://picsum.photos/seed/orchard/800"),
                cornerRadius: IMTheme.Radius.lg,
                accessibilityLabel: "An orchard at dusk"
            )
            .frame(height: 320)
            Button("Photo Actions") { showsActions = true }
                .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imActionsOverlay(isPresented: $showsActions) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "heart", title: "Favorite", active: true) { showsActions = false },
                    IMActionGridButton(systemImage: "rectangle.stack.badge.plus", title: "Add to Album") { showsActions = false }
                )
                IMActionGridRow(
                    IMActionGridButton(systemImage: "crop", title: "Crop") { showsActions = false },
                    IMActionGridButton(systemImage: "slider.horizontal.3", title: "Adjust") { showsActions = false },
                    IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) { showsActions = false }
                )
            }
        }
    }
}
