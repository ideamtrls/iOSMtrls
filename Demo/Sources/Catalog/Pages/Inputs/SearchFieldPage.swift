import SwiftUI
import iOSMtrls

struct SearchFieldPage: View {
    static let entry = ComponentEntry(
        id: "searchField",
        category: .inputs,
        title: "Search Field",
        summary: "Search input with a Cancel button",
        systemImage: "magnifyingglass",
        keywords: ["IMSearchField", "search", "searchable", "filter", "cancel", "magnifyingglass", "frosted", "frost", "IMSurfaceFill"]
    ) { SearchFieldPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewField()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedOverArt {
                    FilteredList(limit: 3)
                }

                FilteredList()
            }
        }
    }

}

private struct PreviewField: View {
    @State private var query = ""

    var body: some View {
        IMSearchField(text: $query)
    }
}

/// A search field over a card of the cities it filters as you type,
/// showing the first `limit` that match when it has one.
private struct FilteredList: View {
    var limit: Int?

    @State private var query = ""
    private let cities = ["Amsterdam", "Berlin", "Copenhagen", "Lisbon", "Oslo", "Prague"]

    private var matches: [String] {
        let matches = query.isEmpty ? cities : cities.filter { $0.localizedCaseInsensitiveContains(query) }
        return limit.map { Array(matches.prefix($0)) } ?? matches
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMSearchField(text: $query, placeholder: "Search cities")
                .imCard()

            if !matches.isEmpty {
                VStack(spacing: 0) {
                    ForEach(matches, id: \.self) { city in
                        if city != matches.first {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                        Text(city)
                            .foregroundStyle(IMTheme.Text.primary)
                            .imRowPadding()
                    }
                }
                .imCard()
            }
        }
    }
}
