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
            "The selected option. Choosing an option in the spotlight writes it here."
        ),
        .init(
            "options", type: "[Value]",
            "The choices, in the order the spotlight lists them. `Value` is `Hashable`."
        ),
        .init(
            "display", type: "(Value) -> String",
            "Text for an option, used for both its row in the spotlight and the trailing current-value readout."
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
        .voiceOver("The row reads as one button with its label and current value. Activating it brings the options into the spotlight, under the field's name; each option is a button, the current one marked selected, and the escape gesture puts it away."),
        .dynamicType("The label and value scale with text size and the row grows to fit; the label uses the shared picker-row treatment. At accessibility sizes the value and chevron move under the label, aligned with its leading edge."),
        .touchTarget("The whole row, padding included, opens the spotlight — not only the chevron. Each option is a full row, far above 44 pt."),
        .reduceMotion("The spotlight fades in, with no movement, and closes instantly."),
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

private extension String {
    var bracketed: String { "[" + self + "]" }
}
