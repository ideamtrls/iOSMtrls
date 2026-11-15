import SwiftUI

// MARK: - Filled surface body (shared by Primary + Secondary)

/// Shared body for the filled surface-card button styles. Same layout and
/// surface treatment for primary and secondary; only the label weight differs.
/// The surface follows the app's surface setting (`imElevatedSurface`): a
/// solid one adds a `selectionRing` hairline in dark mode so it reads against
/// the near-black page; a frosted or tinted one draws its light edge in both
/// modes.
private struct IMFilledButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let weight: Font.Weight
    let elevation: IMElevation
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.imTokens) private var tokens

    var body: some View {
        configuration.label
            .font(tokens.typography.body.weight(weight))
            .foregroundStyle(IMTheme.controlForeground(enabled: isEnabled, role: configuration.role))
            .opacity(configuration.isPressed ? IMTheme.Press.surfaceOpacity : 1.0)
            .frame(maxWidth: .infinity)
            // The library row rhythm, so a filled button stands as tall as the
            // rows beside it (the centered label already spans the width).
            .imRowPadding()
            // The press wash sits above the surface fill — solid, frosted or
            // tinted — and stays in the tree, fading by opacity, so a press
            // never inserts or removes a view.
            .background(
                RoundedRectangle(cornerRadius: tokens.radius.md, style: .continuous)
                    .fill(IMTheme.press)
                    .opacity(configuration.isPressed ? 1 : 0)
            )
            .imElevatedSurface(
                RoundedRectangle(cornerRadius: tokens.radius.md, style: .continuous),
                elevation: elevation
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

/// Surface-card button: a filled surface card, `.low` elevation, bold label.
/// Honors `role:` (foreground switches to the overridable `semantic.destructive`
/// token when `role == .destructive`, with the reds that hold on frost and on
/// art) and `.disabled()` (drops to `IMTheme.Icon.disabled`).
/// The surface follows the app's surface setting (`IMTokens.surfaceFill`), as
/// a card does: the opaque `IMTheme.Surface.primary` card in a solid app; in
/// a frosted app frosted on the page or over art, and tinted on frost; solid
/// under Reduce Transparency.
public struct IMPrimaryButtonStyle: ButtonStyle {
    private let elevation: IMElevation

    /// Creates the primary button style. `elevation` sets the surface card's
    /// shadow (`.none` draws a flat card).
    nonisolated public init(elevation: IMElevation = .low) {
        self.elevation = elevation
    }

    public func makeBody(configuration: Configuration) -> some View {
        IMFilledButtonBody(configuration: configuration, weight: .semibold, elevation: elevation)
    }
}

// MARK: - Secondary

/// Same surface treatment as primary, regular-weight label. Use when the action
/// is non-critical but you still want the card affordance. Its surface follows
/// the app's surface setting, as primary's does.
public struct IMSecondaryButtonStyle: ButtonStyle {
    private let elevation: IMElevation

    /// Creates the secondary button style. `elevation` sets the surface
    /// card's shadow (`.none` draws a flat card).
    nonisolated public init(elevation: IMElevation = .low) {
        self.elevation = elevation
    }

    public func makeBody(configuration: Configuration) -> some View {
        IMFilledButtonBody(configuration: configuration, weight: .regular, elevation: elevation)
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
            .foregroundStyle(IMTheme.controlForeground(enabled: isEnabled, role: configuration.role))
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
    /// (`.none` for a flat card).
    public static func imPrimary(elevation: IMElevation = .low) -> IMPrimaryButtonStyle {
        .init(elevation: elevation)
    }
}

extension ButtonStyle where Self == IMSecondaryButtonStyle {
    /// Same surface card, regular-weight label. Secondary actions next to a primary.
    public static var imSecondary: IMSecondaryButtonStyle { .init() }

    /// The secondary button with the surface card's shadow set to `elevation`
    /// (`.none` for a flat card).
    public static func imSecondary(elevation: IMElevation = .low) -> IMSecondaryButtonStyle {
        .init(elevation: elevation)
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

/// Primary and secondary buttons in a frosted app, side by side over a
/// colorful substrate, the way they sit over artwork.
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
                    .buttonStyle(.imPrimary)
                Button("Shuffle") {}
                    .buttonStyle(.imSecondary)
            }
            .imTokens { $0.surfaceFill = .frosted }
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
