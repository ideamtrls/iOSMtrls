import SwiftUI
import iOSMtrls

struct LabeledContentPage: View {
    static let entry = ComponentEntry(
        id: "labeledContent",
        category: .lists,
        title: "Labeled Content",
        summary: "Full-width label and value row style",
        systemImage: "text.alignleft",
        keywords: ["imRow", "LabeledContent", "labeledContentStyle", "IMRowLabeledContentStyle", "label", "value", "key value"],
        related: ["listRow", "divider", "toggle"]
    ) { LabeledContentPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewRows()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewRows()
                .imCard()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Single row") {
                    FlatSingleRow()
                } card: {
                    CardSingleRow()
                }
                ExamplePair("Custom value view") {
                    FlatCustomValue()
                } card: {
                    CardCustomValue()
                }
                ExamplePair("Separated stack") {
                    FlatStack()
                } card: {
                    CardStack()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(".labeledContentStyle(_:)", type: "some LabeledContentStyle", "Pass `.imRow` to render each `LabeledContent` below it as a full-width label and value row."),
        .init("label", type: "some View", "The `LabeledContent` label, shown leading in headline style and `IMTheme.Text.primary`. It takes the leftover width."),
        .init("content", type: "some View", "The value, shown trailing in body style and `IMTheme.Text.secondary`. A `value:` string or any view."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the row recipe's side spacing (`spacing.lg`) and the label/value spacing for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the label then the value, as SwiftUI's own `LabeledContent` does. The row isn't a button and adds no traits."),
        .dynamicType("Both texts scale with text size and wrap. At accessibility sizes the value moves under the label, as close as a subtitle sits to its title. The row keeps 22 pt above and below its text, like every other row, and grows taller to fit."),
        .reduceMotion("No motion."),
    ]
}

private struct PreviewRows: View {
    var body: some View {
        VStack(spacing: 0) {
            LabeledContent("Plan", value: "Pro")
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Renews", value: "Jan 12, 2027")
        }
        .labeledContentStyle(.imRow)
    }
}

// example: Single row / Flat
private struct FlatSingleRow: View {
    var body: some View {
        LabeledContent("Plan", value: "Pro")
            .labeledContentStyle(.imRow)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Single row / Card
private struct CardSingleRow: View {
    var body: some View {
        LabeledContent("Plan", value: "Pro")
            .labeledContentStyle(.imRow)
            .imCard()
    }
}
// end example

// example: Custom value view / Flat
private struct FlatCustomValue: View {
    var body: some View {
        LabeledContent("Status") {
            IMTag("Active", tint: .success)
        }
        .labeledContentStyle(.imRow)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Custom value view / Card
private struct CardCustomValue: View {
    var body: some View {
        LabeledContent("Status") {
            IMTag("Active", tint: .success)
        }
        .labeledContentStyle(.imRow)
        .imCard()
    }
}
// end example

// example: Separated stack / Flat
private struct FlatStack: View {
    var body: some View {
        VStack(spacing: 0) {
            LabeledContent("Plan", value: "Pro")
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Renews", value: "Jan 12, 2027")
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Seats", value: "12 of 25")
        }
        .labeledContentStyle(.imRow)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Separated stack / Card
private struct CardStack: View {
    var body: some View {
        VStack(spacing: 0) {
            LabeledContent("Plan", value: "Pro")
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Renews", value: "Jan 12, 2027")
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Seats", value: "12 of 25")
        }
        .labeledContentStyle(.imRow)
        .imCard()
    }
}
// end example
