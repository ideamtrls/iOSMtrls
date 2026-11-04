import SwiftUI
import iOSMtrls

/// The Feed: the page header, its light/dark switch and its alerts bell over
/// Catch up — a card stack of the posts you haven't seen, oldest first — and
/// Latest, the seen posts newest first. A right swipe likes the top card, a left swipe passes,
/// and either way the post joins the top of Latest; once the stack is empty
/// the section becomes one "You're all caught up" line. While the scene
/// loads, everything under the header is the same feed, redacted and
/// shimmering.
struct SocialFeedView: View {
    let model: SocialModel

    /// The catch-up deck's height: room for the author, four lines of text
    /// and the topic tag. It grows with the cards' text.
    @ScaledMetric(relativeTo: .subheadline) private var catchUpHeight: CGFloat = 208

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                header
                catchUpSection
                    .feedLoading(model.isLoading)
                IMSectionHeader { Text("Latest").imArtText() }
                    .feedLoading(model.isLoading)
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

    /// The "Catch up" header over the stack, or one caption line once the
    /// stack is empty.
    private var catchUpSection: some View {
        Group {
            if model.catchUp.isEmpty {
                Label("You're all caught up", systemImage: "checkmark.circle")
                    .font(.subheadline)
                    .imArtText()
            } else {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    IMSectionHeader { Text("Catch up").imArtText() }
                    IMCardStack(
                        model.catchUp,
                        accessibilityLeftAction: "Pass",
                        accessibilityRightAction: "Like",
                        onSwipe: { post, direction in
                            model.catchUp(post.id, liked: direction == .right)
                        }
                    ) { post in
                        CatchUpCard(post: post, model: model)
                    }
                    .frame(height: catchUpHeight)
                    // Room below for the peeks.
                    .padding(.bottom, IMTheme.Spacing.lg)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCrossfade(value: model.catchUp.isEmpty)
    }
}

// MARK: - Catch-up card

/// An unseen post as one tappable card: the author over up to four lines of
/// the text, with the topic at the foot. A tap opens the post and leaves it
/// on top; the stack's swipes are its VoiceOver actions.
private struct CatchUpCard: View {
    let post: SocialPost
    let model: SocialModel

    private var author: SocialUser { model.user(post.authorID) }

    var body: some View {
        Button {
            model.openPost(post.id)
        } label: {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                HStack(spacing: IMTheme.Spacing.sm) {
                    IMAvatar(url: author.avatarURL, name: author.name, size: .md)
                        .accessibilityHidden(true)
                    PostIdentityHeader(author: author, timestamp: post.timestamp, style: .detail)
                }
                Text(post.text)
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if let topic = post.topic {
                    IMTag(topic.title)
                }
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .imCard()
        }
        .buttonStyle(.plain)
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
