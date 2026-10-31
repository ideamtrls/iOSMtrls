import SwiftUI

/// Wraps the receiver in the standard iOSMtrls surface card: a rounded-rect
/// `IMTheme.Surface.primary` background fill at the supplied radius and a
/// two-layer drop shadow via `.imElevation(_:)`. The content itself is never
/// clipped — full-bleed children extend past the rounded corners.
///
/// This is the raw form `IMListRow` and `IMActionGridButton` already implement
/// inline. Use it when you want the same floating-surface treatment around a
/// custom layout without re-deriving fill / radius / shadow.
///
/// Honors the inherited `\.imSurfaceStyle` environment value:
///
/// - **Elevated** (the default at the root of a screen): draws the rounded
///   surface fill, two-layer shadow, and (dark mode only) a `selectionRing`
///   hairline, and insets content by `padding`.
/// - **Flat** (when nested inside another card): draws nothing — no fill,
///   no shadow — and skips `padding`. The content rides
///   directly on the parent surface with the parent's own interior padding
///   providing the only inset. This keeps nested primitives from
///   double-padding or stacking shadows when surfaces sit inside surfaces.
///
/// The card always sets `.flat` on its own content slot, so any further
/// surface primitives nested below demote in turn — including the self-filled
/// flat rows (`IMListRow`, `.imRow` `LabeledContent`, `.imBar`), which skip
/// their own square fill there so the card's rounded corners stay visible
/// even though the content isn't clipped.
private struct CardModifier: ViewModifier {
    @Environment(\.imSurfaceStyle) private var inheritedStyle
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
                applyPadding(demoted)
                    // The elevated treatment: the surface fill casting the
                    // two-layer shadow, plus a dark-mode-only `selectionRing`
                    // hairline (a shadow alone can't separate a pure-black card
                    // from the near-black page; light mode lets the shadow do
                    // the work).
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

extension View {
    /// Apply the iOSMtrls surface-card visual: surface fill, rounded corners,
    /// two-layer drop shadow. Pass `padding:` to inset content inside the card;
    /// omit it if the caller is already padding their own content. `radius`
    /// defaults to the inherited `\.imTokens` large radius.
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
    /// Leading-aligns the content across the full width, insets it by the
    /// inherited `\.imTokens` spacing — `spacing.lg` (16) horizontally,
    /// `spacing.md` (12) vertically — and holds the row at
    /// `IMTheme.rowMinHeight` (64), vertically centered. A row's two lines are
    /// a `typography.rowTitle` title over a `typography.caption` subtitle,
    /// 2 pt apart: 40 pt of text, so one- and two-line rows both land on 64 at
    /// the default text size; only longer content grows. Draws no surface:
    /// pair it with a bare `.imCard()` (no `padding:`), or a `Surface.primary`
    /// strip for a flat row.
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
            .padding(.horizontal, tokens.spacing.lg)
            .padding(.vertical, tokens.spacing.md)
            .frame(minHeight: IMTheme.rowMinHeight)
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
