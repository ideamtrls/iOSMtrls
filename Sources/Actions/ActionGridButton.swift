import SwiftUI

// MARK: - Layout constants (shared between the generic body and the string label view)
//
// The tile height is the public `IMTheme.ActionGrid.tileHeight` (76 pt), so
// callers placing a view around a grid row read the real metric.

/// Tile glyph size — matches `IMIconButton`'s medium glyph so icons read
/// at one scale across grids and icon rows.
private let actionGridIconSize: CGFloat = 22

/// Height of the box the glyph centers in, so every caption in a row sits on
/// one line whichever symbol each tile shows. Symbols at the 22 pt glyph size
/// measure anywhere from `calendar`'s 24.3 pt to `doc.on.doc`'s 31.3 pt; the
/// box holds a full-height badged symbol (`calendar.badge.plus`,
/// `person.crop.circle.badge.plus`, 27.7–28 pt), and a taller one overhangs it
/// evenly into the icon-to-label gap. Fixed, like the glyph it holds: neither
/// scales with Dynamic Type.
private let actionGridGlyphBoxHeight: CGFloat = 28

/// Icon-to-label gap. Off-grid by design — `spacing.xs` (4) crowds the
/// caption, `sm` (8) breaks the tile's compact read.
private let actionGridIconLabelSpacing: CGFloat = 6

/// Breathing room so long labels don't touch the tile edges before
/// `lineLimit(1)` truncates them.
private let actionGridLabelInset: CGFloat = 6

// MARK: - IMActionGridButton

/// A single button in an action grid. Big tap target, surface-card background:
/// an `.imCard()`, so it follows the app's surface setting
/// (`IMTokens.surfaceFill`) as every card does — solid in a solid app, ringed
/// with the selection-ring hairline; in a frosted app frosted on the page or
/// over art, and tinted on frost, with only the frosted edge; solid and
/// ringed under Reduce Transparency. In the actions overlay it is always
/// solid and ringed, whatever the setting (`.imActionsOverlay`). Honors
/// `.disabled(_:)` like any
/// `Button`: a disabled environment greys the label to
/// `IMTheme.Icon.disabled` and ignores taps.
///
/// The generic `Label` slot lets callers supply a custom interior while
/// keeping every other visual treatment — tile height, icon sizing
/// constants, card chrome and its ring, disabled dim — applied in the generic
/// body. Use the convenience
/// `init(systemImage:title:role:active:elevation:accessibilityLabel:action:)`
/// for the standard icon-over-text layout. Pass `elevation: .none` for
/// shadowless grids where per-tile shadows would stack into visual noise.
///
/// **Active state** — defaults to `false`: the plain tile. Pass `active: true`
/// to draw an accent selection ring around the tile, tint the standard
/// label with `Color.accentColor`, and drop the tile's shadow so it sits
/// pressed into the grid, marking the chosen option in a filter grid (the
/// tile doubles as a toggle). (The `false` default *highlights when
/// true* — like `IMCardButton`, and the opposite of `IMIconButton`, whose
/// `active` defaults to `true` and *mutes when false*.)
public struct IMActionGridButton<Label: View>: View {
    public var role: ButtonRole?
    public var active: Bool
    public var elevation: IMElevation
    public let accessibilityLabel: String
    public let action: () -> Void
    public let label: Label

    @Environment(\.isEnabled) private var isEnabled
    /// Read as a held item's VoiceOver action (`.imHoldable(_:)`), not drawn.
    @Environment(\.imTilesAsActions) private var isAction

    /// Creates an action-grid tile with a custom label. The builder replaces
    /// the standard icon-over-title interior; tile chrome, active ring, and
    /// disabled treatment still apply. Pass `elevation: .none` for shadowless
    /// grids.
    public init(
        role: ButtonRole? = nil,
        active: Bool = false,
        elevation: IMElevation = .low,
        accessibilityLabel: String,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.role = role
        self.active = active
        self.elevation = elevation
        self.accessibilityLabel = accessibilityLabel
        self.action = action
        self.label = label()
    }

    public var body: some View {
        if isAction {
            // An action is named by its button's title.
            Button(accessibilityLabel, role: role, action: action)
        } else {
            tile
        }
    }

    private var tile: some View {
        Button(role: role, action: action) { label }
            .buttonStyle(IMActionGridTileStyle(active: active, elevation: elevation, foreground: labelForeground))
            .accessibilityLabel(accessibilityLabel)
    }

    /// Label tint precedence: an active (and enabled) tile takes the accent
    /// (`IMTheme.Frosted.tint` on frost: a frosted or tinted tile, or one
    /// flat on frost);
    /// everything else follows the shared control cascade — disabled greys to
    /// `Icon.disabled`, a `.destructive` role reddens, otherwise primary text.
    private var labelForeground: AnyShapeStyle {
        if active && isEnabled { return AnyShapeStyle(IMTextStyle.tint) }
        return IMTheme.controlForeground(enabled: isEnabled, role: role)
    }
}

