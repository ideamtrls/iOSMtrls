import SwiftUI
import iOSMtrls

/// The FAB's actions grid, contextual to where the scene stands (the FAB
/// floats above the panels, so it's reachable everywhere). The open detail
/// gets `[Add to Album, Delete]` for the photo it shows; every context ends in
/// the `[Library, Albums, Exit]` nav row.
struct PhotosMenu: View {
    let model: PhotosModel
    /// Dismisses the whole scene; the root reads `\.dismiss` once.
    let onExit: () -> Void

    var body: some View {
        IMActionGrid {
            if case .detail(let id) = model.menuContext {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "rectangle.stack.badge.plus", title: "Add to Album") {
                        model.presentAddToAlbum([id])
                    },
                    IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {
                        model.confirmDelete([id])
                    }
                )
            }
            navRow
        }
    }

    private var navRow: some View {
        IMActionGridRow(
            IMActionGridButton(systemImage: "photo.on.rectangle", title: "Library") {
                model.switchTo(.library)
            },
            IMActionGridButton(systemImage: "rectangle.stack", title: "Albums") {
                model.switchTo(.albums)
            },
            IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                onExit()
            }
        )
    }
}
