import SwiftUI
import iOSMtrls

struct SearchFieldPage: View {
    static let entry = ComponentEntry(
        id: "searchField",
        category: .inputs,
        title: "Search Field",
        summary: "Search input with a Cancel button",
        systemImage: "magnifyingglass",
        keywords: ["IMSearchField", "search", "searchable", "filter", "cancel", "magnifyingglass"]
    ) { SearchFieldPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewField()
                .background(IMTheme.Surface.primary)
        } loaded: {
            FilteredList()
        }
    }

}

private struct PreviewField: View {
    @State private var query = ""

    var body: some View {
        IMSearchField(text: $query)
    }
}

private struct FilteredList: View {
    @State private var query = ""
    private let cities = ["Amsterdam", "Berlin", "Copenhagen", "Lisbon", "Oslo", "Prague"]

    private var matches: [String] {
        query.isEmpty ? cities : cities.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(spacing: 0) {
            IMSearchField(text: $query, placeholder: "Search cities")
            ForEach(matches, id: \.self) { city in
                IMDivider(inset: IMTheme.Spacing.lg)
                Text(city)
                    .foregroundStyle(IMTheme.Text.primary)
                    .imRowPadding()
            }
        }
        .imCard()
    }
}
