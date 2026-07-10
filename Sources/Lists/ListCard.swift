import SwiftUI

/// Card-shaped row for use in vertical lists of cards. Sibling to `IMListRow`
/// (which is the flat row primitive). Wraps caller content in the standard
/// `.imCard()` chrome with block interior padding (the inherited token set's
/// `blockInsets`) and a greedy width so each card spans its container's
/// content area.
///
/// Pure visual: tap handling stays at the caller layer so the same card works
/// inside `IMReorderableCardList`, a SwiftUI `List`, or a plain `VStack`.
///
/// ```
/// IMListCard {
///     Text(task.title).font(.headline)
///     HStack {
///         IMCardButton(systemImage: "checkmark.circle") { … }
///         IMTag(task.due, tint: .info)
///         Spacer()
///         IMCardButton(systemImage: "ellipsis") { … }
///     }
/// }
/// ```
public struct IMListCard<Content: View>: View {
    private let padding: EdgeInsets?
    private let content: Content

    @Environment(\.imTokens) private var tokens

    /// `padding` defaults to the inherited token set's block insets when
    /// passed as `nil`.
    public init(
        padding: EdgeInsets? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: tokens.spacing.sm) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: padding ?? tokens.blockInsets)
    }
}

// MARK: - Previews

private struct ListCardPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMListCard {
                Text("Write the release notes")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text("Due Friday · Docs")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            IMListCard {
                Text("Review the design tokens")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text("Due Monday · Design")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMListCard") {
    ListCardPreviewContent()
}

#Preview("IMListCard · Dark") {
    ListCardPreviewContent()
        .preferredColorScheme(.dark)
}
