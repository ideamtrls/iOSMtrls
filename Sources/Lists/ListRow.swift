import SwiftUI

/// Gap between the title and subtitle lines — tighter than `spacing.xs` so
/// the pair reads as one text block, not two stacked rows. Used by
/// `IMListRowStringLabel`, and by the `.imRow` `LabeledContent` style for the
/// value it stacks under the label at accessibility text sizes.
let listRowTitleSubtitleSpacing: CGFloat = 2

/// Full-bleed row for vertical lists. Fills the available width with its own
/// surface, no rounded corners, no shadow, no edge — meant to sit flush
/// against neighboring rows or a container's surface. Horizontal
/// leading/title/trailing layout, padded with the row recipe
/// (`.imRowPadding()`: 16 sides, 22 above and below the content), so a
/// one-line row is shorter than a two-line row and both keep the same space
/// around their text.
///
/// The `title:`/`subtitle:` text wraps rather than truncating, so a long title
/// or a large text size makes the row taller. To keep each line to one, apply
/// `.lineLimit(1)` to the row (or to a whole list of rows) — the label honors
/// the environment's line limit, like any SwiftUI text.
///
/// The fill follows the `\.imSurfaceStyle` nesting contract: standing on its
/// own (`.elevated`) the row paints its own fill; inside a `.imCard()`
/// (`.flat`) it paints none, so `IMListRow(title: "Account").imCard()` keeps
/// the card's rounded corners. The whole row stays hit-testable either way.
/// The fill it paints follows the app's surface setting
/// (`IMTokens.surfaceFill`): the opaque `IMTheme.Surface.primary` in a solid
/// app; in a frosted app frosted on the page or over art, and the tint
/// (`IMTheme.Frosted.embeddedFill`) on frost, such as a sheet; solid under
/// Reduce Transparency. On frost or the tint its text takes the frosted
/// colors.
///
/// Pure visual: tap handling stays at the list level so callers can keep using
/// `List`'s `.swipeActions` / `.contextMenu` / `.onTapGesture` plumbing.
///
/// Pass `showsChevron: true` to render a trailing `chevron.right` glyph that
/// signals "tap to drill down" — the standard iOS navigation affordance.
/// Sits to the right of any caller-supplied trailing content, so a row can
/// pair a status tag (or value label) with the chevron.
///
/// At accessibility text sizes (`DynamicTypeSize.isAccessibilitySize`) the
/// trailing content moves under the text, aligned to the text's leading edge
/// (past the leading slot) and `spacing.sm` below it, leaving the text column
/// its full width. The chevron stays at the trailing edge and the leading
/// slot stays put. A row with no trailing content lays out the same at every
/// size.
///
/// The `content` slot replaces the default title/subtitle VStack — use the
/// `title:`/`subtitle:` convenience inits to get the standard text rendering
/// (an `IMListRowStringLabel`) without supplying a custom slot. On the string
/// path a single unlabeled trailing closure is the **trailing** accessory, as
/// with `LabeledContent` — `IMListRow(title: "Storage") { IMTag("82%") }` —
/// while `leading:` is always spelled out.
///
/// Every slot builder runs once in `init` and the row stores the built views,
/// so SwiftUI can compare rows and skip the ones that didn't change.
public struct IMListRow<Leading: View, Trailing: View, Content: View>: View {
    /// Draws the selection ring overlay when true — see the `overlay` note
    /// in `body` for why it's a `strokeBorder`.
    public let isSelected: Bool
    /// Renders the trailing `chevron.right` drill-down glyph — see the
    /// type-level note on where it sits relative to `trailing` content.
    public let showsChevron: Bool
    /// Slot ahead of the text block — avatar, icon, artwork. `EmptyView`
    /// when built with a convenience init that omits it.
    public let leading: Leading
    /// Slot after the text block — status tag, value label. Sits before the
    /// chevron when both are present, and under the text block at
    /// accessibility text sizes.
    public let trailing: Trailing
    /// Text-area content rendered where the title/subtitle VStack sits.
    public let content: Content

