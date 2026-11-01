import SwiftUI
import iOSMtrls

/// Photos — a photo library. One `@Observable` `PhotosModel` owns the photos,
/// the albums, navigation, select mode, and every overlay. A
/// `NavigationStack` on the model's `path` roots the Library and Albums views
/// (swapped instantly from the FAB); an album and the photo detail push as
/// `.imPanelChrome` panels, with the native back chip and edge swipe.
///
/// The toast, the sheet, the alert, and the `.imFloatingActions` hub attach on
/// the stack, so they cover the pushed panels and the FAB floats above them,
/// fading out of the way while any overlay, or its own menu, is up.
public struct PhotosScene: View {
    @State private var model = PhotosModel()
    @State private var fabOffset: CGSize = .zero
    /// Read once at the scene root, so the Exit tile dismisses the whole
    /// scene. A dismiss read inside a pushed panel would pop the panel.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        @Bindable var model = model

        NavigationStack(path: $model.path) {
            rootContent
                .navigationDestination(for: PhotosRoute.self) { route in
                    destination(route)
                }
                // The root views carry their own page headers; pushed panels
                // hide the bar again through `imPanelChrome`.
                .toolbar(.hidden, for: .navigationBar)
        }
        .imToast(item: $model.toast)
        .imSheet(isPresented: $model.showingAlbumSheet, height: .content, title: "Add to Album") {
            PhotosAlbumSheet(model: model)
        }
        // After the sheets, so the alert covers them.
        .imAlert(item: $model.alert)
        .imFloatingActions(
            isPresented: $model.showingMenu,
            offset: $fabOffset,
            accessibilityLabel: "Actions"
        ) {
            PhotosMenu(model: model, onExit: { dismiss() })
        }
        .task { await model.finishLoading() }
    }

    // MARK: - Stack root

    private var rootContent: some View {
        ZStack {
            IMTheme.Surface.page.ignoresSafeArea()

            switch model.rootView {
            case .library:
                PhotosLibraryView(model: model)
            case .albums:
                PhotosAlbumsView(
                    albums: model.albums,
                    coverPhoto: model.cover(of:),
                    onOpen: model.openAlbum
                )
            }
        }
    }

    // MARK: - Pushed panels

    @ViewBuilder
    private func destination(_ route: PhotosRoute) -> some View {
        @Bindable var model = model

        switch route {
        case .album(let id):
            albumPanel(id)
        case .detail(let ids):
            // The detail supplies its own panel chrome, so its title follows
            // the carousel and its backdrop runs behind the bar.
            PhotoDetailView(
                ids: ids,
                photos: model.photos,
                index: $model.detailIndex,
                onToggleFavorite: { model.toggleFavorite([$0]) }
            )
        }
    }

    /// An album's grid. The panel chrome is transparent, so the panel brings
    /// its own page fill.
    private func albumPanel(_ id: UUID) -> some View {
        let album = model.album(id)
        let photos = album.map(model.photos(in:)) ?? []
        return AlbumGridView(
            photos: photos,
            emptyTitle: "No photos",
            emptyGlyph: "rectangle.stack",
            emptyDescription: nil,
            onTap: { photo in model.openDetail(photo.id, in: photos) }
        )
        .background(IMTheme.Surface.page)
        .imPanelChrome(title: album?.name ?? "")
    }
}

#Preview {
    PhotosScene()
}
