import SwiftUI
import iOSMtrls

struct DividerPage: View {
    static let entry = ComponentEntry(
        id: "divider",
        category: .layout,
        title: "Divider",
        summary: "Themed hairline with an optional leading inset",
        systemImage: "minus",
        keywords: ["IMDivider", "separator", "hairline", "inset", "rule"]
    ) { DividerPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewDividers()
                .background(IMTheme.Surface.primary)
        } loaded: {
            OrderTotal()
        }
    }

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

private struct OrderTotal: View {
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Order total")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text("2 items · ships Friday")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .imRowPadding()
            IMDivider()
            LabeledContent("Subtotal", value: "$44.00")
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Shipping", value: "$4.00")
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent("Total", value: "$48.00")
        }
        .labeledContentStyle(.imRow)
        .imCard()
    }
}
