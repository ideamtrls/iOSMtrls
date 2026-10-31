import SwiftUI
import iOSMtrls

/// Social — a realistic, fully interactive social-feed scene composed from
/// iOSMtrls primitives. One @Observable SocialModel drives the feed, the
/// post-detail and profile panels, the alerts view, the compose sheet, and
/// all feedback overlays. Post cards sit on a colored image substrate; the
/// substrate follows `colorScheme`: cool pastel in light mode, deep
/// cool-purple in dark mode.
public struct SocialScene: View {
    @State private var model = SocialModel()
    @State private var overlayVisible: Bool = false
    @State private var fabOffset: CGSize = .zero
    /// Read once at the scene root: this `dismiss` pops the scene off the
    /// catalog's stack (back to the catalog), *not* a pushed panel. The Exit
    /// tile uses it to leave the scene entirely.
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
                            // The chrome is transparent; the detail's own
                            // full-bleed SocialBackdrop runs behind the bar.
                            .imPanelChrome(title: "Post")
                    case .profile(let userID):
                        SocialProfileView(userID: userID, model: model)
                            .imPanelChrome(title: model.user(userID).name)
                    }
                }
        }
        // Feedback + modal presentations attach to the stack container so they
        // cover pushed panels too (a reply sheet raised from the detail, the
        // delete alert, the post-action toast).
        .imToast(item: $model.toast)
        .imBanner(item: $model.banner)
        .imSheet(isPresented: Binding(
            get: { model.composing },
            set: { newValue in
                model.composing = newValue
                if !newValue { model.replyTargetID = nil }
            }
        )) {
            SocialComposeSheet(model: model)
        }
        .imSheet(isPresented: Binding(
            get: { model.searching },
            set: { newValue in
                model.searching = newValue
                if !newValue { model.searchQuery = "" }
            }
        )) {
            SocialSearchSheet(model: model)
        }
        .imAlert(item: $model.alert)
        .imActionsOverlay(isPresented: Binding(
            get: { model.postMenuID != nil },
            set: { if !$0 { model.postMenuID = nil } }
        )) {
            if let post = model.postMenuPost {
                PostActionMenu(post: post, model: model)
            }
        }
        // The floating hub guarantees the FAB rule: the button floats above
        // pushed panels, and every overlay attached before this line (sheets,
        // alert, toast, banner, the post menu) reports up by preference and
        // fades the button out of its way, as does the hub's own menu.
        .imFloatingActions(isPresented: $overlayVisible, offset: $fabOffset) {
            fabMenu
        }
    }

    /// The scene's root content — the feed/alerts view. The FAB and all
    /// overlays attach on the stack container (see `body`), so they cover
    /// pushed panels too.
    private var rootContent: some View {
        Group {
            switch model.currentView {
            case .feed: SocialFeedView(model: model)
            case .alerts: SocialNotificationsView(model: model)
            }
        }
        .background {
            SocialBackdrop().ignoresSafeArea()
        }
        // The nested stack owns no nav bar at its root — the feed/alerts views
        // carry their own IMPageHeader. Pushed panels re-hide it via imPanelChrome.
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Global FAB menu — a 2-up row (Compose, Search) over a 3-up row
    /// (Feed, Alerts, Exit), per the action-grid 2/3/4-per-row rule.
    private var fabMenu: some View {
        IMActionGrid {
            IMActionGridRow(
                IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") {
                    overlayVisible = false
                    model.composing = true
                },
                IMActionGridButton(systemImage: "magnifyingglass", title: "Search") {
                    overlayVisible = false
                    model.searching = true
                }
            )
            IMActionGridRow(
                IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed") {
                    // Pop any open panel too — the FAB is reachable from
                    // inside panels, and a stale panel would cover the feed.
                    imInstantSwitch {
                        model.currentView = .feed
                        model.path = []
                    }
                    overlayVisible = false
                },
                IMActionGridButton(systemImage: "bell", title: "Alerts") {
                    imInstantSwitch {
                        model.currentView = .alerts
                        model.path = []
                    }
                    overlayVisible = false
                },
                IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                    dismiss()
                }
            )
        }
    }

    /// Per-post action menu shown inside the blurred actions overlay. The
    /// tapped card rises from the bottom as a non-interactive preview with the
    /// Copy / Mute / Delete row pinned beneath it. When the card is taller than
    /// the room above the buttons the preview scrolls: the buttons never move,
    /// the bottom of the card (next to the buttons) shows first, and the rest
    /// is revealed by scrolling up. The blurred strip above the card stays
    /// empty so a tap or downward drag there dismisses the overlay.
    private struct PostActionMenu: View {
        let post: SocialPost
        let model: SocialModel

        /// Natural height of the card preview, measured live. Caps the scroll
        /// region so a short card shrink-wraps (leaving the blurred dismiss
        /// area above it) while a tall card is squeezed and scrolls.
        @State private var cardHeight: CGFloat = 0
        /// Measured height of the action row, so the scroll region's cap leaves
        /// exactly enough room for the pinned buttons.
        @State private var rowHeight: CGFloat = 0

        private var author: SocialUser { model.user(post.authorID) }

        var body: some View {
            GeometryReader { proxy in
                // Bases plus safe-area insets so the card clears the status bar
                // / Dynamic Island and the buttons clear the home indicator,
                // whether or not the overlay content is already safe-area inset.
                let topStrip = IMTheme.Spacing.xxl + proxy.safeAreaInsets.top
                let gap = IMTheme.Spacing.md
                let bottomPad = IMTheme.Spacing.xl + proxy.safeAreaInsets.bottom
                let available = max(0, proxy.size.height - topStrip - gap - rowHeight - bottomPad)
                let scrollHeight = cardHeight == 0 ? available : min(cardHeight, available)

                VStack(spacing: 0) {
                    Spacer(minLength: topStrip)

                    ScrollView {
                        cardPreview
                            .padding(.horizontal, IMTheme.Spacing.lg)
                            .onGeometryChange(for: CGFloat.self) { geo in
                                geo.size.height
                            } action: { height in
                                cardHeight = height
                            }
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .defaultScrollAnchor(.bottom)
                    .frame(height: scrollHeight)
                    .padding(.bottom, gap)

                    actionRow
                        .padding(.horizontal, IMTheme.Spacing.lg)
                        .onGeometryChange(for: CGFloat.self) { geo in
                            geo.size.height
                        } action: { height in
                            rowHeight = height
                        }
                        .padding(.bottom, bottomPad)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }

        /// Non-interactive copy of the feed card — avatar, identity, text, and
        /// image (shared with the feed card via `PostIdentityHeader` /
        /// `postBodyContent`). Omits the inline reply/repost/like row so the only
        /// actions on screen are the menu's three. The avatar is a static image,
        /// not a profile button — the preview is a snapshot, not a live card.
        private var cardPreview: some View {
            HStack(alignment: .top, spacing: IMTheme.Spacing.sm) {
                IMAvatar(url: author.avatarURL, initials: author.initials, size: .md)

                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    PostIdentityHeader(author: author, timestamp: post.timestamp)
                    postBodyContent(post)
                }
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard()
        }

        private var actionRow: some View {
            IMActionGridRow(
                IMActionGridButton(systemImage: "doc.on.doc", title: "Copy") {
                    model.copyText(of: post.id)
                },
                IMActionGridButton(
                    systemImage: "speaker.slash.fill",
                    title: "Mute",
                    disabled: author.isSelf
                ) {
                    model.muteAuthor(of: post.id)
                },
                IMActionGridButton(systemImage: "trash.fill", title: "Delete", role: .destructive) {
                    model.confirmDelete(post.id)
                }
            )
        }
    }
}

#Preview {
    SocialScene()
}

// MARK: - Image substrate

struct SocialBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if colorScheme == .dark { darkImage } else { lightImage }
    }

    private var lightImage: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.84, green: 0.94, blue: 0.89),
                    Color(red: 0.88, green: 0.85, blue: 0.96)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.56, green: 0.74, blue: 0.92).opacity(0.55))
                .frame(width: 320, height: 320)
                .offset(x: -140, y: -260)
            Circle()
                .fill(Color(red: 0.71, green: 0.62, blue: 0.92).opacity(0.55))
                .frame(width: 240, height: 240)
                .offset(x: 160, y: 80)
            Circle()
                .fill(Color(red: 0.56, green: 0.87, blue: 0.76).opacity(0.55))
                .frame(width: 200, height: 200)
                .offset(x: 40, y: 320)
        }
    }

    private var darkImage: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.03, blue: 0.10),
                    Color(red: 0.10, green: 0.04, blue: 0.16)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.18, green: 0.55, blue: 0.95).opacity(0.30))
                .frame(width: 320, height: 320)
                .offset(x: -140, y: -260)
            Circle()
                .fill(Color(red: 0.70, green: 0.25, blue: 0.90).opacity(0.30))
                .frame(width: 240, height: 240)
                .offset(x: 160, y: 80)
            Circle()
                .fill(Color(red: 0.95, green: 0.30, blue: 0.55).opacity(0.25))
                .frame(width: 200, height: 200)
                .offset(x: 40, y: 320)
        }
    }
}
