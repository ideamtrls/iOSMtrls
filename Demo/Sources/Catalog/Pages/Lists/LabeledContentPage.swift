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
            VStack(spacing: 0) {
                LabeledContent("Plan", value: "Pro")
                IMDivider(inset: 14)
                LabeledContent("Renews", value: "Jan 12, 2027")
            }
            .labeledContentStyle(.imRow)
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
        } examples: {
            ExampleGroup("Variants") {
                Example("Single row") {
                    // example: Single row
                    LabeledContent("Plan", value: "Pro")
                        .labeledContentStyle(.imRow)
                    // end example
                }
                Example("Custom value view") {
                    // example: Custom value view
                    LabeledContent("Status") {
                        IMTag("Active", tint: .success)
                    }
                    .labeledContentStyle(.imRow)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Separated stack") {
                    // example: Separated stack
                    VStack(spacing: 0) {
                        LabeledContent("Plan", value: "Pro")
                        IMDivider(inset: 14)
                        LabeledContent("Renews", value: "Jan 12, 2027")
                        IMDivider(inset: 14)
                        LabeledContent("Seats", value: "12 of 25")
                    }
                    .labeledContentStyle(.imRow)
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(".labeledContentStyle(_:)", type: "some LabeledContentStyle", "Pass `.imRow` to render each `LabeledContent` below it as a full-width label and value row."),
        .init("label", type: "some View", "The `LabeledContent` label, shown leading in headline style and `IMTheme.Text.primary`. It takes the leftover width."),
        .init("content", type: "some View", "The value, shown trailing in body style and `IMTheme.Text.secondary`. A `value:` string or any view."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the row's insets (`listRowInsets`) and label/value spacing for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the label then the value, as SwiftUI's own `LabeledContent` does. The row isn't a button and adds no traits."),
        .dynamicType("Both texts scale with text size and wrap; the row grows taller to fit."),
        .reduceMotion("No motion."),
    ]
}
