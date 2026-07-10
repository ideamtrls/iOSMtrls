import SwiftUI
import iOSMtrls

/// Content for the profile panel: identity header with follow button, then
/// Posts / About tabs. Opens from any avatar tap (feed, detail, alerts).
struct SocialProfileView: View {
    let userID: String
    let model: SocialModel
    @State private var tab: String = "posts"

    private var user: SocialUser { model.user(userID) }

    var body: some View {
        ScrollView {
            VStack(spacing: IMTheme.Spacing.md) {
                headerBlock(user)
                IMTabs(selection: $tab) {
                    IMTab(id: "posts", label: "Posts") { postsTab(user) }
                    IMTab(id: "about", label: "About") { aboutTab(user) }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.vertical, IMTheme.Spacing.md)
        }
        // Panel chrome is transparent — the panel supplies its own page fill.
        .background(IMTheme.Surface.page)
    }

    private func headerBlock(_ user: SocialUser) -> some View {
        VStack(spacing: IMTheme.Spacing.sm) {
            IMAvatar(url: user.avatarURL, initials: user.initials, size: .lg)
            Text(user.name)
                .font(.title3.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
            Text(user.handle)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
            Text(user.bio)
                .font(.footnote)
                .foregroundStyle(IMTheme.Text.primary)
                .multilineTextAlignment(.center)

            HStack(spacing: IMTheme.Spacing.xl) {
                stat("\(user.followers)", "Followers")
                stat("\(user.following)", "Following")
                stat("\(model.posts(by: user.id).count)", "Posts")
            }
            .padding(.top, IMTheme.Spacing.xs)

            if !user.isSelf {
                Button(user.isFollowed ? "Following" : "Follow") {
                    model.toggleFollow(user.id)
                }
                .buttonStyle(.imPrimary)
                .padding(.top, IMTheme.Spacing.xs)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
            Text(label)
                .font(.caption2)
                .foregroundStyle(IMTheme.Text.secondary)
        }
    }

    private func postsTab(_ user: SocialUser) -> some View {
        let userPosts = model.posts(by: user.id)
        return VStack(spacing: 0) {
            if userPosts.isEmpty {
                IMEmptyState(
                    title: "No posts yet",
                    systemImage: "text.bubble",
                    description: "When \(user.name) posts, it'll show up here."
                )
            } else {
                ForEach(userPosts, id: \.id) { post in
                    Button {
                        // Replace the stack with the detail: pop this profile
                        // and push the post in one native step.
                        model.path = [.postDetail(post.id)]
                    } label: {
                        IMListRow(showsChevron: true, content: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(post.text)
                                    .font(.footnote)
                                    .foregroundStyle(IMTheme.Text.primary)
                                    .lineLimit(2)
                                Text(post.timestamp)
                                    .font(.caption2)
                                    .foregroundStyle(IMTheme.Text.secondary)
                            }
                        })
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, IMTheme.Spacing.sm)
    }

    private func aboutTab(_ user: SocialUser) -> some View {
        VStack(spacing: 0) {
            LabeledContent("Joined") { Text(user.joined) }
            LabeledContent("Location") { Text(user.location) }
            LabeledContent("Link") {
                Text(user.link).foregroundStyle(IMTheme.Semantic.info)
            }
        }
        .labeledContentStyle(.imRow)
        .padding(.top, IMTheme.Spacing.sm)
    }
}
