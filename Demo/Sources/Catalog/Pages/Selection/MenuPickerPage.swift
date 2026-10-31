import SwiftUI
import iOSMtrls

struct MenuPickerPage: View {
    static let entry = ComponentEntry(
        id: "menuPicker",
        category: .selection,
        title: "Menu Picker",
        summary: "Row that opens a menu of options",
        systemImage: "chevron.up.chevron.down",
        keywords: ["IMMenuPicker", "Picker", "Menu", "dropdown", "sort", "row"],
        related: ["segmentedControl", "chipGroup", "toggle", "section"]
    ) { MenuPickerPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            SortRow()
                .background(IMTheme.Surface.primary)
        } card: {
            SortRow()
                .imCard()
        } playground: {
            MenuPickerPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Custom label") {
                    FlatCustomLabel()
                } card: {
                    CardCustomLabel()
                }
                ExamplePair("Disabled") {
                    FlatDisabled()
                } card: {
                    CardDisabled()
                }
                ExamplePair("In a section") {
                    FlatSection()
                } card: {
                    CardSection()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "label", type: "String",
            "String-convenience leading label, rendered as headline `Text`. Leads the init, like `Picker`."
        ),
        .init(
            "selection", type: "Binding<Value>",
            "The selected option. Choosing a menu entry writes it here."
        ),
        .init(
            "options", type: "[Value]",
            "The choices, in menu order. `Value` is `Hashable`."
        ),
        .init(
            "display", type: "(Value) -> String",
            "Text for an option, used for both the menu entries and the trailing current-value readout."
        ),
        .init(
            "label", type: "() -> some View",
            "Builder form of the leading label (an icon `Label`, composite view). Runs once; the picker stores the built view. Replaces the string `label`."
        ),
        .init(
            ".disabled(_:)", type: "Bool", default: "false",
            "SwiftUI's enabled environment. Dims the row and stops it opening."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The row is a system `Menu` button: VoiceOver reads the label and current value, and activating it opens the menu, where the current option shows a checkmark."),
        .dynamicType("The label and value scale with text size and the row grows to fit; the label uses the shared picker-row treatment. At accessibility sizes the value and chevron move under the label, aligned with its leading edge."),
        .touchTarget("The whole row, padding included, opens the menu — not only the chevron."),
        .reduceMotion("The menu presentation is the system's; the package adds no motion."),
    ]
}

private struct SortRow: View {
    @State private var sort = "Newest"

    var body: some View {
        IMMenuPicker(
            "Sort by",
            selection: $sort,
            options: ["Newest", "Oldest", "A–Z"],
            display: { $0 }
        )
    }
}

// example: Custom label / Flat
private struct FlatCustomLabel: View {
    @State private var sort = "Newest"

    var body: some View {
        IMMenuPicker(
            selection: $sort,
            options: ["Newest", "Oldest", "A–Z"],
            display: { $0 }
        ) {
            Label("Sort by", systemImage: "arrow.up.arrow.down")
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Custom label / Card
private struct CardCustomLabel: View {
    @State private var sort = "Newest"

    var body: some View {
        IMMenuPicker(
            selection: $sort,
            options: ["Newest", "Oldest", "A–Z"],
            display: { $0 }
        ) {
            Label("Sort by", systemImage: "arrow.up.arrow.down")
        }
        .imCard()
    }
}
// end example

// example: Disabled / Flat
private struct FlatDisabled: View {
    var body: some View {
        IMMenuPicker(
            "Sort by",
            selection: .constant("Newest"),
            options: ["Newest", "Oldest", "A–Z"],
            display: { $0 }
        )
        .disabled(true)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Disabled / Card
private struct CardDisabled: View {
    var body: some View {
        IMMenuPicker(
            "Sort by",
            selection: .constant("Newest"),
            options: ["Newest", "Oldest", "A–Z"],
            display: { $0 }
        )
        .disabled(true)
        .imCard()
    }
}
// end example

// example: In a section / Flat
private struct FlatSection: View {
    @State private var quality = "Standard"
    @State private var sleepTimer = "Off"

    var body: some View {
        VStack(spacing: 0) {
            IMMenuPicker(
                "Streaming quality",
                selection: $quality,
                options: ["Low", "Standard", "High"],
                display: { $0 }
            )
            IMDivider(inset: IMTheme.Spacing.lg)
            IMMenuPicker(
                "Sleep timer",
                selection: $sleepTimer,
                options: ["Off", "15 minutes", "30 minutes", "1 hour"],
                display: { $0 }
            )
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: In a section / Card
private struct CardSection: View {
    @State private var quality = "Standard"
    @State private var sleepTimer = "Off"

    var body: some View {
        VStack(spacing: 0) {
            IMMenuPicker(
                "Streaming quality",
                selection: $quality,
                options: ["Low", "Standard", "High"],
                display: { $0 }
            )
            IMDivider(inset: IMTheme.Spacing.lg)
            IMMenuPicker(
                "Sleep timer",
                selection: $sleepTimer,
                options: ["Off", "15 minutes", "30 minutes", "1 hour"],
                display: { $0 }
            )
        }
        .imCard()
    }
}
// end example

/// Option count and label style, live.
private struct MenuPickerPlayground: View {
    @State private var optionCount = 3
    @State private var showsIcon = false
    @State private var selection = "Newest"

    private static let all = ["Newest", "Oldest", "A–Z", "Most Played", "Recently Added"]

    private var options: [String] { Array(Self.all.prefix(optionCount)) }

    var body: some View {
        Playground {
            Group {
                if showsIcon {
                    IMMenuPicker(
                        selection: $selection,
                        options: options,
                        display: { $0 }
                    ) {
                        Label("Sort by", systemImage: "arrow.up.arrow.down")
                    }
                } else {
                    IMMenuPicker("Sort by", selection: $selection, options: options, display: { $0 })
                }
            }
            .imCard()
            .onChange(of: optionCount) {
                if !options.contains(selection) { selection = options[0] }
            }
        } controls: {
            IMStepper("Options", value: $optionCount, in: 2...5)
            Toggle("Icon label", isOn: $showsIcon)
                .toggleStyle(.imRow)
        } code: {
            "IMMenuPicker("
            if showsIcon {
                "    selection: $sort,"
                "    options: \(options.map(\.swiftLiteral).joined(separator: ", ").bracketed),"
                "    display: { $0 }"
                ") {"
                "    Label(\"Sort by\", systemImage: \"arrow.up.arrow.down\")"
                "}"
            } else {
                "    \"Sort by\","
                "    selection: $sort,"
                "    options: \(options.map(\.swiftLiteral).joined(separator: ", ").bracketed),"
                "    display: { $0 }"
                ")"
            }
            ".imCard()"
        }
    }
}

private extension String {
    var bracketed: String { "[" + self + "]" }
}
