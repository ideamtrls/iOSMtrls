import SwiftUI

// MARK: - Filled surface body (shared by Primary + Secondary)

/// Shared body for the filled surface-card button styles. Same layout and
/// surface treatment for primary and secondary; only the label weight differs.
/// A solid surface adds a `selectionRing` hairline in dark mode so it reads
/// against the near-black page; a frosted one draws its light edge in both
/// modes.
private struct IMFilledButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let weight: Font.Weight
    let elevation: IMElevation
    let fill: IMSurfaceFill
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.imTokens) private var tokens

    var body: some View {
        configuration.label
            .font(tokens.typography.body.weight(weight))
            .foregroundStyle(IMTheme.controlForeground(
                enabled: isEnabled,
                role: configuration.role,
                semantic: tokens.semantic
            ))
            .opacity(configuration.isPressed ? IMTheme.Press.surfaceOpacity : 1.0)
            .frame(maxWidth: .infinity)
            // The library row rhythm, so a filled button stands as tall as the
            // rows beside it (the centered label already spans the width).
            .imRowPadding()
            // The press wash sits above the surface fill — solid or frosted —
            // and stays in the tree, fading by opacity, so a press never
            // inserts or removes a view.
            .background(
                RoundedRectangle(cornerRadius: tokens.radius.md, style: .continuous)
                    .fill(IMTheme.press)
                    .opacity(configuration.isPressed ? 1 : 0)
            )
            .imElevatedSurface(
                RoundedRectangle(cornerRadius: tokens.radius.md, style: .continuous),
                elevation: elevation,
                fill: fill
            )
            // A control's stronger dark-mode outline inside a black card or
            // sheet, so the button reads there; on the page it keeps the
            // card's ring.
            .environment(\.imControlSurface, true)
            .contentShape(RoundedRectangle(cornerRadius: tokens.radius.md, style: .continuous))
            // Fade the press visuals (label dim + press overlay) instead of
            // snapping, so the filled family matches the icon/card buttons'
            // `pressFade` feel. Scoped to `isPressed` so nothing else animates.
            .animation(tokens.motion.pressFade, value: configuration.isPressed)
    }
}

// MARK: - Primary

/// Surface-card button: filled `IMTheme.Surface.primary`, `.low` elevation, bold label.
/// Honors `role:` (foreground switches to the overridable `semantic.destructive`
/// token when `role == .destructive`) and `.disabled()` (drops to `IMTheme.Icon.disabled`).
/// Pass `fill: .frosted` for a glass surface over artwork or photos
/// (`IMSurfaceFill`).
public struct IMPrimaryButtonStyle: ButtonStyle {
    private let elevation: IMElevation
    private let fill: IMSurfaceFill

    /// Creates the primary button style. `elevation` sets the surface card's
    /// shadow (`.none` draws a flat card). `fill` picks the surface: `.solid`
    /// (the opaque `Surface.primary` card) or `.frosted` (backdrop blur under
    /// a translucent fill, with a light edge).
    nonisolated public init(elevation: IMElevation = .low, fill: IMSurfaceFill = .solid) {
        self.elevation = elevation
        self.fill = fill
    }

    public func makeBody(configuration: Configuration) -> some View {
        IMFilledButtonBody(configuration: configuration, weight: .semibold, elevation: elevation, fill: fill)
    }
}

// MARK: - Secondary

/// Same surface treatment as primary, regular-weight label. Use when the action
/// is non-critical but you still want the card affordance. Takes the same
/// `fill: .frosted` glass surface as primary.
public struct IMSecondaryButtonStyle: ButtonStyle {
    private let elevation: IMElevation
    private let fill: IMSurfaceFill

    /// Creates the secondary button style. `elevation` sets the surface
    /// card's shadow (`.none` draws a flat card). `fill` picks the surface:
    /// `.solid` (the opaque `Surface.primary` card) or `.frosted` (backdrop
    /// blur under a translucent fill, with a light edge).
    nonisolated public init(elevation: IMElevation = .low, fill: IMSurfaceFill = .solid) {
        self.elevation = elevation
        self.fill = fill
    }

    public func makeBody(configuration: Configuration) -> some View {
        IMFilledButtonBody(configuration: configuration, weight: .regular, elevation: elevation, fill: fill)
    }
}

// MARK: - Ghost

