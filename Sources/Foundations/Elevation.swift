import SwiftUI

/// IMElevation levels used by floating-surface primitives. Most levels render
/// as a two-layer drop shadow (near + far) so the cast feels physical: a
/// tight shadow close to the surface plus a softer, wider one further out.
/// `.none` opts out of the shadow entirely while keeping the view hierarchy
/// identical across levels so animations remain smooth.
public enum IMElevation: Sendable, Hashable {
    /// No shadow at all. For surfaces that keep the card fill and shape but must
    /// not cast — dense tile grids and horizontal card bands where per-item
    /// shadows stack into visual noise.
    case none
    /// Default surface elevation: cards, filled buttons, toolbar chips,
    /// action grid buttons.
    case low
    /// Deeper lift for bottom sheets (`.imSheet`) and prominent overlays —
    /// sits higher off the page than a `.low` row card.
    case medium
    /// Text-legibility shadow for floating labels (`IMSectionHeader`) that
    /// must stay readable over `IMBackdropBlur` and busy substrates. Same
    /// two-layer recipe, tuned tighter and darker for glyph edges.
    case text

    fileprivate var near: (radius: CGFloat, y: CGFloat, color: Color) {
        switch self {
        // `.none` uses clear/zero rather than branching in the modifier so view
        // identity stays stable across elevation transitions — animation-safe.
        case .none:   (0, 0, Color.clear)
        case .low:    (4, 2, IMTheme.Shadow.near)
        case .medium: (6, 4, IMTheme.Shadow.near)
        case .text:   (3, 1, IMTheme.Shadow.textNear)
        }
    }

    fileprivate var far: (radius: CGFloat, y: CGFloat, color: Color) {
        switch self {
        // `.none` uses clear/zero rather than branching in the modifier so view
        // identity stays stable across elevation transitions — animation-safe.
        case .none:   (0, 0, Color.clear)
        case .low:    (16, 10, IMTheme.Shadow.far)
        case .medium: (28, 18, IMTheme.Shadow.far)
        case .text:   (10, 4, IMTheme.Shadow.textFar)
        }
    }
}

private struct ElevationModifier: ViewModifier {
    let level: IMElevation

    func body(content: Content) -> some View {
        content
            .shadow(color: level.near.color, radius: level.near.radius, x: 0, y: level.near.y)
            .shadow(color: level.far.color, radius: level.far.radius, x: 0, y: level.far.y)
    }
}

extension View {
    /// Apply an iOSMtrls elevation (two-layer drop shadow). Use this rather
    /// than hand-rolling `.shadow().shadow()` in primitives.
    public func imElevation(_ level: IMElevation) -> some View {
        modifier(ElevationModifier(level: level))
    }
}

// MARK: - Previews

struct ElevationPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .frame(width: 120, height: 72)
                .imElevation(.medium)
                .overlay(
                    Text(".medium")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.secondary)
                )

            RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .frame(width: 120, height: 72)
                .imElevation(.low)
                .overlay(
                    Text(".low")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.secondary)
                )

            RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .frame(width: 120, height: 72)
                .imElevation(.none)
                .overlay(
                    Text(".none")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.secondary)
                )

            Text("Section label")
                .font(.caption.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .imElevation(.text)
        }
        .padding(IMTheme.Spacing.lg)
    }
}

#Preview("Elevation") {
    ElevationPreviewContent()
        .background(IMTheme.Surface.page)
}

#Preview("Elevation · Dark") {
    ElevationPreviewContent()
        .background(IMTheme.Surface.page)
        .preferredColorScheme(.dark)
}
