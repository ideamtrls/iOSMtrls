import SwiftUI
import iOSMtrls

/// The post menu — what `•••` on a feed card shows over the blurred scene,
/// like a context-menu preview: a still copy of the card above a
/// `[Copy, Delete]` row on your own post, or `[Copy, Mute]` on anyone
/// else's. The row sits where the FAB menu's rows sit (the `IMActionGrid`
/// insets), and the preview rides just above it; when the card is taller
/// than the room above the row, it scrolls, its foot showing first. The
/// blurred strip above stays empty, so a tap or drag down there dismisses.
struct SocialPostMenu: View {
    let post: SocialPost
    let model: SocialModel

    private var author: SocialUser { model.user(post.authorID) }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: IMTheme.Spacing.xxl)
            VStack(spacing: IMTheme.Spacing.md) {
                ViewThatFits(in: .vertical) {
                    preview
                    ScrollView {
                        preview
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .defaultScrollAnchor(.bottom)
                }
                actionRow
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.bottom, IMTheme.Spacing.xxl)
            // Ahead of the spacer, so the preview gets the whole height above
            // the row before the spacer takes what's left.
            .layoutPriority(1)
        }
    }

    /// The feed card without its action row or live controls: the avatar,
    /// the identity and the post's text and photo. Inset by the page gutter.
    private var preview: some View {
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
        // Its own height, not the room offered.
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    @ViewBuilder
    private var actionRow: some View {
        let copy = IMActionGridButton(systemImage: "doc.on.doc", title: "Copy") {
            model.copyText(of: post.id)
        }
        if author.isSelf {
            IMActionGridRow(
                copy,
                IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {
                    model.confirmDelete(post.id)
                }
            )
        } else {
            IMActionGridRow(
                copy,
                IMActionGridButton(systemImage: "speaker.slash", title: "Mute") {
                    model.mute(author.id)
                }
            )
        }
    }
}
