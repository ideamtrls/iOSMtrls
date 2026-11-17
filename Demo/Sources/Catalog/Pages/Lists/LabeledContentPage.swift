import SwiftUI
import iOSMtrls

struct LabeledContentPage: View {
    static let entry = ComponentEntry(
        id: "labeledContent",
        category: .lists,
        title: "Labeled Content",
        summary: "Full-width label and value row style",
        systemImage: "text.alignleft",
        keywords: ["imRow", "LabeledContent", "labeledContentStyle", "IMRowLabeledContentStyle", "label", "value", "key value", "frosted", "frost", "IMSurfaceFill"]
    ) { LabeledContentPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewRows()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedPlanDetails()

                VStack(spacing: 0) {
                    LabeledContent("Plan", value: "Pro")
                    IMDivider(inset: IMTheme.Spacing.lg)
                    LabeledContent("Status") {
                        IMTag("Active", tint: .success)
                    }
                    IMDivider(inset: IMTheme.Spacing.lg)
                    LabeledContent("Renews", value: "Jan 12, 2027")
                    IMDivider(inset: IMTheme.Spacing.lg)
                    LabeledContent("Seats", value: "12 of 25")
                    IMDivider(inset: IMTheme.Spacing.lg)
                    LabeledContent("Billing address", value: "214 Van Brunt St, Brooklyn, NY 11231")
                    IMDivider(inset: IMTheme.Spacing.lg)
                    LabeledContent("Charged automatically on the renewal date", value: "Visa ending 4242")
                }
                .labeledContentStyle(.imRow)
                .imCard()
            }
        }
    }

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

/// The plan's details over a photo: the rows in a frosted card.
private struct FrostedPlanDetails: View {
    var body: some View {
        FrostedOverArt {
            VStack(spacing: 0) {
                LabeledContent("Plan", value: "Pro")
                IMDivider(inset: IMTheme.Spacing.lg)
                LabeledContent("Status") {
                    IMTag("Active", tint: .success)
                }
                IMDivider(inset: IMTheme.Spacing.lg)
                LabeledContent("Renews", value: "Jan 12, 2027")
            }
            .labeledContentStyle(.imRow)
            .imCard()
        }
    }
}
