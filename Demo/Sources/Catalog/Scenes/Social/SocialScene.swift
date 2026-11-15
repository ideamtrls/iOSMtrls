import SwiftUI
import iOSMtrls

/// Social — a feed, alerts, and profiles. One
/// `@Observable` `SocialModel` owns the posts, people, alerts, navigation
/// and every overlay. A `NavigationStack` on the model's `path` roots the
/// Feed and Alerts views (swapped instantly from the FAB); the post detail
/// and profiles push as `.imPanelChrome` panels.
///
/// The toast, banner, sheets, alert, post menu and the `.imFloatingActions`
/// hub attach on the stack, so they cover the pushed panels and the FAB
/// floats above them, fading out of the way while any overlay, or its own
/// menu, is up.
///
/// A frosted app: the root sets `surfaceFill = .frosted` outermost, so the
/// cards, chips and buttons, and the sheets, toast, spotlight and the + above
/// them, all read it.
public struct SocialScene: View {
    @State private var model = SocialModel()
    @State private var fabOffset: CGSize = .zero
    /// Read once at the scene root, so the Exit tile dismisses the whole
    /// scene. A dismiss read inside a pushed panel would pop the panel.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        @Bindable var model = model

        NavigationStack(path: $model.path) {
            rootContent
                .navigationDestination(for: SocialRoute.self) { route in
                    switch route {
                    case .postDetail(let id):
                        SocialPostDetailView(postID: id, model: model)
                            .imPanelChrome(title: "Post")
                    case .profile(let id):
                        SocialProfileView(userID: id, model: model)
                            .imPanelChrome(title: model.user(id).name)
                    case .alerts:
                        SocialAlertsView(model: model, isPanel: true)
                            .imPanelChrome(title: "Alerts")
                    }
                }
        }
        .imToast(item: $model.toast)
        .imBanner(item: $model.banner, onTap: { _ in model.undoMute() })
        .imSheet(isPresented: $model.composing, title: model.composeTitle) {
            SocialComposeSheet(model: model)
        }
        .imSheet(isPresented: $model.searching, title: "Search") {
            SocialSearchSheet(model: model)
        }
        // After the sheets, so the delete alert covers them.
        .imAlert(item: $model.alert)
        .imSpotlight(item: postMenuPost) { post in
            SocialPostPreview(post: post, model: model)
        } actions: { post in
            SocialPostTiles(post: post, model: model)
        }
        .imFloatingActions(
            isPresented: $model.showingMenu,
            offset: $fabOffset,
            accessibilityLabel: "Actions"
        ) {
            SocialMenu(model: model, onExit: { dismiss() })
        }
        .task { await model.load() }
        .imTokens { $0.surfaceFill = .frosted }
    }

    /// The Feed or Alerts over the backdrop. The root views carry their own
    /// page headers; pushed panels hide the bar again through `imPanelChrome`.
    private var rootContent: some View {
        ZStack {
            SocialFeedView(model: model)
                .imKeepsPlace(isShowing: model.currentView == .feed)
            SocialAlertsView(model: model)
                .imKeepsPlace(isShowing: model.currentView == .alerts)
        }
        .background { SocialBackdrop() }
        .toolbar(.hidden, for: .navigationBar)
    }

    /// The post menu is up while it has a post; dismissing it clears it.
    private var postMenuPost: Binding<SocialPost?> {
        Binding(
            get: { model.postMenuPost },
            set: { model.postMenuID = $0?.id }
        )
    }
}

#Preview {
    SocialScene()
}