/// Label-only button — no fill, no elevation. Use inside dialogs, panels, or
/// alongside another button when the secondary action should recede.
public struct IMGhostButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.imTokens) private var tokens

    /// Creates the ghost button style.
    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(tokens.typography.body.weight(.medium))
            .foregroundStyle(IMTheme.controlForeground(
                enabled: isEnabled,
                role: configuration.role,
                semantic: tokens.semantic
            ))
            .opacity(configuration.isPressed ? IMTheme.Press.ghostOpacity : 1.0)
            .padding(.vertical, tokens.spacing.sm)
            .padding(.horizontal, tokens.spacing.md)
            // About 38 pt tall as drawn; takes taps across at least 44 pt.
            .imMinimumHitArea()
    }
}

// MARK: - Static accessors (idiomatic SwiftUI sugar)

extension ButtonStyle where Self == IMPrimaryButtonStyle {
    /// The default iOSMtrls button: filled surface card with a bold label.
    public static var imPrimary: IMPrimaryButtonStyle { .init() }

    /// The primary button with the surface card's shadow set to `elevation`
    /// (`.none` for a flat card) and its surface set to `fill` (`.frosted`
    /// for glass over artwork or photos).
    public static func imPrimary(
        elevation: IMElevation = .low,
        fill: IMSurfaceFill = .solid
    ) -> IMPrimaryButtonStyle {
        .init(elevation: elevation, fill: fill)
    }
}

extension ButtonStyle where Self == IMSecondaryButtonStyle {
    /// Same surface card, regular-weight label. Secondary actions next to a primary.
    public static var imSecondary: IMSecondaryButtonStyle { .init() }

    /// The secondary button with the surface card's shadow set to `elevation`
    /// (`.none` for a flat card) and its surface set to `fill` (`.frosted`
    /// for glass over artwork or photos).
    public static func imSecondary(
        elevation: IMElevation = .low,
        fill: IMSurfaceFill = .solid
    ) -> IMSecondaryButtonStyle {
        .init(elevation: elevation, fill: fill)
    }
}

extension ButtonStyle where Self == IMGhostButtonStyle {
    /// Label-only button — no fill, no elevation. Recedes against other buttons.
    public static var imGhost: IMGhostButtonStyle { .init() }
}

// MARK: - Shared glyph press style

/// Press-feedback `ButtonStyle` for the bare-glyph button primitives —
/// `IMIconButton` and `IMCardButton`. Dims the label to
/// `IMTheme.Press.glyphOpacity` and fades with `tokens.motion.pressFade`, so
/// icon-only affordances share one press feel. Internal (never `public`) so
/// callers reach for the concrete primitive rather than applying a loose
/// style; shared here in the button-style family file rather than duplicated
/// per primitive.
struct IMGlyphPressStyle: ButtonStyle {
    @Environment(\.imTokens) private var tokens

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? IMTheme.Press.glyphOpacity : 1.0)
            .animation(tokens.motion.pressFade, value: configuration.isPressed)
    }
}

// MARK: - Previews

struct ButtonsPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Button("Primary") {}
                .buttonStyle(.imPrimary)
            Button("Secondary") {}
                .buttonStyle(.imSecondary)
            Button("Ghost") {}
                .buttonStyle(.imGhost)
            Button("Delete", role: .destructive) {}
                .buttonStyle(.imPrimary)
            Button("Remove", role: .destructive) {}
                .buttonStyle(.imGhost)
            Button("Disabled") {}
                .buttonStyle(.imPrimary)
                .disabled(true)
            Button("Disabled Ghost") {}
                .buttonStyle(.imGhost)
                .disabled(true)
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("Buttons") {
    ButtonsPreviewContent()
}

#Preview("Buttons · Dark") {
    ButtonsPreviewContent()
        .preferredColorScheme(.dark)
}

/// Frosted primary and secondary buttons side by side over a colorful
/// substrate, the way they sit over artwork.
struct FrostedButtonsPreviewContent: View {
    private var substrate: some View {
        LinearGradient(
            stops: [
                .init(color: .indigo, location: 0.0),
                .init(color: .purple, location: 0.35),
                .init(color: .pink,   location: 0.7),
                .init(color: .orange, location: 1.0),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            substrate.ignoresSafeArea()

            HStack(spacing: IMTheme.Spacing.md) {
                Button("Play") {}
                    .buttonStyle(.imPrimary(fill: .frosted))
                Button("Shuffle") {}
                    .buttonStyle(.imSecondary(fill: .frosted))
            }
            .padding(IMTheme.Spacing.lg)
        }
    }
}

#Preview("Frosted Buttons") {
    FrostedButtonsPreviewContent()
}

#Preview("Frosted Buttons · Dark") {
    FrostedButtonsPreviewContent()
        .preferredColorScheme(.dark)
}
