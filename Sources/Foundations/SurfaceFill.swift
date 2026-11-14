import SwiftUI

/// How an elevated surface fills its shape — the card behind `.imCard()` and
/// the filled buttons (`.imPrimary`, `.imSecondary`).
///
/// - **Solid** (the default): the opaque `IMTheme.Surface.primary` fill, with
///   a `selectionRing` hairline in dark mode — the standard floating surface
///   on `IMTheme.Surface.page`.
/// - **Frosted**: glass over whatever sits behind the surface, for surfaces
///   over artwork or photos. The shape blurs what's behind it
///   (`IMBackdropBlur` at `IMTheme.Frosted.blurRadius`, with no tint or
///   saturation boost), lays `IMTheme.Frosted.fill` (`Surface.primary`,
///   translucent) over the blur, and outlines itself with the light
///   `IMTheme.Frosted.edge` hairline in both modes. The elevation shadow
///   falls outside the shape only, so it never darkens the glass. It tells
///   its content it sits on `.glass` (`IMContentBackground`), so
///   `IMTheme.Text.secondary` on it takes `IMTheme.Frosted.secondaryText`; a
///   lifted row (a playing track) sits on `IMTheme.Frosted.highlight`.
///
/// The fill changes only what the surface paints: its size, radius, padding
/// and press feedback are the same either way. A card nested inside another
/// card still draws nothing, whatever its fill.
public enum IMSurfaceFill: Sendable, Hashable {
    /// The opaque `IMTheme.Surface.primary` fill.
    case solid
    /// Backdrop blur under a translucent `Surface.primary` fill, with a
    /// light edge.
    case frosted
}
