import SwiftUI

/// Full-bleed row for label/value pairs. Non-tappable cousin of `IMListRow` —
/// idiomatic because `LabeledContent` is the SwiftUI stock primitive for
/// label/value. Padded with the row recipe (`.imRowPadding()`: 16 sides,
/// 12 top/bottom, 64 minimum), so it lines up with every other row.
///
/// Like `IMListRow`, it paints its own `IMTheme.Surface.primary` fill only
/// when standing on the page (`\.imSurfaceStyle == .elevated`); inside a
/// `.imCard()` (`.flat`) it paints none, so the card's rounded corners show.
public struct IMRowLabeledContentStyle: LabeledContentStyle {
    @Environment(\.imTokens) private var tokens
    /// Creates the row style. Prefer the `.imRow` static accessor at call sites.
    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: tokens.spacing.md) {
            configuration.label
                .font(tokens.typography.rowTitle)
                .foregroundStyle(IMTheme.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)

            configuration.content
                .font(tokens.typography.body)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .imRowPadding()
        .imFlatRowSurface()
    }
}

extension LabeledContentStyle where Self == IMRowLabeledContentStyle {
    /// Full-bleed label/value row on `IMTheme.Surface.primary` — or on the
    /// enclosing card's surface when placed inside a `.imCard()`.
    public static var imRow: IMRowLabeledContentStyle { .init() }
}

// MARK: - Previews

struct LabeledContentPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                LabeledContent("Plan", value: "Pro")
                    .labeledContentStyle(.imRow)
                IMDivider(inset: IMTheme.Spacing.lg)
                LabeledContent("Renews", value: "Jan 12, 2027")
                    .labeledContentStyle(.imRow)
                IMDivider(inset: IMTheme.Spacing.lg)
                LabeledContent("Seats", value: "12 of 25")
                    .labeledContentStyle(.imRow)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMLabeledContent") {
    LabeledContentPreviewContent()
}

#Preview("IMLabeledContent · Dark") {
    LabeledContentPreviewContent()
        .preferredColorScheme(.dark)
}
