import SwiftUI

// MARK: - Layout constants (shared between the generic body and the string label view)

/// Fixed tile height so grid rows stay even regardless of label length.
private let actionGridTileHeight: CGFloat = 76

/// Tile glyph size — matches `IMIconButton`'s medium glyph so icons read
/// at one scale across grids and icon rows.
private let actionGridIconSize: CGFloat = 22

/// Icon-to-label gap. Off-grid by design — `spacing.xs` (4) crowds the
/// caption, `sm` (8) breaks the tile's compact read.
private let actionGridIconLabelSpacing: CGFloat = 6

/// Breathing room so long labels don't touch the tile edges before
/// `lineLimit(1)` truncates them.
private let actionGridLabelInset: CGFloat = 6

// MARK: - IMActionGridButton

/// A single button in an action grid. Big tap target, surface-card background,
/// `disabled` greys it out and ignores taps.
///
/// The generic `Label` slot lets callers supply a custom interior while
/// keeping every other visual treatment — tile height, icon sizing
/// constants, card + hairline chrome, disabled dim — applied in the generic
/// body. Use the convenience
/// `init(systemImage:title:role:active:disabled:elevation:accessibilityLabel:action:)`
/// for the standard icon-over-text layout. Pass `elevation: .none` for
/// shadowless grids where per-tile shadows would stack into visual noise.
///
/// **Active state** — defaults to `false`: the plain tile. Pass `active: true`
/// to draw an accent selection ring around the tile and tint the standard
/// label with `Color.accentColor`, marking the chosen option in a filter grid
/// (the tile doubles as a toggle). (The `false` default *highlights when
/// true* — like `IMCardButton`, and the opposite of `IMIconButton`, whose
/// `active` defaults to `true` and *mutes when false*.)
public struct IMActionGridButton<Label: View>: View {
    public var role: ButtonRole?
    public var active: Bool
    public var disabled: Bool
    public var elevation: IMElevation
    public let accessibilityLabel: String
    public let action: () -> Void
    @ViewBuilder public var label: () -> Label

    @Environment(\.imTokens) private var tokens

    /// Creates an action-grid tile with a custom label. The builder replaces
    /// the standard icon-over-title interior; tile chrome, active ring, and
    /// disabled treatment still apply. Pass `elevation: .none` for shadowless
    /// grids.
    public init(
        role: ButtonRole? = nil,
        active: Bool = false,
        disabled: Bool = false,
        elevation: IMElevation = .low,
        accessibilityLabel: String,
        action: @escaping () -> Void,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.role = role
        self.active = active
        self.disabled = disabled
        self.elevation = elevation
        self.accessibilityLabel = accessibilityLabel
        self.action = action
        self.label = label
    }

    public var body: some View {
        Button(role: role, action: action) {
            label()
                .frame(maxWidth: .infinity)
                .frame(height: actionGridTileHeight)
                .padding(.horizontal, actionGridLabelInset)
                .imCard(elevation: elevation)
                .imHairline(RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous))
                .overlay {
                    if active {
                        // Accent selection ring marks the chosen tile in a
                        // filter grid. Radius comes from the ENVIRONMENT tokens
                        // (not the static) so it tracks any `.imTokens` override.
                        RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous)
                            .strokeBorder(Color.accentColor, lineWidth: IMTheme.selectionRingWidth)
                    }
                }
                // Whole-tile tap target. `.plain` hit-tests drawn pixels, so
                // without this the tile is only tappable on the glyph/text
                // whenever the surface fill isn't drawn (flat surface style).
                .contentShape(RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous))
                .foregroundStyle(labelForeground)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .accessibilityLabel(accessibilityLabel)
    }

    /// Label tint precedence: an active (and enabled) tile takes the accent;
    /// everything else follows the shared control cascade — disabled greys to
    /// `Icon.disabled`, a `.destructive` role reddens, otherwise primary text.
    private var labelForeground: Color {
        if active && !disabled { return Color.accentColor }
        return IMTheme.controlForeground(enabled: !disabled, role: role, semantic: tokens.semantic)
    }
}

// MARK: - String/systemImage convenience

/// Internal label view used by the string/systemImage convenience init.
/// Renders the fixed icon-above-title layout with the system's standard sizing.
public struct IMActionGridButtonStringLabel: View {
    let systemImage: String
    let title: String

    public var body: some View {
        VStack(spacing: actionGridIconLabelSpacing) {
            Image(systemName: systemImage)
                .font(.system(size: actionGridIconSize, weight: .medium))
            Text(title)
                .font(.caption)
                .lineLimit(1)
        }
    }
}

extension IMActionGridButton where Label == IMActionGridButtonStringLabel {
    /// Creates an action-grid button with an SF Symbol above a text title —
    /// the standard icon-over-text layout. `accessibilityLabel` defaults to
    /// `title` (the visible text already reads well); pass an explicit one when
    /// the tile needs a richer spoken description. Pass `active: true` to mark a
    /// selected filter tile, or `elevation: .none` for shadowless grids where
    /// per-tile shadows would stack into visual noise.
    public init(
        systemImage: String,
        title: String,
        role: ButtonRole? = nil,
        active: Bool = false,
        disabled: Bool = false,
        elevation: IMElevation = .low,
        accessibilityLabel: String? = nil,
        action: @escaping () -> Void
    ) {
        self.init(
            role: role,
            active: active,
            disabled: disabled,
            elevation: elevation,
            accessibilityLabel: accessibilityLabel ?? title,
            action: action,
            label: { IMActionGridButtonStringLabel(systemImage: systemImage, title: title) }
        )
    }
}

// MARK: - Previews

private struct ActionGridButtonPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share") {}
                IMActionGridButton(systemImage: "doc.on.doc", title: "Copy") {}
                IMActionGridButton(systemImage: "pin", title: "Pin") {}
            }
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {}
                IMActionGridButton(systemImage: "archivebox", title: "Archive", disabled: true) {}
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
