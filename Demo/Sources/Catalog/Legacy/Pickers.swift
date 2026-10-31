import SwiftUI
import iOSMtrls

struct LegacyIMSegmentedControlPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imSegmentedControl",
        section: .pickers,
        title: "Segmented Control",
        tileTitle: "Segmented",
        subtitle: "One choice from a small set",
        intro: "Generic-over-Hashable wrapper around Picker(.segmented). For choosing one option from a small fixed set.",
        systemImage: "rectangle.split.3x1.fill"
    ) { LegacyIMSegmentedControlPage() }

    enum Mode: String, Hashable, CaseIterable { case all, mine, archived }
    @State private var mode: Mode = .all

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                IMSegmentedControl(
                    selection: $mode,
                    options: [
                        .init(label: "All", value: .all),
                        .init(label: "Mine", value: .mine),
                        .init(label: "Archived", value: .archived),
                    ]
                )
            }
        }
    }
}

struct LegacyIMMenuPickerPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imMenuPicker",
        section: .pickers,
        title: "Menu Picker",
        tileTitle: "Menu",
        subtitle: "Row that opens a menu",
        intro: "Flat row picker that opens a menu when tapped. Shows the current selection trailing the label; tap to choose from a list. Place it in a card or section for the surface.",
        systemImage: "filemenu.and.selection"
    ) { LegacyIMMenuPickerPage() }

    enum Sort: String, CaseIterable, Hashable {
        case newest, oldest, popular

        var title: String {
            switch self {
            case .newest:  return "Newest"
            case .oldest:  return "Oldest"
            case .popular: return "Most replied"
            }
        }
    }

    @State private var cardSort: Sort = .newest
    @State private var flatSort: Sort = .newest

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMMenuPicker(
                    "Sort by",
                    selection: $flatSort,
                    options: Sort.allCases,
                    display: { $0.title }
                )
            } card: {
                IMMenuPicker(
                    "Sort by",
                    selection: $cardSort,
                    options: Sort.allCases,
                    display: { $0.title }
                )
            }
        }
    }
}

struct LegacyIMColorPickerPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imColorPicker",
        section: .pickers,
        title: "Color Picker",
        tileTitle: "Color",
        subtitle: "Row with system color well",
        intro: "Flat row wrapper around SwiftUI's ColorPicker. Caller's label leading, the system color swatch trailing — tap to open the full system color picker sheet. Place it in a card or section for the surface.",
        systemImage: "eyedropper"
    ) { LegacyIMColorPickerPage() }

    @State private var cardColor: Color = .indigo
    @State private var flatColor: Color = .indigo

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMColorPicker("Accent", selection: $flatColor)
            } card: {
                IMColorPicker("Accent", selection: $cardColor)
            }
        }
    }
}

struct LegacyIMSliderPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imSlider",
        section: .pickers,
        title: "Slider",
        subtitle: "Continuous value picker",
        intro: "Continuous value picker with optional leading/trailing icons. Flat by nature — the track and thumb use the system's tint. Place it in a card or section for the surface.",
        systemImage: "slider.horizontal.3"
    ) { LegacyIMSliderPage() }

    @State private var cardVolume: Double = 0.4
    @State private var flatVolume: Double = 0.4

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMSlider(
                    value: $flatVolume,
                    in: 0...1,
                    label: "Volume",
                    leading: .icon("speaker.fill"),
                    trailing: .icon("speaker.wave.3.fill")
                )
            } card: {
                IMSlider(
                    value: $cardVolume,
                    in: 0...1,
                    label: "Volume",
                    leading: .icon("speaker.fill"),
                    trailing: .icon("speaker.wave.3.fill")
                )
            }
        }
    }
}

