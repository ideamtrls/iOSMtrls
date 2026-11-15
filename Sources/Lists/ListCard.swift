import SwiftUI

/// Card-shaped row for use in vertical lists of cards. Sibling to `IMListRow`
/// (which is the flat row primitive). Wraps caller content in the standard
/// `.imCard()` chrome, padded with the row recipe (`.imRowPadding()`) and a
/// greedy width so each card spans its container's content area and its text
/// lines up with every other row. The card follows the app's surface setting
/// (`IMTokens.surfaceFill`), as every `.imCard()` does: solid in a solid app;
/// in a frosted app frosted on the page or over art, and tinted on frost;
/// solid under Reduce Transparency.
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
    @Environment(\.imShowsReorderGrip) private var showsReorderGrip

    /// `padding: nil` (the default) pads the content with the row recipe
    /// (`.imRowPadding()`: 16 sides, 22 top/bottom); pass insets
    /// to pad the card with `.imCard(padding:)` instead.
    public init(
        padding: EdgeInsets? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        let stack = VStack(alignment: .leading, spacing: tokens.spacing.sm) {
            content
        }
        // In a reorderable list, the list draws the grip at the card's
        // trailing edge; the content stops short of it.
        .padding(.trailing, showsReorderGrip ? IMReorderGrip.width + tokens.spacing.md : 0)
        if let padding {
            stack
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: padding)
        } else {
            // The row recipe — the card holds row-like content, so its text
            // sits at the same inset and height as every other row.
            stack
                .imRowPadding()
                .imCard()
        }
    }
}

// MARK: - Previews

struct ListCardPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            // A row's two lines: row title over caption, 2 pt apart.
            IMListCard {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Write the release notes")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Due Friday · Docs")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            IMListCard {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Review the design tokens")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Due Monday · Design")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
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
