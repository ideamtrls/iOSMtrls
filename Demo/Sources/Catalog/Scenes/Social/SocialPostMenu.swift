import SwiftUI
import iOSMtrls

/// Per-post action menu shown inside the blurred actions overlay. The
/// tapped card rises from the bottom as a non-interactive preview with the
/// Copy / Mute / Delete row pinned beneath it. When the card is taller than
/// the room above the buttons the preview scrolls: the buttons never move,
/// the bottom of the card (next to the buttons) shows first, and the rest
/// is revealed by scrolling up. The blurred strip above the card stays
/// empty so a tap or downward drag there dismisses the overlay.
struct SocialPostMenu: View {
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
            IMAvatar(url: author.avatarURL, name: author.name, size: .md)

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
                title: "Mute"
            ) {
                model.mute(author.id)
            }
            .disabled(author.isSelf),
            IMActionGridButton(systemImage: "trash.fill", title: "Delete", role: .destructive) {
                model.confirmDelete(post.id)
            }
        )
    }
}
