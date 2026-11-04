import SwiftUI
import iOSMtrls

/// The Feed: the page header, its light/dark switch and its alerts bell over
/// the posts, newest first. While the scene loads, everything under the header
/// is the same feed, redacted and shimmering.
struct SocialFeedView: View {
    let model: SocialModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                header
                ForEach(model.feed) { post in
                    PostCard(post: post, model: model)
                        .imArtRow {
                            SocialArt(url: post.imageURL ?? model.user(post.authorID).avatarURL)
                        }
                        .feedLoading(model.isLoading)
                }
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, socialFabClearance)
            .imArtRows()
        }
        .imStatusBarEdge()
        .refreshable { await model.refresh() }
    }

    /// The title, the light/dark switch, and the alerts bell. Stays live
    /// while the feed loads, so the bell works and nothing moves when the
    /// posts land.
    private var header: some View {
        HStack {
            IMPageHeader { Text("Feed").imArtText() }
            Spacer()
            SceneAppearanceButton()
            IMIconButton(
                systemImage: "bell",
                badge: .count(model.unreadCount),
                accessibilityLabel: "Alerts"
            ) {
                model.switchTo(.alerts)
            }
        }
    }
}

// MARK: - Post card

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
        .imCard(fill: .frosted)
        // Tapping anywhere on the card opens the post; the avatar button and
        // the action-row buttons still take their own taps first.
        .contentShape(Rectangle())
        .onTapGesture { model.openPost(post.id) }
        // Press and hold opens the post menu, as "More" does.
        .onLongPressGesture { model.showPostMenu(post.id) }
        .sensoryFeedback(.impact(weight: .light), trigger: model.postMenuID) { _, new in
            new == post.id
        }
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
            IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") {
                model.showPostMenu(post.id)
            }
        }
    }
}

// MARK: - Loading

private extension View {
    /// The feed's loading look: this same view, redacted, shimmering and
    /// inert. It switches once, when the feed lands.
    @ViewBuilder
    func feedLoading(_ isLoading: Bool) -> some View {
        if isLoading {
            redacted(reason: .placeholder)
                .imShimmer()
                .allowsHitTesting(false)
        } else {
            self
        }
    }
}