    @Environment(\.imTokens) private var tokens
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Designated init — supply a fully custom `content` slot in place of the
    /// default title/subtitle VStack. Each builder runs once, here.
    public init(
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder content: () -> Content
    ) {
        self.isSelected = isSelected
        self.showsChevron = showsChevron
        self.leading = leading()
        self.trailing = trailing()
        self.content = content()
    }

    public var body: some View {
        slots
            // The row recipe: 22 above and below the content, 16 at the sides.
            .imRowPadding()
            // Own fill on the page, none inside a card (see `imFlatRowSurface`).
            .imFlatRowSurface()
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

    /// Leading, text, trailing, and chevron side by side — or, at an
    /// accessibility text size, with the trailing content under the text, so
    /// a wide accessory (an `IMTag` never wraps) doesn't squeeze the text
    /// column. The leading slot and the chevron keep their places, centered
    /// on the text column; a row with no trailing content stays side by side.
    @ViewBuilder private var slots: some View {
        if dynamicTypeSize.isAccessibilitySize && Trailing.self != EmptyView.self {
            HStack(spacing: tokens.spacing.md) {
                leading
                VStack(alignment: .leading, spacing: tokens.spacing.sm) {
                    content
                    trailing
                }
                Spacer(minLength: tokens.spacing.sm)
                chevron
            }
        } else {
            HStack(spacing: tokens.spacing.md) {
                leading
                content
                Spacer(minLength: tokens.spacing.sm)
                trailing
                chevron
            }
        }
    }

    /// The trailing drill-down glyph, when `showsChevron` asks for it.
    @ViewBuilder private var chevron: some View {
        if showsChevron {
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(IMTheme.Icon.muted)
        }
    }
}

// MARK: - String label

/// Standard title + optional subtitle label for an `IMListRow`.
///
/// Title renders at `.headline` / `IMTheme.Text.primary`, the subtitle (when
/// non-empty) at `.caption` / `IMTheme.Text.secondary`, stacked with the row's
/// tight title/subtitle spacing. Both wrap onto as many lines as they need and
/// honor `.lineLimit(_:)` from the environment, so `IMListRow(…).lineLimit(1)`
/// truncates each to one line instead.
public struct IMListRowStringLabel: View {
    let title: String
    let subtitle: String?
    @Environment(\.imTokens) private var tokens

    /// Creates the standard title/subtitle label. Not for direct construction
    /// — reach for `IMListRow(title:subtitle:…)`, which builds it for you.
    init(title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: listRowTitleSubtitleSpacing) {
            Text(title)
                .font(tokens.typography.rowTitle)
                .foregroundStyle(IMTheme.Text.primary)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(tokens.typography.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
    }
}

// MARK: - String convenience inits

extension IMListRow where Content == IMListRowStringLabel {
    /// Fills the `content` slot with the standard `IMListRowStringLabel` —
    /// title in headline/primary, optional subtitle in caption/secondary, both
    /// wrapping unless a `.lineLimit(_:)` says otherwise. Use this when the
    /// row only needs text; supply a custom `content` slot for anything richer.
    public init(
        title: String,
        subtitle: String? = nil,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            isSelected: isSelected,
            showsChevron: showsChevron,
            leading: leading,
            trailing: trailing
        ) {
            IMListRowStringLabel(title: title, subtitle: subtitle)
        }
    }
}

extension IMListRow where Trailing == EmptyView {
    /// No trailing slot — title/subtitle string path. Spell out the `leading:`
    /// label: `IMListRow(title:) { … }` with an unlabeled trailing closure
    /// fills the *trailing* slot (the accessory, like `LabeledContent`), so
    /// this leading-only form is disfavored to keep that call unambiguous.
    @_disfavoredOverload
    public init(
        title: String,
        subtitle: String? = nil,
        isSelected: Bool = false,
        showsChevron: Bool = false,
        @ViewBuilder leading: () -> Leading
    ) where Content == IMListRowStringLabel {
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
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder content: () -> Content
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
        @ViewBuilder trailing: () -> Trailing
    ) where Content == IMListRowStringLabel {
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
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder content: () -> Content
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
    ) where Content == IMListRowStringLabel {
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
        @ViewBuilder content: () -> Content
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

struct ListRowPreviewContent: View {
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
