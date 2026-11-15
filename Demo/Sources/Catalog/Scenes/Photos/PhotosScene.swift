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
///
/// A frosted app: the root sets `surfaceFill = .frosted` outermost, so the
/// cards, chips and buttons, and the sheets, toast, spotlight and the + above
/// them, all read it.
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
        .imSheet(item: $model.infoPhoto, title: "Info") { photo in
            PhotoInfoSheet(photo: photo)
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
        .imTokens { $0.surfaceFill = .frosted }
    }

    // MARK: - Stack root

    private var rootContent: some View {
        ZStack {
            PhotosLibraryView(model: model)
                .imKeepsPlace(isShowing: model.rootView == .library)
            PhotosAlbumsView(model: model)
                .imKeepsPlace(isShowing: model.rootView == .albums)
        }
        .photosBackdrop(photo: model.latestPhoto)
    }

    // MARK: - Pushed panels

    @ViewBuilder
    private func destination(_ route: PhotosRoute) -> some View {
        @Bindable var model = model

        switch route {
        case .album(let id):
            // The panel supplies its own chrome, so its title follows select
            // mode, and it keeps its album while it pops after a delete.
            AlbumPanel(albumID: id, model: model)
        case .detail(let ids):
            // The detail supplies its own panel chrome, so its title follows
            // the carousel and its backdrop runs behind the bar.
            PhotoDetailView(ids: ids, model: model)
        }
    }
}

#Preview {
    PhotosScene()
}
