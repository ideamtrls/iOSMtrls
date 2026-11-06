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
            ShowActions()
        } loaded: {
            PhotoActions()
        }
    }

}

private struct ShowActions: View {
    @State private var overlay = CatalogOverlay()
    @State private var showsActions = false

    var body: some View {
        Button("Show Actions") { overlay.show { showsActions = true } }
            .buttonStyle(.imPrimary)
            .catalogOverlay(overlay, isActive: showsActions) {
                Color.clear.imActionsOverlay(isPresented: $showsActions) {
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
}

/// A photo over its Photo Actions button; the actions come up over the blur.
private struct PhotoActions: View {
    @State private var overlay = CatalogOverlay()
    @State private var showsActions = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMRemoteImage(
                url: catalogPhoto("orchard", 800, 692),
                cornerRadius: IMTheme.Radius.lg,
                accessibilityLabel: "An orchard at dusk"
            )
            .frame(height: 320)
            Button("Photo Actions") { overlay.show { showsActions = true } }
                .buttonStyle(.imPrimary)
        }
        .catalogOverlay(overlay, isActive: showsActions) {
            Color.clear.imActionsOverlay(isPresented: $showsActions) {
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
}
