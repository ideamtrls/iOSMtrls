import SwiftUI
import iOSMtrls

struct ChipGroupPage: View {
    static let entry = ComponentEntry(
        id: "chipGroup",
        category: .selection,
        title: "Chip Group",
        summary: "Wrapping chips for one or many choices",
        systemImage: "tag.circle",
        keywords: ["IMChipGroup", "chip", "filter", "tags", "multi-select", "flow layout", "Set", "frosted", "frost", "IMSurfaceFill"]
    ) { ChipGroupPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            GenreChips()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedPlaceFilters()

                PlaceFilters()
            }
        }
    }

}

private struct Genre: Identifiable {
    let id: Int
    let name: String
}

private let genres = [
    Genre(id: 1, name: "Ambient"),
    Genre(id: 2, name: "Jazz"),
    Genre(id: 3, name: "Post-Rock"),
    Genre(id: 4, name: "Electronic"),
    Genre(id: 5, name: "Folk"),
    Genre(id: 6, name: "Classical"),
    Genre(id: 7, name: "Hip-Hop"),
    Genre(id: 8, name: "Soundtrack"),
]

private struct GenreChips: View {
    @State private var picked: Set<Int> = [2, 4]

    var body: some View {
        IMChipGroup(genres, label: \.name, selection: $picked)
    }
}

private struct Mood: Identifiable {
    let id: String
    let symbol: String
}

private let moods = [
    Mood(id: "Quiet", symbol: "leaf"),
    Mood(id: "Outdoors", symbol: "sun.max"),
    Mood(id: "Late night", symbol: "moon"),
    Mood(id: "Good coffee", symbol: "cup.and.saucer"),
    Mood(id: "Live music", symbol: "music.note"),
]

private let cities = ["All", "Brooklyn", "Kyoto", "Lisbon", "Reykjavík"]

private struct PlaceFilters: View {
    @State private var city = "All"
    @State private var picked: Set<String> = ["Quiet", "Good coffee"]

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            IMChipGroup(cities, id: \.self, label: \.self, selection: $city)
            IMDivider()
            IMChipGroup(moods, selection: $picked) { mood in
                Label(mood.id, systemImage: mood.symbol)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: .imBlock)
    }
}

/// The filters over a photo: frosted chips, the chosen ones in the accent.
private struct FrostedPlaceFilters: View {
    @State private var city = "Kyoto"
    @State private var picked: Set<String> = ["Quiet", "Good coffee"]

    var body: some View {
        FrostedOverArt {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMChipGroup(cities, id: \.self, label: \.self, selection: $city)
                IMChipGroup(moods, selection: $picked) { mood in
                    Label(mood.id, systemImage: mood.symbol)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
