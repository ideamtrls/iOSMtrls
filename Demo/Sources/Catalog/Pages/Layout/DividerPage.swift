import SwiftUI
import iOSMtrls

struct DividerPage: View {
    static let entry = ComponentEntry(
        id: "divider",
        category: .layout,
        title: "Divider",
        summary: "Themed hairline with an optional leading inset",
        systemImage: "minus",
        keywords: ["IMDivider", "separator", "hairline", "inset", "rule"],
        related: ["hairline", "listRow", "card", "section"]
    ) { DividerPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewDividers()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewDividers()
                .imCard()
        } playground: {
            DividerPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Full width") {
                    FlatTextDividers()
                } card: {
                    CardTextDividers()
                }
                ExamplePair("Aligned with list rows") {
                    FlatRowDividers()
                } card: {
                    CardRowDividers()
                }
            }

            ExampleGroup("Composition") {
                Example("Between sections of a card") {
                    // example: Between sections of a card
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        Text("Order total")
                            .font(.headline)
                        IMDivider()
                        Text("2 items, $48.00")
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "inset", type: "CGFloat", default: "0",
            "Leading padding in points. Pass `IMTheme.Spacing.lg` to line up with control rows and content padded with `.imRowPadding()`, or `IMTheme.Input.inset` (14 by default) to line up with `IMListRow`'s leading edge."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Purely visual. It has no label or trait, so VoiceOver skips it."),
        .dynamicType("A fixed hairline thickness that doesn't scale with text size; it stretches to the width it is given."),
        .reduceMotion("No motion."),
        .contrast("Uses `IMTheme.separator`, which adapts to light and dark. It is intentionally subtle, so never use it as the only cue that content is grouped."),
    ]
}

private struct PreviewDividers: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("Inbox")
                .imRowPadding()
            IMDivider()
            Text("Archive")
                .imRowPadding()
        }
        .foregroundStyle(IMTheme.Text.primary)
    }
}

// example: Full width / Flat
private struct FlatTextDividers: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("Profile")
                .imRowPadding()
            IMDivider()
            Text("Security")
                .imRowPadding()
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Full width / Card
private struct CardTextDividers: View {
    var body: some View {
        VStack(spacing: 0) {
            Text("Profile")
                .imRowPadding()
            IMDivider()
            Text("Security")
                .imRowPadding()
        }
        .imCard()
    }
}
// end example

// example: Aligned with list rows / Flat
private struct FlatRowDividers: View {
    var body: some View {
        VStack(spacing: 0) {
            Toggle("Wi-Fi", isOn: .constant(true))
                .toggleStyle(.imRow)
            IMDivider(inset: IMTheme.Input.inset)
            Toggle("Bluetooth", isOn: .constant(false))
                .toggleStyle(.imRow)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Aligned with list rows / Card
private struct CardRowDividers: View {
    var body: some View {
        VStack(spacing: 0) {
            Toggle("Wi-Fi", isOn: .constant(true))
                .toggleStyle(.imRow)
            IMDivider(inset: IMTheme.Input.inset)
            Toggle("Bluetooth", isOn: .constant(false))
                .toggleStyle(.imRow)
        }
        .imCard()
    }
}
// end example

/// The leading inset, live.
private struct DividerPlayground: View {
    @State private var inset = Inset.none

    var body: some View {
        Playground {
            VStack(spacing: 0) {
                Text("Inbox")
                    .imRowPadding()
                IMDivider(inset: inset.value)
                Text("Archive")
                    .imRowPadding()
            }
            .foregroundStyle(IMTheme.Text.primary)
            .imCard()
        } controls: {
            PlaygroundRow("Inset") {
                IMSegmentedControl(
                    selection: $inset,
                    options: Inset.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "IMDivider(\(inset.argument))"
        }
    }

    enum Inset: CaseIterable {
        case none, row, list, wide

        var title: String {
            switch self {
            case .none: "None"
            case .row: "Row"
            case .list: "List"
            case .wide: "Wide"
            }
        }

        var value: CGFloat {
            switch self {
            case .none: 0
            case .row: IMTheme.Spacing.lg
            case .list: IMTheme.Input.inset
            case .wide: 48
            }
        }

        var argument: String {
            switch self {
            case .none: ""
            case .row: "inset: IMTheme.Spacing.lg"
            case .list: "inset: IMTheme.Input.inset"
            case .wide: "inset: 48"
            }
        }
    }
}
