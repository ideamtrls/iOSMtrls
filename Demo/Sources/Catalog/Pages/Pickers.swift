import SwiftUI
import iOSMtrls

struct IMSegmentedControlPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imSegmentedControl",
        section: .pickers,
        title: "Segmented Control",
        tileTitle: "Segmented",
        subtitle: "One choice from a small set",
        intro: "Generic-over-Hashable wrapper around Picker(.segmented). For choosing one option from a small fixed set.",
        systemImage: "rectangle.split.3x1.fill"
    ) { IMSegmentedControlPage() }

    enum Mode: String, Hashable, CaseIterable { case all, mine, archived }
    @State private var mode: Mode = .all

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Default") {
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

struct IMMenuPickerPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imMenuPicker",
        section: .pickers,
        title: "Menu Picker",
        tileTitle: "Menu",
        subtitle: "Row that opens a menu",
        intro: "Flat row picker that opens a menu when tapped. Shows the current selection trailing the label; tap to choose from a list. Place it in a card or section for the surface.",
        systemImage: "filemenu.and.selection"
    ) { IMMenuPickerPage() }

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
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMMenuPicker(
                    label: "Sort by",
                    selection: $flatSort,
                    options: Sort.allCases,
                    display: { $0.title }
                )
            } card: {
                IMMenuPicker(
                    label: "Sort by",
                    selection: $cardSort,
                    options: Sort.allCases,
                    display: { $0.title }
                )
            }
        }
    }
}

struct IMColorPickerPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imColorPicker",
        section: .pickers,
        title: "Color Picker",
        tileTitle: "Color",
        subtitle: "Row with system color well",
        intro: "Flat row wrapper around SwiftUI's ColorPicker. Caller's label leading, the system color swatch trailing — tap to open the full system color picker sheet. Place it in a card or section for the surface.",
        systemImage: "eyedropper"
    ) { IMColorPickerPage() }

    @State private var cardColor: Color = .indigo
    @State private var flatColor: Color = .indigo

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMColorPicker("Accent", selection: $flatColor)
            } card: {
                IMColorPicker("Accent", selection: $cardColor)
            }
        }
    }
}

struct IMSliderPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imSlider",
        section: .pickers,
        title: "Slider",
        subtitle: "Continuous value picker",
        intro: "Continuous value picker with optional leading/trailing icons. Flat by nature — the track and thumb use the system's tint. Place it in a card or section for the surface.",
        systemImage: "slider.horizontal.3"
    ) { IMSliderPage() }

    @State private var cardVolume: Double = 0.4
    @State private var flatVolume: Double = 0.4

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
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

struct IMStepperPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imStepper",
        section: .pickers,
        title: "Stepper",
        subtitle: "Integer increment control",
        intro: "Integer increment/decrement row control. Labels the value; the +/- buttons sit trailing. Flat by nature — place it in a card or section for the surface.",
        systemImage: "plus.forwardslash.minus"
    ) { IMStepperPage() }

    @State private var cardQuantity: Int = 1
    @State private var flatQuantity: Int = 1

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                IMStepper(value: $flatQuantity, in: 1...20, label: "Quantity")
            } card: {
                IMStepper(value: $cardQuantity, in: 1...20, label: "Quantity")
            }
        }
    }
}

struct DatePickerCardPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "datePickerCard",
        section: .pickers,
        title: "Date Picker",
        tileTitle: "Date",
        subtitle: "Flat row date & time picker",
        intro: "Flat row style for SwiftUI's DatePicker (.imRow). Caller's label leading, system compact date/time picker trailing. Place it in a card or section for the surface.",
        systemImage: "calendar"
    ) { DatePickerCardPage() }

    @State private var cardDate: Date = Date()
    @State private var flatDate: Date = Date()

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                DatePicker("Due", selection: $flatDate, displayedComponents: .date)
                    .datePickerStyle(.imRow)
            } card: {
                DatePicker("Due", selection: $cardDate, displayedComponents: .date)
                    .datePickerStyle(.imRow)
            }
        }
    }
}

struct ToggleCardPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "toggleCard",
        section: .pickers,
        title: "Toggle",
        subtitle: "Flat row switch",
        intro: "Flat row style for SwiftUI's Toggle (.imRow). Renders the caller's label leading and the stock iOS toggle indicator trailing. Place it in a card or section for the surface.",
        systemImage: "switch.2"
    ) { ToggleCardPage() }

    @State private var cardToggle: Bool = true
    @State private var flatToggle: Bool = true

    var body: some View {
        ComponentPage(entry: Self.entry) {
            widgetCatalogPair {
                Toggle("Notifications", isOn: $flatToggle)
                    .toggleStyle(.imRow)
            } card: {
                Toggle("Notifications", isOn: $cardToggle)
                    .toggleStyle(.imRow)
            }
        }
    }
}

struct IMSelectionCheckPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imSelectionCheck",
        section: .pickers,
        title: "Selection Check",
        tileTitle: "Select",
        subtitle: "Checkmark for selectable tiles",
        intro: "The selection checkmark for a selectable photo or album tile — a white checkmark.circle.fill with a glyph-legibility shadow so it stays readable over any image. Apply .imSelectionCheck(isSelected) to gate it on the top-trailing corner; nothing draws while unselected.",
        systemImage: "checkmark.circle.fill"
    ) { IMSelectionCheckPage() }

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
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Tiles") {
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

enum PickersPages {
    @MainActor static let entries: [ComponentEntry] = [
        ToggleCardPage.entry,
        IMSegmentedControlPage.entry,
        IMMenuPickerPage.entry,
        DatePickerCardPage.entry,
        IMColorPickerPage.entry,
        IMSliderPage.entry,
        IMStepperPage.entry,
        IMSelectionCheckPage.entry,
    ]
}
