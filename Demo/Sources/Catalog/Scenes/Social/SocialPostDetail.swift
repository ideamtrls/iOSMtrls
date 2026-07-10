import SwiftUI
import iOSMtrls

/// Content for the post-detail panel: the full post on a flat, full-bleed
/// white band with a working reply/repost/like row, then the flat reply
/// thread below. Tapping Reply opens the compose sheet in reply mode.
struct SocialPostDetailView: View {
    /// The shown post's id, captured at destination construction by
    /// `navigationDestination(for:)`. Looked up live so likes/replies update;
    /// the captured id means the panel never blanks while the pop runs.
    let postID: UUID
    let model: SocialModel

    private var post: SocialPost? {
        model.posts.first { $0.id == postID }
    }

    var body: some View {
        if let post = post {
            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    postBlock(post)
                    IMSectionHeader("Replies")
                        .padding(.horizontal, IMTheme.Spacing.lg)
                    if model.replies(for: post.id).isEmpty {
                        // Intentionally a tight inline caption, not IMEmptyState:
                        // this sits directly under the post as a one-line nudge,
                        // where a full centered empty-state block would be too
                        // heavy.
                        Text("No replies yet — add the first one.")
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                            .padding(.horizontal, IMTheme.Spacing.lg)
                    } else {
                        replyList(post)
                    }
                }
                .padding(.bottom, IMTheme.Spacing.md)
            }
            // Same pastel substrate as the feed, so the post detail reads as
            // part of the scene rather than a plain gray panel. Full-bleed —
            // the panel chrome is transparent, so the backdrop runs up behind
            // the Back chip and the status bar. Decorative, so it never
            // captures taps.
            .background {
                SocialBackdrop()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
    }

    private func postBlock(_ post: SocialPost) -> some View {
        let author = model.user(post.authorID)
        return VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            HStack(spacing: IMTheme.Spacing.sm) {
                Button {
                    model.openProfile(author.id)
                } label: {
                    IMAvatar(url: author.avatarURL, initials: author.initials, size: .md)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(author.name) profile")

                PostIdentityHeader(author: author, timestamp: post.timestamp, style: .detail)
                Spacer()
            }

            postBodyContent(post, textFont: .body, imageSize: 300)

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
        .padding(.horizontal, IMTheme.Spacing.lg)
        .padding(.vertical, IMTheme.Spacing.lg)
        .background(IMTheme.Surface.primary)
    }

    private func replyList(_ post: SocialPost) -> some View {
        let replies = model.replies(for: post.id)
        return VStack(spacing: 0) {
            ForEach(replies, id: \.id) { reply in
                let author = model.user(reply.authorID)
                IMListRow(leading: {
                    Button {
                        model.openProfile(author.id)
                    } label: {
                        IMAvatar(url: author.avatarURL, initials: author.initials, size: .sm)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(author.name) profile")
                }, content: {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.xs) {
                            Text(author.name)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(IMTheme.Text.primary)
                            Text(reply.timestamp)
                                .font(.caption2)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                        Text(reply.text)
                            .font(.footnote)
                            .foregroundStyle(IMTheme.Text.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                })
            }
        }
    }
}
