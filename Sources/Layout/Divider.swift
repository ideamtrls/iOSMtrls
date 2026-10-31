import SwiftUI

/// Hairline divider using `IMTheme.separator`. Optional leading `inset` lines
/// up with the rows it separates — pass `IMTheme.Spacing.lg`, the row
/// recipe's side inset (16), rather than hard-coding the value.
///
/// IM-prefixed divider primitive. Themed hairline matching the library's stroke treatment.
public struct IMDivider: View {
    /// Leading padding, in points. Pass `IMTheme.Spacing.lg` to line up with
    /// the text of every row (list rows, labeled content, inputs, pickers,
    /// and content padded with `.imRowPadding()`).
    public let inset: CGFloat

    /// Creates a hairline divider with an optional leading inset.
    nonisolated public init(inset: CGFloat = 0) {
        self.inset = inset
    }

    public var body: some View {
        Rectangle()
            .fill(IMTheme.separator)
            .frame(height: IMTheme.hairlineWidth)
            .padding(.leading, inset)
    }
}

// MARK: - Previews

struct DividerPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Full-width hairline.
            VStack(spacing: 0) {
                previewRow("Full width")
                IMDivider()
                previewRow("Below a full-width divider")
            }
            .background(IMTheme.Surface.primary)

            // Inset hairline — lines up with the rows' text (the row recipe's
            // side inset).
            VStack(spacing: 0) {
                previewRow("Inset 16")
                IMDivider(inset: IMTheme.Spacing.lg)
                previewRow("Below an inset divider")
            }
            .background(IMTheme.Surface.primary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }

    private func previewRow(_ title: String) -> some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(IMTheme.Text.secondary)
            .imRowPadding()
    }
}

#Preview("IMDivider") {
    DividerPreviewContent()
}

#Preview("IMDivider · Dark") {
    DividerPreviewContent()
        .preferredColorScheme(.dark)
}
