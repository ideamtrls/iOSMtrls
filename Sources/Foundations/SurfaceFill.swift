import SwiftUI

/// How an app's surfaces fill their shapes: the app's setting,
/// `IMTokens.surfaceFill`, set once at the root with
/// `.imTokens { $0.surfaceFill = .frosted }` or on any subtree (the innermost
/// setting wins).
///
/// A screen has two layers. The **backdrop layer** is what the screen stands
/// on — the page (`IMTheme.Surface.page`), the art backdrop, a photo — and
/// the setting never changes it. The **surface layer** is what floats on it —
/// cards, sheets, buttons, chips, fields — and the setting decides how that
/// fills. Each surface takes one of three looks, from the setting and from
/// what it sits on:
///
/// - **Solid** (a solid app, on anything, or any app under Reduce
///   Transparency): the opaque
///   `IMTheme.Surface.primary` fill, with a `selectionRing` hairline in dark
///   mode — the standard floating surface on `IMTheme.Surface.page`.
/// - **Frosted** (a frosted app, a surface on the backdrop layer): frost over
///   whatever sits behind the surface. The shape blurs what's behind it
///   (`IMBackdropBlur` at ``IMBlur/frost``, with no tint or
///   saturation boost), lays `IMTheme.Frosted.fill` (`Surface.primary`,
///   translucent) over the blur, and outlines itself with the light
///   `IMTheme.Frosted.edge` hairline in both modes. The elevation shadow
///   falls outside the shape only, so it never darkens the frost. It tells
///   its content it sits on frost (`IMContentBackground.frosted`), so
///   `IMTheme.Text.secondary` on it takes `IMTheme.Frosted.secondaryText`; a
///   lifted row (a playing track) sits on `IMTheme.Frosted.highlight`.
/// - **Tinted** (a frosted app, a piece sitting on frost — a field, row,
///   button or chip in a frosted card or on a sheet): the tint,
///   `IMTheme.Frosted.embeddedFill`, drawn with no blur of its own over the
///   frost, with the `IMTheme.Frosted.edge` hairline. It reads as the solid
///   surface made frosty, standing out from the frost without breaking it,
///   and the frosted text colors hold their contrast on it.
///
/// The fill changes only what a surface paints: its size, radius, padding
/// and press feedback are the same in every look. A card nested inside
/// another card still draws nothing, whatever the setting. Every elevated
/// surface follows it — cards and everything built on them (sections, the
/// card disclosure, list cards, action-grid tiles), tabs, filled buttons,
/// toolbar chips, filter chips, tags and the segmented control — so a surface
/// takes no fill of its own: set the setting on the subtree instead. The
/// actions overlay sets `.solid` on its content, so the remote's tiles are
/// solid in either setting, and the floating action button that opens them
/// is always solid too, so it's always easy to see. The full-bleed flat
/// rows that paint their own fill (`IMListRow`, the `.imRow` labeled
/// content, the `.imBar` progress row, a
/// flat `IMSection`, the reorderable row list's rows) take the same looks
/// with no edge and no shadow, since a full-bleed rectangle has no shape to
/// outline.
///
/// Under Reduce Transparency (`accessibilityReduceTransparency`) every
/// surface is solid whatever the setting, sheets included: cards, buttons,
/// tabs, rows and a sheet's card draw the opaque
/// `IMTheme.Surface.primary`. The quiet washes of a chip, a tag and the
/// segmented control's track are solid in the same sense, a light wash of the
/// text color with no blur, so they stay translucent.
public enum IMSurfaceFill: Sendable, Hashable {
    /// Every surface is solid: the opaque `IMTheme.Surface.primary` fill.
    case solid
    /// Surfaces on the backdrop layer are frosted — backdrop blur under a
    /// translucent `Surface.primary` fill, with a light edge — and pieces
    /// sitting on frost take the tint. Under Reduce Transparency every
    /// surface is solid instead.
    case frosted
}

/// The look a surface takes where it sits, resolved from the app's setting
/// (`IMTokens.surfaceFill`), what the surface sits on
/// (`IMContentBackground`) and Reduce Transparency. See `IMSurfaceFill` for
/// each look's recipe.
enum IMSurfaceLook: Sendable, Hashable {
    /// The opaque `IMTheme.Surface.primary` fill.
    case solid
    /// Backdrop blur under `IMTheme.Frosted.fill`, with the frosted edge.
    case frosted
    /// The tint, `IMTheme.Frosted.embeddedFill`, with no blur of its own and
    /// the frosted edge.
    case tinted
}

extension IMSurfaceFill {
    /// The look a surface takes on `background`. A solid app is solid on
    /// anything. A frosted app frosts a surface on the backdrop layer (the
    /// page, an opaque surface, art) and tints one that sits on frost. Under
    /// `reduceTransparency` every surface is solid, whatever the setting.
    func look(on background: IMContentBackground, reduceTransparency: Bool) -> IMSurfaceLook {
        if reduceTransparency { return .solid }
        return switch self {
        case .solid:
            .solid
        case .frosted:
            switch background {
            case .frosted: .tinted
            case .surface, .art: .frosted
            }
        }
    }
}

extension EnvironmentValues {
    /// The look a surface placed here takes: the innermost
    /// `imTokens.surfaceFill` resolved on the `imContentBackground` here,
    /// solid under `accessibilityReduceTransparency`, so it follows the
    /// setting, the surface around the reader and Reduce Transparency. Every
    /// piece that reads it, the ones that branch on it directly included
    /// (the banner's scrim, `imSolidOutline`, the toast's pill), turns solid
    /// under Reduce Transparency with it.
    var imSurfaceLook: IMSurfaceLook {
        imTokens.surfaceFill.look(on: imContentBackground, reduceTransparency: accessibilityReduceTransparency)
    }
}
