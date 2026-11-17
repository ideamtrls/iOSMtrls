import SwiftUI

/// Full-bleed row for label/value pairs. Non-tappable cousin of `IMListRow` —
/// idiomatic because `LabeledContent` is the SwiftUI stock primitive for
/// label/value. Padded with the row recipe (`.imRowPadding()`: 16 sides,
/// 22 top/bottom), so it lines up with every other row.
///
/// The value sits trailing; at accessibility text sizes
/// (`DynamicTypeSize.isAccessibilitySize`) it moves under the label, aligned
/// to its leading edge and as close as a list row's subtitle sits to its
/// title, in the same font and color.
///
/// Like `IMListRow`, it paints its own fill only when standing on its own
/// (`\.imSurfaceStyle == .elevated`); inside a `.imCard()` (`.flat`) it paints
/// none, so the card's rounded corners show. The fill follows the app's
/// surface setting (`IMTokens.surfaceFill`): `IMTheme.Surface.primary` in a
/// solid app; in a frosted app frosted on the page or over art, and the tint
/// on frost; solid under Reduce Transparency.
public struct IMRowLabeledContentStyle: LabeledContentStyle {
    @Environment(\.imTokens) private var tokens
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Creates the row style. Prefer the `.imRow` static accessor at call sites.
    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        labelAndValue(configuration)
            .imRowPadding()
            .imFlatRowSurface()
    }

    /// Label and value side by side — or, at an accessibility text size, the
    /// value under the label at the list row's title/subtitle spacing, so text
    /// sits under text the way a subtitle does.
    @ViewBuilder private func labelAndValue(_ configuration: Configuration) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: listRowTitleSubtitleSpacing) {
                label(configuration)
                value(configuration)
            }
        } else {
            HStack(spacing: tokens.spacing.md) {
                label(configuration)
                // A value that wraps keeps every line at the trailing edge.
                value(configuration)
                    .multilineTextAlignment(.trailing)
            }
        }
    }

    private func label(_ configuration: Configuration) -> some View {
        configuration.label
            .font(tokens.typography.rowTitle)
            .foregroundStyle(IMTheme.Text.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func value(_ configuration: Configuration) -> some View {
        configuration.content
            .font(tokens.typography.body)
            .foregroundStyle(IMTheme.Text.secondary)
    }
}

extension LabeledContentStyle where Self == IMRowLabeledContentStyle {
    /// Full-bleed label/value row on its own surface, in the look the app's
    /// surface setting gives it — or on the enclosing card's surface when
    /// placed inside a `.imCard()`. The value sits trailing, and under the
    /// label at accessibility text sizes.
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
