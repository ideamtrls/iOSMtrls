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
/// Widgets (text inputs, picker rows, list rows) do NOT read this value —
/// they have a single flat rendering and expect a container to supply the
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
    /// another.
    case flat
}

extension EnvironmentValues {
    /// The active surface treatment for the current view subtree. `.elevated`
    /// at the screen root; `.flat` inside a `.imCard()` so nested containers
    /// demote automatically. Read by `CardModifier` and any custom container
    /// that participates in the same nesting contract.
    @Entry public var imSurfaceStyle: IMSurfaceStyle = .elevated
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
    /// Standard card-row interior insets: horizontal `.lg`, vertical `.md`.
    /// Use as the `padding:` argument of `.imCard(padding:)` for custom
    /// row-style content.
    public static let imRow = IMTokens.standard.rowInsets

    /// Uniform card insets at `.lg` on every edge — for prose / block cards
    /// (Section, free-text blocks) where horizontal and vertical should match.
    public static let imBlock = IMTokens.standard.blockInsets

    /// Full-bleed list-row padding for primitives that ARE their own surface
    /// — `IMListRow`, `IMRowLabeledContentStyle`, `IMBarProgressViewStyle`.
    /// Horizontal matches `IMTheme.Input.inset` so a stacked input and list
    /// row line up; vertical is `.lg` (16) for the breathing room a tappable
    /// row needs. Distinct from `.imRow` (12v/16h) which is the card-interior
    /// padding for primitives that sit *inside* `.imCard(padding:)`.
    public static let imListRow = IMTokens.standard.listRowInsets

    /// Title-strip padding shared by `IMPanel` and `IMToolbar`. Tighter
    /// vertical (10) than `.imListRow` so the strip reads as a header, not
    /// a full row. Horizontal matches `.imListRow` so a header above a list
    /// shares the same gutter.
    public static let imTitleBar = IMTokens.standard.titleBarInsets
}
