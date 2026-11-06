import SwiftUI
import iOSMtrls

struct ActionGridPage: View {
    static let entry = ComponentEntry(
        id: "actionGrid",
        category: .actions,
        title: "Action Grid",
        summary: "Bottom-anchored rows of two to four tiles",
        systemImage: "square.grid.2x2",
        keywords: ["IMActionGrid", "IMActionGridRow", "IMActionGridButton", "menu", "tiles", "imActionsOverlay", "FAB menu", "arity"]
    ) { ActionGridPage() }

    var body: some View {
        // The grid carries its own side and bottom insets and floats its own
        // tiles, so its preview runs edge to edge (`.wide`), the way it spans
        // a screen.
        ComponentPage(Self.entry, previewLayout: .wide) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "square.and.pencil", title: "Compose", action: compose),
                    IMActionGridButton(systemImage: "magnifyingglass", title: "Search", action: search)
                )
                IMActionGridRow(
                    IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed", action: openFeed),
                    IMActionGridButton(systemImage: "bell", title: "Alerts", action: openAlerts),
                    IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit", action: signOut)
                )
            }
        } loaded: {
            ShowMenu()
        }
    }

}

// Stand-ins for your own actions.
private func compose() {}
private func search() {}
private func openFeed() {}
private func openAlerts() {}
private func signOut() {}

/// A full menu of tiles in rows of two to four, over the blur.
private struct ShowMenu: View {
    @State private var overlay = CatalogOverlay()
    @State private var showsMenu = false

    var body: some View {
        Button("Show Menu") {
            overlay.show { showsMenu = true }
        }
        .buttonStyle(.imPrimary)
        .catalogOverlay(overlay, isActive: showsMenu) {
            Color.clear.imActionsOverlay(isPresented: $showsMenu) {
                IMActionGrid {
                    IMActionGridRow(
                        tile("pin", "Pin"),
                        tile("plus.square.on.square", "Duplicate"),
                        tile("square.and.arrow.up", "Share"),
                        tile("archivebox", "Archive")
                    )
                    IMActionGridRow(
                        tile("square.and.pencil", "Compose", action: compose),
                        tile("magnifyingglass", "Search", action: search),
                        tile("bell", "Alerts", action: openAlerts)
                    )
                    IMActionGridRow(
                        tile("list.bullet.rectangle", "Feed", action: openFeed),
                        tile("rectangle.portrait.and.arrow.right", "Exit", action: signOut)
                    )
                }
            }
        }
    }

    /// A tile that closes the menu, then runs its action: tiles don't close
    /// the overlay themselves.
    private func tile(_ systemImage: String, _ title: String, action: @escaping () -> Void = {}) -> IMActionGridButton<IMActionGridButtonStringLabel> {
        IMActionGridButton(systemImage: systemImage, title: title) {
            showsMenu = false
            action()
        }
    }
}
