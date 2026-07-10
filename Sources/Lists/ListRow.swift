import SwiftUI

/// Full-bleed row for vertical lists. Fills the available width with
/// `IMTheme.Surface.primary`, no rounded corners, no shadow — meant to sit
/// flush against neighboring rows or a container's surface. Horizontal
/// leading/title/trailing layout, with internal padding for breathing room.
///
/// Pure visual: tap handling stays at the list level so callers can keep using
/// `List`'s `.swipeActions` / `.contextMenu` / `.onTapGesture` plumbing.
///
/// Pass `showsChevron: true` to render a trailing `chevron.right` glyph that
/// signals "tap to drill down" — the standard iOS navigation affordance.
/// Sits to the right of any caller-supplied trailing content, so a row can
/// pair a status tag (or value label) with the chevron.
///
/// The `content` slot replaces the default title/subtitle VStack — use the
/// `title:`/`subtitle:` convenience inits to get the standard text rendering
/// without supplying a custom slot.
public struct IMListRow<Leading: View, Trailing: View, Content: View>: View {
    /// Gap between the title and subtitle lines — tighter than `spacing.xs`
    /// so the pair reads as one text block, not two stacked rows.
    private static var titleSubtitleSpacing: CGFloat { 2 }

    /// Draws the selection ring overlay when true — see the `overlay` note
    /// in `body` for why it's a `strokeBorder`.
    public var isSelected: Bool
    /// Renders the trailing `chevron.right` drill-down glyph — see the
    /// type-level note on where it sits relative to `trailing` content.
    public var showsChevron: Bool
    /// Slot ahead of the text block — avatar, icon, artwork. Pass
    /// `EmptyView` (or use a convenience init) to omit.
    @ViewBuilder public var leading: () -> Leading
    /// Slot after the text block — status tag, value label. Sits before the
    /// chevron when both are present.
    @ViewBuilder public var trailing: () -> Trailing
    /// Custom text-area content rendered where the title/subtitle VStack sits.
    /// The surrounding ZStack still pins the row to a two-line height via its
    /// hidden placeholder, so single-line content rows stay the same height as
    /// two-line rows.
    @ViewBuilder public var content: () -> Content

    @Environment(\.imTokens) private var tokens

    /// Designated init — supply a fully custom `content` slot in place of the
    /// default title/subtitle VStack.
    public init(
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder trailing: @escaping () -> Trailing,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.isSelected = isSelected
        self.showsChevron = showsChevron
        self.leading = leading
        self.trailing = trailing
        self.content = content
    }

    public var body: some View {
        HStack(spacing: tokens.spacing.md) {
            leading()
            // ZStack anchors the column to a two-line height (via the hidden
            // placeholder), so subtitle-less rows don't shrink. Visible content
            // centers vertically when shorter, matching the no-subtitle spec.
            ZStack(alignment: .leading) {
                VStack(alignment: .leading, spacing: Self.titleSubtitleSpacing) {
                    Text(" ").font(.headline)
                    Text(" ").font(.caption)
                }
                .hidden()
                content()
            }
            Spacer(minLength: tokens.spacing.sm)
            trailing()
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(IMTheme.Icon.muted)
            }
        }
        .padding(tokens.listRowInsets)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
        // Selection ring is slightly thicker than the system hairline so
        // selected rows stand out against neighbors. `strokeBorder` keeps
        // the entire stroke inside the row bounds — a plain `.stroke` would
        // center on the path, putting half the line outside the row, which
        // visually thins whichever edge is clipped by an adjacent row.
        .overlay {
            if isSelected {
                Rectangle()
                    .strokeBorder(IMTheme.selectionRing, lineWidth: IMTheme.selectionRingWidth)
            }
        }
    }
}

// MARK: - String convenience inits

extension IMListRow {
    /// Renders the standard headline/caption VStack into the `content` slot —
    /// title in headline/primary, optional subtitle in caption/secondary, each
    /// limited to one line. Use this when the row only needs text; supply a
    /// custom `content` slot for anything richer.
    public init(
        title: String,
        subtitle: String? = nil,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) where Content == AnyView {
        let spacing = Self.titleSubtitleSpacing
        self.init(
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: leading,
            trailing: trailing
        ) {
            AnyView(
                VStack(alignment: .leading, spacing: spacing) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                        .lineLimit(1)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                            .lineLimit(1)
                    }
                }
            )
        }
    }
}

extension IMListRow where Trailing == EmptyView {
    /// No trailing slot — title/subtitle string path.
    public init(
        title: String,
        subtitle: String? = nil,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder leading: @escaping () -> Leading
    ) where Content == AnyView {
        self.init(
            title: title,
            subtitle: subtitle,
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: leading,
            trailing: { EmptyView() }
        )
    }

    /// No trailing slot — custom `content` slot.
    public init(
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.init(
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: leading,
            trailing: { EmptyView() },
            content: content
        )
    }
}

extension IMListRow where Leading == EmptyView {
    /// No leading slot — title/subtitle string path.
    public init(
        title: String,
        subtitle: String? = nil,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) where Content == AnyView {
        self.init(
            title: title,
            subtitle: subtitle,
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: { EmptyView() },
            trailing: trailing
        )
    }

    /// No leading slot — custom `content` slot.
    public init(
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder trailing: @escaping () -> Trailing,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.init(
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: { EmptyView() },
            trailing: trailing,
            content: content
        )
    }
}

extension IMListRow where Leading == EmptyView, Trailing == EmptyView {
    /// No leading or trailing slots — title/subtitle string path.
    public init(
        title: String,
        subtitle: String? = nil,
        isSelected: Bool = false,
        showsChevron: Bool = false
    ) where Content == AnyView {
        self.init(
            title: title,
            subtitle: subtitle,
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: { EmptyView() },
            trailing: { EmptyView() }
        )
    }

    /// No leading or trailing slots — custom `content` slot.
    public init(
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.init(
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: { EmptyView() },
            trailing: { EmptyView() },
            content: content
        )
    }
}

// MARK: - Previews

private struct ListRowPreviewContent: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Title only")
            IMDivider()
            IMListRow(title: "Title and subtitle", subtitle: "Supporting detail")
            IMDivider()
            IMListRow(title: "Drill-down row", subtitle: "Navigates on tap", showsChevron: true)
            IMDivider()
            IMListRow(title: "Selected row", subtitle: "Carries the ring", isSelected: true)
        }
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMListRow") {
    ListRowPreviewContent()
}

#Preview("IMListRow · Dark") {
    ListRowPreviewContent()
        .preferredColorScheme(.dark)
}
