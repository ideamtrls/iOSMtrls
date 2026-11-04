import SwiftUI
import iOSMtrls

/// The FAB's actions grid, contextual to where the scene stood when it
/// opened (`model.menuState` is frozen at that moment, so the rows hold still
/// while the menu fades out under the action it ran). Select mode gets the
/// batch rows; the open detail gets `[Info, Favorite]` over `[Add to Album,
/// Delete]` for the photo it shows; an open album gets `[Select, Delete Album]`; the Library root leads
/// its nav row with Select; every context ends in the `[Library, Albums,
/// Exit]` nav row.
struct PhotosMenu: View {
    let model: PhotosModel
    /// Dismisses the whole scene; the root reads `\.dismiss` once.
    let onExit: () -> Void

    var body: some View {
        let state = model.menuState

        IMActionGrid {
            switch state.context {
            case .detail(let id):
                IMActionGridRow(
                    IMActionGridButton(systemImage: "info.circle", title: "Info") {
                        model.showInfo(id)
                    },
                    IMActionGridButton(
                        systemImage: state.allFavorites ? "heart.fill" : "heart",
                        title: "Favorite",
                        active: state.allFavorites
                    ) {
                        model.toggleFavorite([id])
                    }
                )
                IMActionGridRow(
                    IMActionGridButton(systemImage: "rectangle.stack.badge.plus", title: "Add to Album") {
                        model.presentAddToAlbum([id])
                    }
                    .disabled(!state.hasAlbums),
                    IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {
                        model.confirmDelete([id])
                    }
                )
                navRow
            case .selecting:
                batchRows(state)
                navRow
            case .library:
                IMActionGridRow(
                    IMActionGridButton(systemImage: "checkmark.circle", title: "Select") {
                        model.beginSelecting(.library)
                    }
                    .disabled(!state.hasShownPhotos),
                    IMActionGridButton(systemImage: "photo.on.rectangle", title: "Library", active: model.rootView == .library) {
                        model.switchTo(.library)
                    },
                    IMActionGridButton(systemImage: "rectangle.stack", title: "Albums", active: model.rootView == .albums) {
                        model.switchTo(.albums)
                    },
                    exitButton
                )
            case .album(let id):
                IMActionGridRow(
                    IMActionGridButton(systemImage: "checkmark.circle", title: "Select") {
                        model.beginSelecting(.album(id))
                    }
                    .disabled(!state.hasShownPhotos),
                    IMActionGridButton(systemImage: "trash", title: "Delete Album", role: .destructive) {
                        model.confirmDeleteAlbum(id)
                    }
                )
                navRow
            case .albums:
                navRow
            }
        }
    }

    @ViewBuilder
    private func batchRows(_ state: PhotosMenuState) -> some View {
        let ids = model.orderedSelection
        IMActionGridRow(
            IMActionGridButton(systemImage: "rectangle.stack.badge.plus", title: "Add to Album") {
                model.presentAddToAlbum(ids)
            }
            .disabled(!state.hasSelection || !state.hasAlbums),
            IMActionGridButton(
                systemImage: state.allFavorites ? "heart.fill" : "heart",
                title: "Favorite",
                active: state.allFavorites
            ) {
                model.toggleFavorite(ids)
            }
            .disabled(!state.hasSelection)
        )
        IMActionGridRow(
            IMActionGridButton(
                systemImage: "checkmark.circle.fill",
                title: state.allSelected ? "Deselect All" : "Select All"
            ) {
                model.toggleSelectAll()
            }
            .disabled(!state.hasShownPhotos),
            IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {
                model.confirmDelete(ids)
            }
            .disabled(!state.hasSelection)
        )
    }

    private var navRow: some View {
        IMActionGridRow(
            IMActionGridButton(systemImage: "photo.on.rectangle", title: "Library", active: model.rootView == .library) {
                model.switchTo(.library)
            },
            IMActionGridButton(systemImage: "rectangle.stack", title: "Albums", active: model.rootView == .albums) {
                model.switchTo(.albums)
            },
            exitButton
        )
    }

    private var exitButton: IMActionGridButton<IMActionGridButtonStringLabel> {
        IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
            onExit()
        }
    }
}
