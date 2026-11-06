import SwiftUI
import iOSMtrls

/// Music — a music player over the owner's catalog from jmsdnns.com, its
/// songs streamed from the site. One `@Observable` `MusicModel` owns the
/// catalog, the queue and playback, navigation, and every overlay. The two
/// root views, Artists and the Player, swap instantly from the FAB. Artists
/// is a `NavigationStack` on the model's `path`, pushing the Artist and
/// Album pages, each over its own art backdrop under `.imArtPanelChrome`,
/// with the native back chip and edge swipe. The Player sits outside the stack,
/// layered over it, and the stack stays mounted underneath, hidden, so a
/// trip to the Player leaves `path` and every page as they were: Artists
/// comes back to the same page at the same scroll position.
///
/// The Queue sheet, the toast, the press-and-hold queue menu, and the
/// `.imFloatingActions` hub attach on the root `ZStack`, so they cover the
/// pushed pages and the FAB floats above them, fading out of the way while
/// any overlay, or its own menu, is up.
public struct MusicScene: View {
    @State private var model = MusicModel()
    @State private var fabOffset: CGSize = .zero
    /// Read once at the scene root, so the Exit tile dismisses the whole
    /// scene. A dismiss read inside a pushed page would pop the page.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        @Bindable var model = model

        ZStack {
            IMTheme.Surface.page.ignoresSafeArea()

            // The Artists stack stays mounted while the Player shows, hidden
            // and out of reach, so every page in it keeps its state and
            // scroll position for the trip back. Off, it takes no touches,
            // and anything of it VoiceOver could still find is inert.
            let showingArtists = model.rootView == .artists
            NavigationStack(path: $model.path) {
                MusicArtistsView(model: model)
                    .navigationDestination(for: MusicRoute.self) { route in
                        destination(route)
                            .musicHiddenUnderPlayer(model)
                    }
                    // The root view carries its own page header; pushed
                    // pages hide the bar again through `imArtPanelChrome`.
                    .toolbar(.hidden, for: .navigationBar)
                    .musicHiddenUnderPlayer(model)
            }
            .opacity(showingArtists ? 1 : 0)
            .allowsHitTesting(showingArtists)
            .disabled(!showingArtists)

            if model.rootView == .player {
                MusicPlayerView(model: model)
                    // VoiceOver skips the stack beside it, including the
                    // pages' bars, which the pages' own hiding can't reach.
                    .accessibilityElement(children: .contain)
                    .accessibilityAddTraits(.isModal)
            }
        }
        // One container, so the Player's modal trait sets aside only the
        // stack beside it, and the FAB, outside the container, stays in reach.
        .accessibilityElement(children: .contain)
        .background { MusicLightStatusBar() }
        .imSheet(isPresented: $model.showingQueue, title: "Queue", surface: .frosted) {
            MusicQueueSheet(model: model)
        }
        // Over the sheet, so a toast is never hidden behind it.
        .imToast(item: $model.toast)
        .imSpotlight(item: queueMenuTarget) { target in
            MusicQueuePreview(target: target, model: model)
        } actions: { target in
            MusicQueueTiles(target: target, model: model)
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
    private var queueMenuTarget: Binding<MusicQueueTarget?> {
        Binding(
            get: { model.queueMenuTarget },
            set: { model.queueMenuTarget = $0 }
        )
    }

    // MARK: - Pushed pages

    /// The Artist and Album pages; each dresses itself with
    /// `.imArtPanelChrome`.
    @ViewBuilder
    private func destination(_ route: MusicRoute) -> some View {
        switch route {
        case .artist(let id):
            MusicArtistPage(artistID: id, model: model)
        case .album(let id):
            MusicAlbumPage(albumID: id, model: model)
        }
    }
}

// MARK: - Under the Player

private extension View {
    /// Takes a page of the Artists stack out of VoiceOver while the Player
    /// covers it: its content, and its scroll bars, which UIKit draws. The
    /// navigation controller hosts each page on its own, so hiding the stack
    /// itself doesn't reach them; every page carries this.
    func musicHiddenUnderPlayer(_ model: MusicModel) -> some View {
        modifier(MusicHiddenUnderPlayer(model: model))
    }
}

/// Reads the root view in its own body, so each hosted page updates when the
/// Player shows or leaves.
private struct MusicHiddenUnderPlayer: ViewModifier {
    let model: MusicModel

    func body(content: Content) -> some View {
        let hidden = model.rootView != .artists
        content
            .accessibilityHidden(hidden)
            .scrollIndicators(hidden ? .never : .automatic)
    }
}

// MARK: - Status bar

/// Light status bar content over the scene in both modes, since its art is
/// dark under the wash whatever the mode. The cover's status bar follows the
/// color scheme, so this shows a clear, untouchable window over the scene
/// whose controller asks for light content: UIKit takes the status bar style
/// from the topmost window. The window shows while this view is in one, so
/// it leaves with the scene.
private struct MusicLightStatusBar: UIViewRepresentable {
    func makeUIView(context: Context) -> Anchor { Anchor() }
    func updateUIView(_ anchor: Anchor, context: Context) {}

    final class Anchor: UIView {
        private var overlay: UIWindow?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let scene = window?.windowScene else {
                overlay?.isHidden = true
                overlay = nil
                return
            }
            guard overlay == nil else { return }
            let overlay = UIWindow(windowScene: scene)
            overlay.rootViewController = LightContent()
            overlay.isUserInteractionEnabled = false
            overlay.accessibilityElementsHidden = true
            overlay.isHidden = false
            self.overlay = overlay
        }
    }

    private final class LightContent: UIViewController {
        override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    }
}

#Preview {
    MusicScene()
}