// MARK: - Tile style

/// The tile's chrome and press feedback. The card never fades: a disabled
/// tile greys only its label (`labelForeground`), and a press dims the label
/// and fades the `IMTheme.press` wash in over the card's fill, as the filled
/// buttons do. So a solid tile is the opaque `Surface.primary` in every
/// state, and the remote's buttons never show the blurred screen through
/// them. (`.plain` would fade the whole tile, card included, while disabled
/// or pressed.)
private struct IMActionGridTileStyle: ButtonStyle {
    let active: Bool
    let elevation: IMElevation
    let foreground: AnyShapeStyle
    @Environment(\.imTokens) private var tokens

    func makeBody(configuration: Configuration) -> some View {
        // Radius from the ENVIRONMENT tokens (not the static), so the shape,
        // the wash and the rings track any `.imTokens` override.
        let shape = RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous)
        configuration.label
            .opacity(configuration.isPressed ? IMTheme.Press.surfaceOpacity : 1.0)
            .frame(maxWidth: .infinity)
            .frame(height: IMTheme.ActionGrid.tileHeight)
            .padding(.horizontal, actionGridLabelInset)
            // The press wash sits above the card's fill and stays in the
            // tree, fading by opacity, so a press never inserts a view.
            .background(shape.fill(IMTheme.press).opacity(configuration.isPressed ? 1 : 0))
            // An active tile casts no shadow, so it reads pressed.
            .imCard(elevation: active ? .none : elevation)
            // The selection-ring outline while solid; frost and the tint
            // have their own edge.
            .imSolidOutline(shape)
            .overlay {
                if active {
                    // Accent selection ring marks the chosen tile in a
                    // filter grid.
                    shape.strokeBorder(Color.accentColor, lineWidth: IMTheme.selectionRingWidth)
                }
            }
            // Whole-tile tap target, so the tile takes taps across its
            // whole shape even where no fill is drawn (flat surface style).
            .contentShape(shape)
            .foregroundStyle(foreground)
            // Fade the press, scoped to `isPressed` so nothing else animates.
            .animation(tokens.motion.pressFade, value: configuration.isPressed)
    }
}

// MARK: - String/systemImage convenience

/// Label view used by the string/systemImage convenience init; public only so
/// that init's constraint can name it.
/// Renders the fixed icon-above-title layout with the system's standard sizing.
public struct IMActionGridButtonStringLabel: View {
    let systemImage: String
    let title: String
    @Environment(\.imTokens) private var tokens

    public var body: some View {
        VStack(spacing: actionGridIconLabelSpacing) {
            Image(systemName: systemImage)
                .font(.system(size: actionGridIconSize, weight: .medium))
                .frame(height: actionGridGlyphBoxHeight)
            Text(title)
                .font(tokens.typography.caption)
                .lineLimit(1)
        }
    }
}

extension IMActionGridButton where Label == IMActionGridButtonStringLabel {
    /// Creates an action-grid button with an SF Symbol above a text title —
    /// the standard icon-over-text layout. The symbol centers in a fixed-height
    /// box, so the titles of tiles in one row line up whichever symbols they
    /// show. `accessibilityLabel` defaults to `title` (the visible text already
    /// reads well); pass an explicit one when the tile needs a richer spoken
    /// description. Pass `active: true` to mark a selected filter tile, or
    /// `elevation: .none` for shadowless grids where per-tile shadows would
    /// stack into visual noise.
    public init(
        systemImage: String,
        title: String,
        role: ButtonRole? = nil,
        active: Bool = false,
        elevation: IMElevation = .low,
        accessibilityLabel: String? = nil,
        action: @escaping () -> Void
    ) {
        self.init(
            role: role,
            active: active,
            elevation: elevation,
            accessibilityLabel: accessibilityLabel ?? title,
            action: action,
            label: { IMActionGridButtonStringLabel(systemImage: systemImage, title: title) }
        )
    }
}

// MARK: - Previews

struct ActionGridButtonPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share") {}
                IMActionGridButton(systemImage: "doc.on.doc", title: "Copy") {}
                IMActionGridButton(systemImage: "pin", title: "Pin") {}
            }
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {}
                IMActionGridButton(systemImage: "archivebox", title: "Archive") {}
                    .disabled(true)
            }
            // Active (selected) filter tiles — accent ring + accent label.
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "line.3.horizontal.decrease", title: "All", active: true) {}
                IMActionGridButton(systemImage: "star", title: "Starred") {}
            }
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("ActionGridButton") {
    ActionGridButtonPreviewContent()
}

#Preview("ActionGridButton · Dark") {
    ActionGridButtonPreviewContent()
        .preferredColorScheme(.dark)
}
