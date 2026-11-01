import SwiftUI
import iOSMtrls

/// The main feed: page header with notification bell, skeleton first-load,
/// pull-to-refresh, and interactive post cards.
struct SocialFeedView: View {
    let model: SocialModel

    var body: some View {
        ScrollView {
            LazyVStack(spacing: IMTheme.Spacing.md) {
                header
                if model.isLoading {
                    // Skeleton = the real PostCard rendered from placeholder
                    // data, redacted + shimmered, so it can't drift from the
                    // live card. Non-interactive while it loads.
                    ForEach(socialPlaceholderPosts) { post in
                        PostCard(post: post, model: model)
                            .redacted(reason: .placeholder)
                            .imShimmer()
                            .allowsHitTesting(false)
                    }
                } else {
                    ForEach(model.feed) { post in
                        PostCard(post: post, model: model)
                    }
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .refreshable { await model.refresh() }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: IMTheme.Spacing.md) {
            IMPageHeader("Feed")
            Spacer()
            IMIconButton(
                systemImage: "bell",
                badge: model.unreadCount > 0 ? .count(model.unreadCount) : nil,
                accessibilityLabel: "Notifications"
            ) {
                imInstantSwitch { model.currentView = .alerts }
            }
        }
    }
}

/// Stable placeholder posts whose real `PostCard`s — redacted and shimmered —
/// are the feed's first-load skeleton, so the skeleton can't drift from the
/// live card layout. Authored by the "placeholder" (unknown) user, so the
/// identity/text redact to neutral bars.
private let socialPlaceholderPosts: [SocialPost] = (0..<4).map { i in
    SocialPost(
        authorID: "placeholder",
        text: String(repeating: "Placeholder feed text spanning a couple of lines. ", count: 2 + i % 3),
        topic: nil,
        timestamp: "now",
        likes: 42, reposts: 7
    )
}

private struct PostCard: View {
    let post: SocialPost
    let model: SocialModel

    private var author: SocialUser { model.user(post.authorID) }

    var body: some View {
        HStack(alignment: .top, spacing: IMTheme.Spacing.sm) {
            SocialAvatarButton(user: author, model: model)

            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                PostIdentityHeader(author: author, timestamp: post.timestamp)
                postBodyContent(post)
                actionRow
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard()
        // Tapping anywhere on the card opens the post; the avatar button and
        // the action-row buttons still take their own taps first.
        .contentShape(Rectangle())
        .onTapGesture { model.openPost(post.id) }
    }

    private var actionRow: some View {
        IMCardActionRow {
            IMCardButton(
                systemImage: "bubble.left",
                label: "\(model.replyCount(for: post.id))",
                accessibilityLabel: "Reply"
            ) {
                model.openPost(post.id)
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
            IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share") {}
            IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") {
                model.showPostMenu(post.id)
            }
        }
    }
}
