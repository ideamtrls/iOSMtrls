import SwiftUI
import iOSMtrls

/// The post menu's two halves, which the scene brings into the spotlight
/// (`.imSpotlight`, frosted and low on the screen) from `•••` on a feed card or
/// a press and hold: a still copy of the card, and a `[Copy, Delete]` row on
/// your own post or `[Copy, Mute]` on anyone else's.
struct SocialPostPreview: View {
    let post: SocialPost
    let model: SocialModel

    private var author: SocialUser { model.user(post.authorID) }

    /// The feed card without its action row or live controls: the avatar,
    /// the identity and the post's text and photo.
    var body: some View {
        HStack(alignment: .top, spacing: IMTheme.Spacing.sm) {
            IMAvatar(url: author.avatarURL, name: author.name, size: .md)

            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                PostIdentityHeader(author: author, timestamp: post.timestamp)
                postBodyContent(post)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The post's tiles.
struct SocialPostTiles: View {
    let post: SocialPost
    let model: SocialModel

    private var author: SocialUser { model.user(post.authorID) }

    var body: some View {
        actionRow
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
