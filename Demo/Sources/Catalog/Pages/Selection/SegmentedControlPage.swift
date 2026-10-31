import SwiftUI
import iOSMtrls

struct SegmentedControlPage: View {
    static let entry = ComponentEntry(
        id: "segmentedControl",
        category: .selection,
        title: "Segmented Control",
        summary: "Pick one of a few short options",
        systemImage: "rectangle.split.3x1",
        keywords: ["IMSegmentedControl", "Picker", "segmented", "filter", "range", "toggle"],
        related: ["menuPicker", "tabs", "chipGroup", "datePicker"]
    ) { SegmentedControlPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            RangePicker()
                .padding(.horizontal, IMTheme.Spacing.lg)
        } examples: {
            ExampleGroup("Variants") {
                Example("Two options") { LayoutPicker() }
                Example("Enum values") { SortOrderPicker() }
            }

            ExampleGroup("States") {
                Example("Disabled") {
                    // example: Disabled
                    IMSegmentedControl(
                        selection: .constant("week"),
                        options: [
                            .init(label: "Day", value: "day"),
                            .init(label: "Week", value: "week"),
                            .init(label: "Month", value: "month"),
                        ]
                    )
                    .disabled(true)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Above a card") { ActivityFilter() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "selection", type: "Binding<Value>",
            "The selected option's value. Tapping a segment writes its value here."
        ),
        .init(
            "options", type: "[IMSegmentedControl<Value>.Option]",
            "The segments, in order. Each `Option(label:value:)` pairs display text with the value it selects; values must be unique and `Hashable`."
        ),
        .init(
            ".disabled(_:)", type: "Bool", default: "false",
            "SwiftUI's enabled environment. Dims the control and stops taps."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("It is a system segmented `Picker`, so VoiceOver reads each segment's label with its position and selected state, and announces changes. The picker's own label is empty, so keep a nearby heading in the reading order when the choice needs context."),
        .dynamicType("Segment labels scale with text size and the control grows taller. At accessibility sizes, keep labels to one short word or switch to `IMMenuPicker`."),
        .reduceMotion("The selection slide is the system's own and follows the system setting; the package adds no motion."),
    ]
}

private struct RangePicker: View {
    @State private var range = "week"

    var body: some View {
        IMSegmentedControl(
            selection: $range,
            options: [
                .init(label: "Day", value: "day"),
                .init(label: "Week", value: "week"),
                .init(label: "Month", value: "month"),
            ]
        )
    }
}

// example: Two options
private struct LayoutPicker: View {
    @State private var layout = "list"

    var body: some View {
        IMSegmentedControl(
            selection: $layout,
            options: [
                .init(label: "List", value: "list"),
                .init(label: "Grid", value: "grid"),
            ]
        )
    }
}
// end example

// example: Enum values
private enum SortOrder: String, CaseIterable {
    case newest = "Newest"
    case oldest = "Oldest"
    case popular = "Popular"
}

private struct SortOrderPicker: View {
    @State private var order = SortOrder.newest

    var body: some View {
        IMSegmentedControl(
            selection: $order,
            options: SortOrder.allCases.map { .init(label: $0.rawValue, value: $0) }
        )
    }
}
// end example

// example: Above a card
private struct ActivityFilter: View {
    @State private var scope = "mine"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMSegmentedControl(
                selection: $scope,
                options: [
                    .init(label: "Mine", value: "mine"),
                    .init(label: "Shared", value: "shared"),
                ]
            )
            IMListRow(
                title: scope == "mine" ? "Trip to Lisbon" : "Team offsite",
                subtitle: scope == "mine" ? "Edited today" : "Shared by Ada Lovelace"
            )
            .imCard()
        }
    }
}
// end example