struct LegacyIMStepperPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imStepper",
        section: .pickers,
        title: "Stepper",
        subtitle: "Integer increment control",
        intro: "Integer increment/decrement row control. Labels the value; the +/- buttons sit trailing. Flat by nature — place it in a card or section for the surface.",
        systemImage: "plus.forwardslash.minus"
    ) { LegacyIMStepperPage() }

    @State private var cardQuantity: Int = 1
    @State private var flatQuantity: Int = 1

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                IMStepper("Quantity", value: $flatQuantity, in: 1...20)
            } card: {
                IMStepper("Quantity", value: $cardQuantity, in: 1...20)
            }
        }
    }
}

struct LegacyDatePickerCardPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "datePickerCard",
        section: .pickers,
        title: "Date Picker",
        tileTitle: "Date",
        subtitle: "Flat row date & time picker",
        intro: "Flat row style for SwiftUI's DatePicker (.imRow). Caller's label leading, system compact date/time picker trailing. Place it in a card or section for the surface.",
        systemImage: "calendar"
    ) { LegacyDatePickerCardPage() }

    @State private var cardDate: Date = Date()
    @State private var flatDate: Date = Date()

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                DatePicker("Due", selection: $flatDate, displayedComponents: .date)
                    .datePickerStyle(.imRow)
            } card: {
                DatePicker("Due", selection: $cardDate, displayedComponents: .date)
                    .datePickerStyle(.imRow)
            }
        }
    }
}

struct LegacyToggleCardPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "toggleCard",
        section: .pickers,
        title: "Toggle",
        subtitle: "Flat row switch",
        intro: "Flat row style for SwiftUI's Toggle (.imRow). Renders the caller's label leading and the stock iOS toggle indicator trailing. Place it in a card or section for the surface.",
        systemImage: "switch.2"
    ) { LegacyToggleCardPage() }

    @State private var cardToggle: Bool = true
    @State private var flatToggle: Bool = true

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyWidgetCatalogPair {
                Toggle("Notifications", isOn: $flatToggle)
                    .toggleStyle(.imRow)
            } card: {
                Toggle("Notifications", isOn: $cardToggle)
                    .toggleStyle(.imRow)
            }
        }
    }
}

struct LegacyIMSelectionCheckPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imSelectionCheck",
        section: .pickers,
        title: "Selection Check",
        tileTitle: "Select",
        subtitle: "Checkmark for selectable tiles",
        intro: "The selection checkmark for a selectable photo or album tile — a white checkmark.circle.fill with a glyph-legibility shadow so it stays readable over any image. Apply .imSelectionCheck(isSelected) to gate it on the top-trailing corner; nothing draws while unselected.",
        systemImage: "checkmark.circle.fill"
    ) { LegacyIMSelectionCheckPage() }

    private struct Tile: Identifiable {
        let id: Int
        let color: Color
        let selected: Bool
    }

    // Light, dark, and mid-tone stand-in "photos" so the checkmark's
    // legibility shadow reads over each; the last tile is unselected.
    private let tiles: [Tile] = [
        Tile(id: 0, color: Color(red: 0.85, green: 0.87, blue: 0.90), selected: true),
        Tile(id: 1, color: Color(red: 0.20, green: 0.22, blue: 0.28), selected: true),
        Tile(id: 2, color: Color(red: 0.62, green: 0.78, blue: 0.72), selected: false),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Tiles") {
                HStack(spacing: IMTheme.Spacing.md) {
                    ForEach(tiles) { tile in
                        RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                            .fill(tile.color)
                            .frame(height: 96)
                            .frame(maxWidth: .infinity)
                            .imSelectionCheck(tile.selected)
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

enum LegacyPickersPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyToggleCardPage.entry,
        LegacyIMSegmentedControlPage.entry,
        LegacyIMMenuPickerPage.entry,
        LegacyDatePickerCardPage.entry,
        LegacyIMColorPickerPage.entry,
        LegacyIMSliderPage.entry,
        LegacyIMStepperPage.entry,
        LegacyIMSelectionCheckPage.entry,
    ]
}
