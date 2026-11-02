import SwiftUI
import iOSMtrls

/// Music — a music player over a library scanned at launch from the bundled
/// `Audio/` directory. One `@Observable` `MusicModel` owns the catalog, the
/// queue and playback, navigation, and every overlay. The two root views,
/// Artists and the Player, swap instantly from the FAB. Artists is a
/// `NavigationStack` on the model's `path`, pushing the artist and album
/// panels as `.imPanelChrome` panels with the native back chip and edge
/// swipe; the Player sits beside the stack, outside it, so a trip to the
/// Player leaves `path` as it was and Artists comes back to the same panel.
///
/// The Queue sheet, the toast, the press-and-hold queue menu, and the
/// `.imFloatingActions` hub attach on the root `ZStack`, so they cover the
/// pushed panels and the FAB floats above them, fading out of the way while
/// any overlay, or its own menu, is up.
public struct MusicScene: View {
    @State private var model = MusicModel()
    @State private var fabOffset: CGSize = .zero
    /// Read once at the scene root, so the Exit tile dismisses the whole
    /// scene. A dismiss read inside a pushed panel would pop the panel.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        @Bindable var model = model

        ZStack {
            IMTheme.Surface.page.ignoresSafeArea()

            switch model.rootView {
            case .artists:
                NavigationStack(path: $model.path) {
                    MusicLibraryView(model: model)
                        .navigationDestination(for: MusicRoute.self) { route in
                            destination(route)
                        }
                        // The root view carries its own page header; pushed
                        // panels hide the bar again through `imPanelChrome`.
                        .toolbar(.hidden, for: .navigationBar)
                }
            case .player:
                MusicPlayerView(model: model)
            }
        }
        .imSheet(isPresented: $model.showingQueue, title: "Queue") {
            MusicQueueSheet(model: model)
        }
        // Over the sheet, so a toast is never hidden behind it.
        .imToast(item: $model.toast)
        .imActionsOverlay(isPresented: queueMenuPresented) {
            MusicQueueMenu(model: model)
        }
        .imFloatingActions(
            isPresented: $model.showingMenu,
            offset: $fabOffset,
            accessibilityLabel: "Actions"
        ) {
            MusicMenu(model: model, onExit: { dismiss() })
        }
        .task { await model.load() }
        .onDisappear { model.stop() }
    }

    // MARK: - Overlays

    /// The queue menu is up while it has a target; dismissing it clears the
    /// target.
    private var queueMenuPresented: Binding<Bool> {
        Binding(
            get: { model.queueMenuTarget != nil },
            set: { if !$0 { model.queueMenuTarget = nil } }
        )
    }

    // MARK: - Pushed panels

    /// The artist and album panels; each dresses itself with
    /// `.imPanelChrome`.
    @ViewBuilder
    private func destination(_ route: MusicRoute) -> some View {
        switch route {
        case .artist(let id):
            MusicArtistPanel(artistID: id, model: model)
        case .album(let id):
            MusicAlbumPanel(albumID: id, model: model)
        }
    }
}

#Preview {
    MusicScene()
}
