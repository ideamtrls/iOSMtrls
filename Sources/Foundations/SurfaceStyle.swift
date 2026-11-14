import SwiftUI

/// Visual treatment surface-bearing containers apply to themselves: a card
/// with rounded corners, a drop shadow, and (in dark mode) a hairline
/// (`.elevated`), or nothing at all (`.flat`) — deferring entirely to the
/// parent surface.
///
/// Propagated via `\.imSurfaceStyle` in the SwiftUI environment. The default
/// at the root of a screen is `.elevated`, so a `.imCard()` sitting on
/// `IMTheme.Surface.page` renders as a floating surface. Containers override
/// the value to `.flat` for their content slot, so a card nested inside
/// another card demotes itself automatically — you never get shadow-on-shadow
/// stacking or double padding.
///
/// The self-filled flat rows — `IMListRow`, the `.imRow` `LabeledContent`
/// style, the `.imBar` `ProgressView` style, and `IMSection`'s `.flat` block —
/// read it to decide whether to paint their own full-bleed
/// `IMTheme.Surface.primary` fill: `.elevated` (standing on the page) paints
/// it, `.flat` (inside a card) skips it, so the card's rounded surface shows
/// instead of a square row fill covering its corners. Their hit area stays
/// the full row either way.
///
/// Widgets (text inputs, picker rows, toggles, sliders) do NOT read this
/// value — they never paint a fill and expect a container to supply the
/// surface. Override per-subtree with `.imSurfaceStyle(_:)` only to flatten
/// or re-lift a *container* primitive, or to opt a custom surface primitive
/// into the same nesting contract.
public enum IMSurfaceStyle: Sendable, Hashable {
    /// The default at the root of a screen: rounded fill, corner radius,
    /// two-layer drop shadow via `.imElevation(_:)`, and a dark-mode-only
    /// hairline. Containers render as floating surfaces over
    /// `IMTheme.Surface.page`.
    case elevated
    /// Nested container mode: no fill, no rounded corners, no shadow, no
    /// hairline. Containers inside a `.imCard()` inherit this automatically
    /// so surfaces never double-pad or stack shadows when one lives inside
    /// another, and self-filled flat rows skip their own fill.
    case flat
}

extension EnvironmentValues {
    /// The active surface treatment for the current view subtree. `.elevated`
    /// at the screen root; `.flat` inside a `.imCard()` so nested containers
    /// demote automatically. Read by `CardModifier`, the self-filled flat rows
    /// (via `imFlatRowSurface()`), and any custom container that participates
    /// in the same nesting contract.
    @Entry public var imSurfaceStyle: IMSurfaceStyle = .elevated
}

extension View {
    /// The surface of a self-filled flat row (`IMListRow`, the `.imRow`
    /// `LabeledContent` style, the `.imBar` `ProgressView` style, `IMSection`'s
    /// `.flat` block): a full-bleed `IMTheme.Surface.primary` fill when the
    /// inherited `\.imSurfaceStyle` is `.elevated` — the row stands on the page
    /// and is its own surface — and no fill when it is `.flat`, so inside a
    /// `.imCard()` the card's rounded fill shows and the row never squares its
    /// corners. The row keeps a full-rect `contentShape` in both modes, so a
    /// caller's tap gesture (or a `.plain` button label) hit-tests the whole
    /// row, not just its drawn glyphs, exactly as it does over the fill.
    func imFlatRowSurface() -> some View {
        modifier(FlatRowSurfaceModifier())
    }
}

private struct FlatRowSurfaceModifier: ViewModifier {
    @Environment(\.imSurfaceStyle) private var surfaceStyle
    @Environment(\.imContentBackground) private var inheritedBackground

    func body(content: Content) -> some View {
        content
            // On its own fill, text takes the mode's colors; inside a card it
            // keeps whatever the card set.
            .imContentBackground(surfaceStyle == .elevated ? .surface : inheritedBackground)
            // `Color.clear` rather than a conditional view keeps the row's
            // identity stable when the surface style changes.
            .background(surfaceStyle == .elevated ? IMTheme.Surface.primary : Color.clear)
            .contentShape(Rectangle())
    }
}

extension View {
    /// Override the inherited surface style for this view and its descendants.
    /// Use to flatten or re-lift a container primitive, or to opt a custom
    /// container into the same nesting contract. Not for widgets (inputs,
    /// picker rows) — those ignore this value.
    public func imSurfaceStyle(_ style: IMSurfaceStyle) -> some View {
        environment(\.imSurfaceStyle, style)
    }
}

extension EdgeInsets {
    /// The row recipe's insets: horizontal `.lg` (16), vertical
    /// `IMTheme.rowVerticalPadding` (22).
    /// For a row, prefer `.imRowPadding()`, which applies these insets from
    /// the inherited tokens, spans the width, and still applies inside a
    /// nested card.
    public static let imRow = IMTokens.standard.rowInsets

    /// Uniform card insets at `.lg` on every edge — for prose / block cards
    /// (Section, free-text blocks) where horizontal and vertical should match.
    public static let imBlock = IMTokens.standard.blockInsets

    /// Title-strip padding shared by the panel title bars and `IMToolbar`: 10 vertical,
    /// 14 horizontal — tighter than the row recipe, so the strip reads as a
    /// header, not a row.
    public static let imTitleBar = IMTokens.standard.titleBarInsets
}
