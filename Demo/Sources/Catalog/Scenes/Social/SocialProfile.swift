import SwiftUI
import iOSMtrls

/// The profile panel's content: the header card (avatar, name, bio, stats,
/// and Follow for anyone but you) over the Posts / About tabs. Opens from any
/// avatar, a follow alert, or the FAB's Profile tile.
struct SocialProfileView: View {
    let userID: String
    let model: SocialModel
    @State private var tab: Tab = .posts
    @Environment(\.colorScheme) private var colorScheme

    private enum Tab: Hashable { case posts, about }

    private var user: SocialUser { model.user(userID) }

    var body: some View {
        ScrollView {
            VStack(spacing: IMTheme.Spacing.md) {
                header
                IMTabs(selection: $tab, fill: socialFill(colorScheme)) {
                    IMTab(id: .posts, label: "Posts") { postsTab }
                    IMTab(id: .about, label: "About") { aboutTab }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.top, IMTheme.Spacing.md)
        }
        .imFloatingActionsClearance()
        // The panel chrome is transparent, so the backdrop runs up behind the bar.
        .background { SocialBackdrop() }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: IMTheme.Spacing.sm) {
            IMAvatar(url: user.avatarURL, name: user.name, size: .lg)
                .accessibilityHidden(true)
            Text(user.name)
                .font(.title3.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .lineLimit(1)
            Text(user.handle)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
                .lineLimit(1)
            Text(user.bio)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.primary)
                .multilineTextAlignment(.center)

            HStack(spacing: IMTheme.Spacing.xl) {
                stat(user.followerCount, "Followers")
                stat(user.following, "Following")
                stat(model.posts(by: userID).count, "Posts")
            }
            .padding(.top, IMTheme.Spacing.xs)

            if !user.isSelf {
                followButton
                    .padding(.top, IMTheme.Spacing.xs)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .socialCard()
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    /// One VoiceOver element: "842 Followers".
    private func stat(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value.formatted())
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
            Text(label)
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value.formatted()) \(label)")
    }

    @ViewBuilder
    private var followButton: some View {
        if user.isFollowed {
            Button("Following") { model.toggleFollow(userID) }
                .buttonStyle(.imSecondary)
        } else {
            Button("Follow") { model.toggleFollow(userID) }
                .buttonStyle(.imPrimary)
        }
    }

    // MARK: Tabs

    // The rows ride on the tabs' own surface, a divider between each.

    @ViewBuilder
    private var postsTab: some View {
        let posts = model.posts(by: userID)
        if posts.isEmpty {
            IMEmptyState(
                "No posts yet",
                systemImage: "text.bubble",
                description: user.isSelf
                    ? "Posts you share show up here."
                    : "When \(user.firstName) posts, it shows up here."
            )
            .padding(.top, IMTheme.Spacing.md)
        } else {
            VStack(spacing: 0) {
                ForEach(Array(posts.enumerated()), id: \.element.id) { index, post in
                    if index > 0 {
                        IMDivider(inset: IMTheme.Spacing.lg)
                    }
                    SocialPostRow(post: post, showsAuthor: false, model: model) {
                        model.openPost(post.id)
                    }
                }
            }
        }
    }

    private var aboutTab: some View {
        VStack(spacing: 0) {
            LabeledContent("Joined", value: user.joined)
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Location", value: user.location)
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Website", value: user.website)
        }
        .labeledContentStyle(.imRow)
    }
}
