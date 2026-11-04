import SwiftUI
import iOSMtrls

/// The post-detail panel: the post on a flat, full-bleed band with its topic
/// and a Reply / Repost / Like row, then the flat reply thread, all over the
/// scene's pastel backdrop. Reply opens the compose sheet in reply mode.
struct SocialPostDetailView: View {
    /// Captured when `navigationDestination(for:)` builds the panel and looked
    /// up live, so likes and replies update and the panel never blanks while
    /// the pop runs.
    let postID: UUID
    let model: SocialModel

    var body: some View {
        if let post = model.post(postID) {
            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    postBand(post)
                    IMSectionHeader { Text("Replies").imArtText() }
                        .padding(.horizontal, IMTheme.Spacing.lg)
                    replyThread(post)
                }
                .padding(.bottom, socialFabClearance)
            }
            // The panel chrome is transparent, so the backdrop runs up behind
            // the Back chip and the status bar.
            .background {
                SocialArt(url: post.imageURL ?? model.user(post.authorID).avatarURL)
                    .imArtBackdrop()
            }
        }
    }

    private func postBand(_ post: SocialPost) -> some View {
        let author = model.user(post.authorID)
        return VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            HStack(spacing: IMTheme.Spacing.sm) {
                SocialAvatarButton(user: author, model: model)
                PostIdentityHeader(author: author, timestamp: post.timestamp, style: .detail)
                Spacer()
            }

            postBodyContent(post, textFont: .body)

            if let topic = post.topic {
                IMTag(topic.title)
            }

            IMCardActionRow {
                IMCardButton(
                    systemImage: "bubble.left",
                    label: "\(model.replyCount(for: post.id))",
                    accessibilityLabel: "Reply"
                ) {
                    model.beginReply(to: post.id)
                }
                IMCardButton(
                    systemImage: "arrow.2.squarepath",
                    label: "\(post.reposts)",
                    active: post.repostedByMe,
                    activeTint: IMTheme.Semantic.success,
                    accessibilityLabel: "Repost"
                ) {
                    model.toggleRepost(post.id)
                }
                IMCardButton(
                    systemImage: post.likedByMe ? "heart.fill" : "heart",
                    label: "\(post.likes)",
                    active: post.likedByMe,
                    activeTint: IMTheme.Semantic.destructive,
                    accessibilityLabel: "Like"
                ) {
                    model.toggleLike(post.id)
                }
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(IMTheme.Spacing.lg)
        .imCard(fill: .frosted)
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    @ViewBuilder
    private func replyThread(_ post: SocialPost) -> some View {
        let replies = model.replies(for: post.id)
        if replies.isEmpty {
            Text("No replies yet.")
                .font(.caption)
                .imArtText()
                .padding(.horizontal, IMTheme.Spacing.lg)
        } else {
            VStack(spacing: 0) {
                ForEach(replies) { reply in
                    replyRow(reply)
                }
            }
            .imCard(padding: EdgeInsets(), fill: .frosted)
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
    }

    private func replyRow(_ reply: SocialReply) -> some View {
        let author = model.user(reply.authorID)
        return IMListRow(leading: {
            SocialAvatarButton(user: author, size: .sm, model: model)
        }, content: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.xs) {
                    Text(author.name)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.primary)
                        .lineLimit(1)
                    Text(reply.timestamp)
                        .font(.caption2)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .lineLimit(1)
                }
                Text(reply.text)
                    .font(.footnote)
                    .foregroundStyle(IMTheme.Text.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        })
    }
}
