import SwiftUI

/// Gap between the title and subtitle lines — tighter than `spacing.xs` so
/// the pair reads as one text block, not two stacked rows. Shared by the
/// row's two-line height placeholder and `IMListRowStringLabel`.
private let listRowTitleSubtitleSpacing: CGFloat = 2

/// Full-bleed row for vertical lists. Fills the available width with
/// `IMTheme.Surface.primary`, no rounded corners, no shadow — meant to sit
/// flush against neighboring rows or a container's surface. Horizontal
/// leading/title/trailing layout, padded with the row recipe
/// (`.imRowPadding()`: 16 sides, 12 top/bottom, 64 minimum). The text column
/// is pinned to a two-line height, so a one-line row matches a two-line row
/// at every Dynamic Type size — 64 pt at the default size.
///
/// The fill follows the `\.imSurfaceStyle` nesting contract: standing on the
/// page (`.elevated`) the row paints its own fill; inside a `.imCard()`
/// (`.flat`) it paints none, so `IMListRow(title: "Account").imCard()` keeps
/// the card's rounded corners. The whole row stays hit-testable either way.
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
    /// chevron when both are present.
    public let trailing: Trailing
    /// Text-area content rendered where the title/subtitle VStack sits.
    /// The surrounding ZStack still pins the row to a two-line height via its
    /// hidden placeholder, so single-line content rows stay the same height as
    /// two-line rows.
    public let content: Content

    @Environment(\.imTokens) private var tokens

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
        HStack(spacing: tokens.spacing.md) {
            leading
            // ZStack anchors the column to a two-line height (via the hidden
            // placeholder), so subtitle-less rows don't shrink. Visible content
            // centers vertically when shorter, matching the no-subtitle spec.
            ZStack(alignment: .leading) {
                VStack(alignment: .leading, spacing: listRowTitleSubtitleSpacing) {
                    Text(" ").font(tokens.typography.rowTitle)
                    Text(" ").font(tokens.typography.caption)
                }
                .hidden()
                content
            }
            Spacer(minLength: tokens.spacing.sm)
            trailing
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(IMTheme.Icon.muted)
            }
        }
        // The row recipe: 16 sides, 12 top/bottom, 64 min — with the two-line
        // placeholder above, one- and two-line rows both land on 64 at the
        // default text size and stay matched at every Dynamic Type size.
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
}

// MARK: - String label

/// Standard title + optional subtitle label for an `IMListRow`.
///
/// Title renders at `.headline` / `IMTheme.Text.primary`, the subtitle (when
/// non-empty) at `.caption` / `IMTheme.Text.secondary`, each limited to one
/// line and stacked with the row's tight title/subtitle spacing.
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
                .lineLimit(1)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(tokens.typography.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - String convenience inits

extension IMListRow where Content == IMListRowStringLabel {
    /// Fills the `content` slot with the standard `IMListRowStringLabel` —
    /// title in headline/primary, optional subtitle in caption/secondary, each
    /// limited to one line. Use this when the row only needs text; supply a
    /// custom `content` slot for anything richer.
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
