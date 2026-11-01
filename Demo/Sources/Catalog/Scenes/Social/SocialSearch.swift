import SwiftUI
import iOSMtrls

/// The search sheet's content, under its "Search" title: an autofocused field
/// and topic chips over the matching posts. A result closes the sheet and
/// opens its post.
struct SocialSearchSheet: View {
    let model: SocialModel

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSearchField(
                text: $model.searchQuery,
                placeholder: "Search posts and people",
                autofocus: .caretAtEnd,
                onCancel: { model.searching = false }
            )
            .imCard()

            IMChipGroup(SocialTopic.allCases, label: \.title, selection: $model.searchTopics)

            results
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var results: some View {
        let posts = model.searchResults
        if model.isSearchIdle {
            emptyState(
                "Search posts",
                description: "Find posts by what they say, who wrote them, or their topic."
            )
        } else if posts.isEmpty {
            let query = model.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            emptyState(
                "No matches",
                description: query.isEmpty ? "No posts in these topics yet." : "No posts match “\(query)”."
            )
        } else {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(posts) { post in
                        SocialPostRow(post: post, model: model) {
                            model.openSearchResult(post.id)
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func emptyState(_ title: String, description: String) -> some View {
        IMEmptyState(title, systemImage: "magnifyingglass", description: description)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
