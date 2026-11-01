import SwiftUI
import iOSMtrls

struct ChipGroupPage: View {
    static let entry = ComponentEntry(
        id: "chipGroup",
        category: .selection,
        title: "Chip Group",
        summary: "Wrapping chips for one or many choices",
        systemImage: "tag.circle",
        keywords: ["IMChipGroup", "chip", "filter", "tags", "multi-select", "flow layout", "Set"],
        related: ["segmentedControl", "tag", "menuPicker", "galleryScene"]
    ) { ChipGroupPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            GenreChips()
        } playground: {
            ChipGroupPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Custom label") { MoodChips() }
                Example("Plain strings") { TopicChips() }
                Example("Single choice") { PlaceFilterChips() }
            }

            ExampleGroup("Sizes") {
                Example("Wider spacing") { SpacedChips() }
            }

            ExampleGroup("Composition") {
                Example("Filter in a card") { FilterCard() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "items", type: "[Item]",
            "The chips' source data, in order."
        ),
        .init(
            "id", type: "KeyPath<Item, ID>",
            "Identity of each item. Omit it when `Item` is `Identifiable`; `selection` then holds `Item.ID`s."
        ),
        .init(
            "label", type: "KeyPath<Item, String>",
            "String-convenience form: the chip's text, in caption semibold. Use the trailing builder instead for custom labels."
        ),
        .init(
            "selection", type: "Binding<Set<ID>> or Binding<ID>",
            "The selected ids. With a set, tapping a chip inserts or removes its id. With a single `ID`, tapping a chip chooses it, and tapping the chosen chip keeps it chosen."
        ),
        .init(
            "spacing", type: "CGFloat?", default: "nil",
            "Gap between chips, horizontally and between rows. `nil` uses the token set's `spacing.sm`."
        ),
        .init(
            "label", type: "(Item) -> some View",
            "Trailing builder form: any label view per item, wrapped in the same capsule. Replaces the `label:` key path."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Each chip is a button that reads its label. Chips in the selection also carry the selected trait, so VoiceOver announces them as selected, not just by fill color."),
        .voiceOver("In a single-choice group the chosen chip reads as selected; tapping it again keeps it."),
        .dynamicType("Chips use the caption style and scale with text size. Rows wrap onto more lines, and a chip wider than the container wraps its own label instead of overflowing."),
        .touchTarget("A chip draws about 28 pt tall but takes taps 44 pt tall, reaching into the gap between rows; a tap on a chip's label always reaches that chip."),
        .contrast("Selected chips use white text on the accent color; unselected chips use primary text on the neutral fill with a hairline."),
        .reduceMotion("The fill cross-fades over 0.15 s (`IMTokens.Motion.selectionFade`) with no movement. Under Reduce Motion it routes through `resolved` and uses the gentle `overlayFade` ease instead."),
    ]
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

// example: Custom label
private struct Mood: Identifiable {
    let id: String
    let symbol: String
}

private struct MoodChips: View {
    private let moods = [
        Mood(id: "Calm", symbol: "leaf"),
        Mood(id: "Focus", symbol: "scope"),
        Mood(id: "Energy", symbol: "bolt"),
        Mood(id: "Sleep", symbol: "moon"),
    ]
    @State private var picked: Set<String> = ["Focus"]

    var body: some View {
        IMChipGroup(moods, selection: $picked) { mood in
            Label(mood.id, systemImage: mood.symbol)
        }
    }
}
// end example

// example: Plain strings
private struct TopicChips: View {
    private let topics = ["Swift", "Design", "Travel", "Cooking", "Music"]
    @State private var picked: Set<String> = ["Swift", "Design"]

    var body: some View {
        IMChipGroup(topics, id: \.self, label: \.self, selection: $picked)
    }
}
// end example

// example: Single choice
private struct PlaceFilterChips: View {
    private let filters = ["All", "Favorites", "Brooklyn", "Kyoto", "Lisbon", "Reykjavík"]
    @State private var filter = "All"

    var body: some View {
        IMChipGroup(filters, id: \.self, label: \.self, selection: $filter)
    }
}
// end example

// example: Wider spacing
private struct SpacedChips: View {
    private let sizes = ["XS", "S", "M", "L", "XL"]
    @State private var picked: Set<String> = ["M"]

    var body: some View {
        IMChipGroup(sizes, id: \.self, label: \.self, selection: $picked, spacing: IMTheme.Spacing.lg)
    }
}
// end example

// example: Filter in a card
private struct FilterCard: View {
    @State private var picked: Set<Int> = [1]

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            Text("Genres")
                .font(.headline)
            IMChipGroup(genres, label: \.name, selection: $picked)
            Text("\(picked.count) selected")
                .font(.footnote)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(IMTheme.Spacing.lg)
        .imCard()
    }
}
// end example

/// Label style, spacing, and chip count, live.
private struct ChipGroupPlayground: View {
    @State private var showsIcons = false
    @State private var wideSpacing = false
    @State private var count = 6
    @State private var picked: Set<Int> = [2, 4]

    private var shown: [Genre] { Array(genres.prefix(count)) }

    var body: some View {
        Playground {
            Group {
                if showsIcons {
                    IMChipGroup(shown, selection: $picked, spacing: spacing) { genre in
                        Label(genre.name, systemImage: "music.note")
                    }
                } else {
                    IMChipGroup(shown, label: \.name, selection: $picked, spacing: spacing)
                }
            }
        } controls: {
            IMStepper("Chips", value: $count, in: 2...8)
            Toggle("Icon labels", isOn: $showsIcons)
                .toggleStyle(.imRow)
            Toggle("Wide spacing", isOn: $wideSpacing)
                .toggleStyle(.imRow)
        } code: {
            if showsIcons {
                "IMChipGroup(genres, selection: $picked\(spacingArgument)) { genre in"
                "    Label(genre.name, systemImage: \"music.note\")"
                "}"
            } else {
                "IMChipGroup(genres, label: \\.name, selection: $picked\(spacingArgument))"
            }
        }
    }

    private var spacing: CGFloat? { wideSpacing ? IMTheme.Spacing.lg : nil }
    private var spacingArgument: String { wideSpacing ? ", spacing: IMTheme.Spacing.lg" : "" }
}
