import SwiftUI

/// Wraps the receiver in the standard iOSMtrls surface card: a rounded-rect
/// surface at the supplied radius with a two-layer drop shadow via
/// `.imElevation(_:)`, in the look the app's surface setting
/// (`IMTokens.surfaceFill`, `IMSurfaceFill`) gives it where it sits — the
/// opaque `IMTheme.Surface.primary` card in a solid app; in a frosted app,
/// frosted on the page or over art, and tinted on frost; solid under Reduce
/// Transparency. The content itself is never clipped — full-bleed children
/// extend past the rounded corners.
///
/// `IMSection`, `IMListCard`, and `IMActionGridButton` build on this modifier.
/// Use it when you want the same floating-surface treatment around a
/// custom layout without re-deriving fill / radius / shadow.
///
/// Honors the inherited `\.imSurfaceStyle` environment value:
///
/// - **Elevated** (the default at the root of a screen): draws the rounded
///   surface in its look — solid: the surface fill, two-layer shadow, and
///   (dark mode only) a `selectionRing` hairline; frosted: the backdrop blur,
///   translucent fill, shadow outside the shape, and light edge; tinted: the
///   tint with no blur, shadow outside the shape, and light edge — and
///   insets content by `padding`.
/// - **Flat** (when nested inside another card): draws nothing — no fill,
///   no shadow, whatever the setting — and skips `padding`. The content
///   rides directly on the parent surface with the parent's own interior
///   padding providing the only inset. This keeps nested primitives from
///   double-padding or stacking shadows when surfaces sit inside surfaces.
///
/// The card always sets `.flat` on its own content slot, so any further
/// surface primitives nested below demote in turn — including the self-filled
/// flat rows (`IMListRow`, `.imRow` `LabeledContent`, `.imBar`), which skip
/// their own square fill there so the card's rounded corners stay visible
/// even though the content isn't clipped.
private struct CardModifier: ViewModifier {
    @Environment(\.imSurfaceStyle) private var inheritedStyle
    @Environment(\.imSurfaceLook) private var look
    @Environment(\.imTokens) private var tokens
    let padding: EdgeInsets?
    let radius: CGFloat?
    let elevation: IMElevation

    func body(content: Content) -> some View {
        let radius = radius ?? tokens.radius.lg
        // Children of this card always render flat. Setting the env on
        // `content` (before chrome) scopes the override to descendants only;
        // the card's own background/shadow still reflect `inheritedStyle`.
        let demoted = content.imSurfaceStyle(.flat)

        return Group {
            switch inheritedStyle {
            case .elevated:
                applyPadding(
                    // Tell descendants this card's corner radius, and name
                    // its bounds below, so a child that paints to the edge
                    // (the swipe-row action tray) can round exactly the
                    // corners it shares with the card. Deliberately not
                    // `.containerShape(_:)`: on iOS 26 that also rounds every
                    // plain `.background(_:)` touching the card's edges.
                    demoted
                        .environment(\.imCardCornerRadius, radius)
                        // A control inside a solid card sits on black in dark
                        // mode, so it takes the brighter control outline.
                        .environment(\.imOnPrimarySurface, look == .solid)
                )
                    .coordinateSpace(.imCard)
                    // The elevated treatment, in the look resolved here.
                    // Solid: the surface fill casting the two-layer shadow,
                    // plus a dark-mode-only `selectionRing` hairline (a shadow
                    // alone can't separate a pure-black card from the
                    // near-black page; light mode lets the shadow do the
                    // work). Frosted: the blur, the translucent fill, the
                    // shadow outside the shape, and the light edge. Tinted:
                    // the tint, the shadow outside the shape, and the edge.
                    .imElevatedSurface(
                        RoundedRectangle(cornerRadius: radius, style: .continuous),
                        elevation: elevation
                    )
            case .flat:
                // No padding, no fill, no shadow — fully defer to the parent
                // surface. Parent's interior padding is the only thing
                // separating siblings.
                demoted
            }
        }
    }

    @ViewBuilder
    private func applyPadding<V: View>(_ view: V) -> some View {
        if let padding {
            view.padding(padding)
        } else {
            view
        }
    }
}

extension EnvironmentValues {
    /// Corner radius of the enclosing elevated `.imCard()`, whose bounds are
    /// the `.imCard` coordinate space; `nil` outside any card. A nested
    /// (flat) card leaves it alone — its content still sits on the outer
    /// card's surface.
    @Entry var imCardCornerRadius: CGFloat? = nil
}

extension NamedCoordinateSpace {
    /// The bounds of the nearest elevated `.imCard()`.
    static var imCard: NamedCoordinateSpace { .named("iOSMtrls.imCard") }
}

