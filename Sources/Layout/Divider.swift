import SwiftUI

/// Hairline divider using `IMTheme.separator`. Optional leading `inset` lines
/// up with `IMListRow`'s leading padding — pass `IMTheme.Input.inset` to track
/// the token (14 by default) rather than hard-coding the value.
///
/// IM-prefixed divider primitive. Themed hairline matching the library's stroke treatment.
public struct IMDivider: View {
    /// Leading padding, in points. Pass `IMTheme.Input.inset` to line up with
    /// `IMListRow`'s leading edge (14 by default; tracks token overrides).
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

            // Inset hairline — lines up with IMListRow's leading padding.
            VStack(spacing: 0) {
                previewRow("Inset 14")
                IMDivider(inset: 14)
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
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(IMTheme.Spacing.md)
    }
}

#Preview("IMDivider") {
    DividerPreviewContent()
}

#Preview("IMDivider · Dark") {
    DividerPreviewContent()
        .preferredColorScheme(.dark)
}
