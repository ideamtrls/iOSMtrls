import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
import iOSMtrls

/// Shared rendering helpers used by every category catalog view. All are
/// `@MainActor` because they compose SwiftUI views, which are MainActor-isolated
/// under Swift 6 strict concurrency.

@MainActor
@ViewBuilder
func legacyCatalogCategoryHeader(_ title: String) -> some View {
    // The page title is a IMPageHeader (font, color, leading alignment, and
    // legibility shadow come from the component); this helper only adds the
    // catalog's page-edge padding.
    IMPageHeader(title)
        .padding(.top, IMTheme.Spacing.md)
        .padding(.horizontal, IMTheme.Spacing.lg)
}

/// Section block used inside every catalog. The section header is always
/// inset from the screen edge; content sits flush so individual sections
/// decide their own horizontal treatment (most pad themselves, list and
/// full-bleed sections don't).
@MainActor
@ViewBuilder
func legacyCatalogGroup<Content: View>(
    title: String,
    @ViewBuilder content: () -> Content
) -> some View {
    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
        IMSectionHeader(title)
            .padding(.horizontal, IMTheme.Spacing.lg)
        content()
    }
}

/// Provides the full-bleed `Surface.primary` demo strip (the
/// `IMSection(.flat)`-style placement) for widgets, which are flat by nature.
/// Widgets never self-card; they always render as bare padded rows and derive
/// their surface from whatever container they sit in — `.imCard()`, `IMSection`,
/// a sheet, etc. This helper simulates that "flat container" placement so a page
/// can show the widget as it looks when the surrounding surface supplies the fill.
///
/// `padding` defaults to zero — widgets self-pad horizontally, so the flat strip
/// sits flush to the screen edges (the common case, so widget pages just write
/// `legacyCatalogFlatDemo { … }`). Pass explicit insets for the rare widget that needs
/// breathing room around the strip (a standing-label form, a chip group).
@MainActor
@ViewBuilder
func legacyCatalogFlatDemo<Content: View>(
    padding: EdgeInsets = EdgeInsets(),
    @ViewBuilder content: () -> Content
) -> some View {
    content()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(padding)
        .background(IMTheme.Surface.primary)
}

/// Emits the canonical widget catalog pair — the **"Flat"** group (the widget on
/// a full-bleed `legacyCatalogFlatDemo` strip) then the **"Card"** group (the same
/// widget in a bare `.imCard()`), the two-group block every text-input and
/// row-picker page opens with. Takes the flat and card widgets as separate
/// builders so each keeps its own state binding and the two demos stay
/// independent (dragging the flat slider must not move the card one).
@MainActor
@ViewBuilder
func legacyWidgetCatalogPair<Flat: View, Card: View>(
    @ViewBuilder flat: () -> Flat,
    @ViewBuilder card: () -> Card
) -> some View {
    legacyCatalogGroup(title: "Flat") {
        legacyCatalogFlatDemo { flat() }
    }
    legacyCatalogGroup(title: "Card") {
        card()
            .imCard()
            .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

@MainActor
@ViewBuilder
func legacyCatalogSwatch(_ name: String, _ color: Color, textColor: Bool = false) -> some View {
    HStack(spacing: IMTheme.Spacing.md) {
        if textColor {
            Text("Aa")
                .font(.title3.bold())
                .foregroundStyle(color)
                .frame(width: 44, height: 32)
                .background(RoundedRectangle(cornerRadius: IMTheme.Radius.sm).fill(IMTheme.Surface.primary))
        } else {
            RoundedRectangle(cornerRadius: IMTheme.Radius.sm)
                .fill(color)
                .frame(width: 44, height: 32)
                .overlay(
                    RoundedRectangle(cornerRadius: IMTheme.Radius.sm)
                        .strokeBorder(IMTheme.separator, lineWidth: IMTheme.hairlineWidth)
                )
        }
        Text(name).font(.subheadline.monospaced())
        Spacer()
    }
}

@MainActor
@ViewBuilder
func legacyCatalogSpacingChip(_ name: String, _ value: CGFloat) -> some View {
    VStack(spacing: 4) {
        RoundedRectangle(cornerRadius: 2)
            .fill(IMTheme.Semantic.info)
            .frame(width: value, height: 24)
        Text(name).font(.caption2.monospaced())
        Text("\(Int(value))").font(.caption2).foregroundStyle(.secondary)
    }
}

@MainActor
@ViewBuilder
func legacyCatalogRadiusChip(_ name: String, _ value: CGFloat) -> some View {
    VStack(spacing: 4) {
        RoundedRectangle(cornerRadius: value, style: .continuous)
            .fill(IMTheme.Surface.primary)
            .frame(width: 56, height: 56)
            .imElevation(.low)
        Text(name).font(.caption2.monospaced())
        Text("\(Int(value))").font(.caption2).foregroundStyle(.secondary)
    }
}

@MainActor
@ViewBuilder
func legacyCatalogElevationChip(_ name: String, _ level: IMElevation) -> some View {
    VStack(spacing: 6) {
        RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
            .fill(IMTheme.Surface.primary)
            .frame(width: 80, height: 56)
            .imElevation(level)
        Text(name).font(.caption2.monospaced())
    }
}

/// Row showing one dynamic-type text style: the style name in monospaced
/// secondary on the left, a sample of text rendered at that style on the
/// right, and a metadata line beneath the sample with the resolved font
/// name and point size pulled live from `UIFont.preferredFont(forTextStyle:)`.
@MainActor
@ViewBuilder
func legacyCatalogTypeRow(_ name: String, _ font: Font, _ uiStyle: UIFont.TextStyle) -> some View {
    let resolved = UIFont.preferredFont(forTextStyle: uiStyle)
    let labelColumnWidth: CGFloat = 90

    VStack(alignment: .leading, spacing: 2) {
        HStack(alignment: .firstTextBaseline, spacing: IMTheme.Spacing.md) {
            Text(name)
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
                .frame(width: labelColumnWidth, alignment: .leading)
            Text("The quick brown fox")
                .font(font)
                .foregroundStyle(IMTheme.Text.primary)
            Spacer(minLength: 0)
        }
        Text("\(resolved.fontName) · \(Int(resolved.pointSize))pt")
            .font(.caption2.monospaced())
            .foregroundStyle(.secondary)
            .padding(.leading, labelColumnWidth + IMTheme.Spacing.md)
    }
}
