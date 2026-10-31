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
                    ForEach(model.visibleFeed) { post in
                        PostCard(post: post, model: model)
                    }
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .refreshable { await model.refresh() }
        .task { await model.loadIfNeeded() }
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

// MARK: - Shared post views

/// Name + handle + timestamp cluster, reused by the feed card, the post-menu
/// preview, and the post-detail block. `.compact` is the inline feed/preview
/// header; `.detail` stacks "handle · timestamp" under the name in the panel.
struct PostIdentityHeader: View {
    enum Style { case compact, detail }

    let author: SocialUser
    let timestamp: String
    var style: Style = .compact

    var body: some View {
        switch style {
        case .compact:
            HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.xs) {
                Text(author.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
                Text(author.handle)
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
                Spacer(minLength: IMTheme.Spacing.sm)
                Text(timestamp)
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        case .detail:
            VStack(alignment: .leading, spacing: 2) {
                Text(author.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
                Text("\(author.handle) · \(timestamp)")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
    }
}

/// A post's text plus its optional image, emitted as a flat pair so the
/// enclosing VStack's own spacing sets the text→image gap (sm in the
/// feed/preview, md in the detail). `textFont`/`imageSize` carry the
/// per-context differences. Shared by the feed card, post-menu preview, and
/// detail block.
@MainActor @ViewBuilder
func postBodyContent(_ post: SocialPost, textFont: Font = .subheadline, imageSize: CGFloat = 240) -> some View {
    Text(post.text)
        .font(textFont)
        .foregroundStyle(IMTheme.Text.primary)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)

    if let imageURL = post.imageURL {
        IMRemoteImage(
            url: imageURL,
            size: imageSize,
            cornerRadius: IMTheme.Radius.md,
            fallback: {
                IMSkeleton.rect(width: imageSize, height: imageSize, cornerRadius: IMTheme.Radius.md)
            }
        )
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
            Button {
                model.openProfile(author.id)
            } label: {
                IMAvatar(url: author.avatarURL, name: author.initials, size: .md)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(author.name) profile")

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
                model.postMenuID = post.id
            }
        }
    }
}
