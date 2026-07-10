import SwiftUI
import iOSMtrls

/// Full-height search sheet: an autofocused `IMSearchField` over a live-filtered
/// list of posts. Tapping a result closes the sheet and opens that post's
/// detail. Presented from the scene's FAB action menu.
struct SocialSearchSheet: View {
    let model: SocialModel

    var body: some View {
        @Bindable var model = model
        VStack(spacing: IMTheme.Spacing.md) {
            IMSearchField(
                text: $model.searchQuery,
                placeholder: "Search posts",
                autofocus: true,
                onCancel: { model.searching = false }
            )
            .imCard()

            results
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var results: some View {
        let posts = model.searchResults
        let trimmed = model.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            IMEmptyState(
                title: "Search posts",
                systemImage: "magnifyingglass",
                description: "Find posts by their text or author."
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if posts.isEmpty {
            IMEmptyState(
                title: "No matches",
                systemImage: "magnifyingglass",
                description: "No posts match “\(trimmed)”."
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(posts, id: \.id) { post in
                        resultRow(post)
                    }
                }
            }
        }
    }

    private func resultRow(_ post: SocialPost) -> some View {
        let author = model.user(post.authorID)
        return Button {
            model.openSearchResult(post.id)
        } label: {
            IMListRow(showsChevron: true, leading: {
                IMAvatar(url: author.avatarURL, initials: author.initials, size: .sm)
            }, content: {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.xs) {
                        Text(author.name)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(IMTheme.Text.primary)
                        Text(author.handle)
                            .font(.caption2)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    Text(post.text)
                        .font(.footnote)
                        .foregroundStyle(IMTheme.Text.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            })
        }
        .buttonStyle(.plain)
    }
}