extension View {
    /// Apply the iOSMtrls surface-card visual: surface fill, rounded corners,
    /// two-layer drop shadow. Pass `padding:` to inset content inside the card;
    /// omit it if the caller is already padding their own content. `radius`
    /// defaults to the inherited `\.imTokens` large radius.
    ///
    /// The card follows the app's surface setting (`IMTokens.surfaceFill`).
    /// In a solid app it is the opaque `IMTheme.Surface.primary` card. In a
    /// frosted app it is frosted where it stands on the page or over art —
    /// it blurs what's behind it under a translucent fill with a light edge,
    /// and its shadow falls outside the card only — and tinted where it sits
    /// on frost (in a frosted card or on a sheet). Under Reduce Transparency
    /// it is solid in any app. The card tells its
    /// content what it sits on (`IMContentBackground`), so
    /// `IMTheme.Text.secondary` on frost takes the frosted secondary color by
    /// itself. A nested card draws nothing, whatever the setting.
    ///
    /// ```swift
    /// VStack(alignment: .leading, spacing: 2) {
    ///     Text("Street Fight").font(.headline)
    ///     Text("American Food")
    ///         .font(.caption)
    ///         .foregroundStyle(IMTheme.Text.secondary)
    /// }
    /// .imRowPadding()
    /// .imCard()
    /// ```
    public func imCard(
        padding: EdgeInsets? = nil,
        radius: CGFloat? = nil,
        elevation: IMElevation = .low
    ) -> some View {
        modifier(CardModifier(padding: padding, radius: radius, elevation: elevation))
    }

    /// Pads content to the row recipe — the one padding every row-like thing
    /// in iOSMtrls shares — so a hand-built row lines up with the library's
    /// rows (list rows, labeled content, inputs, pickers, toggles) in the same
    /// card or stack.
    ///
    /// The recipe is padding, not a fixed height: `IMTheme.rowVerticalPadding`
    /// (22) above and below the row's content and the inherited `spacing.lg`
    /// (16) at the sides (`IMTokens.rowInsets`), with the content
    /// leading-aligned across the full width. A row is its tallest content
    /// plus that padding: one line of `typography.rowTitle` text makes a
    /// 64 pt row; a `typography.caption` subtitle under it, a switch, or a
    /// segmented control makes it taller by its own height. Draws no surface:
    /// pair it with a bare `.imCard()` (no `padding:`), which fills in the
    /// look the app's surface setting gives it. A `Surface.primary` strip
    /// under a flat row is solid in any app; for flat rows that follow the
    /// setting, use the library's self-filled rows (`IMListRow`, the `.imRow`
    /// `LabeledContent` style).
    ///
    /// ```swift
    /// Text("Project Atlas")
    ///     .imRowPadding()
    ///     .imCard()
    /// ```
    public func imRowPadding() -> some View {
        modifier(RowPaddingModifier())
    }
}

/// The one definition of the row recipe, behind `.imRowPadding()` — which
/// every library row applies: `IMListRow`, the `.imRow` `LabeledContent`
/// style, the `.imBar` progress row, `IMListCard`'s default padding, the text
/// inputs (`imInputRow()`), the picker-row widgets (`imPickerRow()`), the
/// card disclosure header, and the filled button body.
private struct RowPaddingModifier: ViewModifier {
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(tokens.rowInsets)
    }
}

// MARK: - Previews

struct CardPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Elevated card — standard use
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("Card title")
                    .font(.headline)
                Text("Supporting body copy inside a `.imCard(padding:)` block.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .imCard(padding: .imBlock)

            // Nested card — inner card auto-demotes to flat (no double shadow)
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("Outer card")
                    .font(.headline)

                Text("Nested primitive — flat demotion, no double shadow")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(IMTheme.Spacing.md)
                    .imCard(padding: nil)
            }
            .imCard(padding: .imBlock)
        }
        .padding(IMTheme.Spacing.lg)
    }
}

#Preview("Card") {
    CardPreviewContent()
        .background(IMTheme.Surface.page)
}

#Preview("Card · Dark") {
    CardPreviewContent()
        .background(IMTheme.Surface.page)
        .preferredColorScheme(.dark)
}

/// A card in a frosted app over a colorful substrate, the way it sits over
/// artwork: a primary title over a secondary line (the frosted secondary
/// color, which the frost hands its content), a row lifted on
/// `Frosted.highlight`, and a plain row.
struct FrostedCardPreviewContent: View {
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

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Street Fight")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("American Food · 9 songs")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                .imRowPadding()
                Text("Cognitive Bosses")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .imRowPadding()
                    .background(IMTheme.Frosted.highlight)
                Text("Sigh Lens")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .imRowPadding()
            }
            .imCard()
            .imTokens { $0.surfaceFill = .frosted }
            .padding(IMTheme.Spacing.lg)
        }
    }
}

#Preview("Frosted Card") {
    FrostedCardPreviewContent()
}

#Preview("Frosted Card · Dark") {
    FrostedCardPreviewContent()
        .preferredColorScheme(.dark)
}
