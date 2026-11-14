import SwiftUI
import iOSMtrls

// MARK: - Shared sizes

/// Bottom room every Shop scroll view leaves so its last row clears the FAB:
/// the FAB's diameter plus an `xl` gap.
@MainActor let shopFabClearance: CGFloat = IMFloatingActionButton.diameter + IMTheme.Spacing.xl

/// A label thumbnail's edge in a row: the `IMAvatar` `.md` diameter (the
/// Music thumb).
let shopThumbSize: CGFloat = 44

/// The height of a featured carousel page.
let shopFeatureHeight: CGFloat = 180

/// The width of the product card the quick-add overlay previews.
let shopPreviewCardWidth: CGFloat = 220

// MARK: - Label art

/// A product's typographic label: its `color` fill and `ink` type, set in
/// fixed sizes because it is packaging art, not UI text. Always hidden from
/// VoiceOver, since the card or row around it names the product. Redacted
/// (loading), it fills with the skeleton gray instead, so the coffee colors
/// never show before the shop lands.
struct ShopLabelArt: View {
    enum Style: Hashable {
        /// A `shopThumbSize` square with the label's first letter.
        case thumb
        /// A square grid tile.
        case tile
        /// The product page's 3:2 label.
        case hero
        /// A featured carousel page.
        case banner(kicker: String, blurb: String)
    }

    let product: ShopProduct
    let style: Style
    @Environment(\.redactionReasons) private var redactionReasons

    init(product: ShopProduct, style: Style) {
        self.product = product
        self.style = style
    }

    var body: some View {
        art.accessibilityHidden(true)
    }

    private var fill: Color {
        redactionReasons.contains(.placeholder) ? IMTheme.separator : product.color
    }

    @ViewBuilder
    private var art: some View {
        switch style {
        case .thumb:
            Text(String(product.labelTitle.prefix(1)))
                .font(.system(size: 20, weight: .black))
                .foregroundStyle(product.ink)
                .frame(width: shopThumbSize, height: shopThumbSize)
                .background(fill, in: RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
        case .tile:
            RoundedRectangle(cornerRadius: IMTheme.Radius.sm)
                .fill(fill)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    label(brand: 9, title: 26, footer: 10)
                        .padding(IMTheme.Spacing.md)
                }
        case .hero:
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg)
                .fill(fill)
                .aspectRatio(3 / 2, contentMode: .fit)
                .overlay {
                    label(brand: 11, title: 48, footer: 13)
                        .padding(IMTheme.Spacing.xl)
                }
        case .banner(let kicker, let blurb):
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg)
                .fill(fill)
                .frame(maxWidth: .infinity)
                .frame(height: shopFeatureHeight)
                .overlay {
                    banner(kicker: kicker, blurb: blurb)
                        .padding(IMTheme.Spacing.lg)
                }
        }
    }

    /// The tile and hero label: the brand over the label title and footer,
    /// at the given sizes.
    private func label(brand: CGFloat, title: CGFloat, footer: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("FERRY LINE")
                .font(.system(size: brand, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(product.ink.opacity(0.7))
            Spacer(minLength: 0)
            Text(product.labelTitle)
                .font(.system(size: title, weight: .black))
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .foregroundStyle(product.ink)
            Text(product.labelFooter)
                .font(.system(size: footer, weight: .semibold))
                .tracking(1)
                .foregroundStyle(product.ink.opacity(0.8))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    /// The carousel page: the kicker over the label title, the blurb and
    /// the price label.
    private func banner(kicker: String, blurb: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(kicker.uppercased())
                .font(.system(size: 11, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(product.ink.opacity(0.8))
            Spacer(minLength: 0)
            Text(product.labelTitle)
                .font(.system(size: 36, weight: .black))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(product.ink)
            Text(blurb)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(2)
                .foregroundStyle(product.ink.opacity(0.85))
            Text(product.priceLabel)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(product.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Totals

/// Subtotal and Shipping ("Free" at 0), a divider, then the Total: stacked
/// `.imRow` rows with monospaced figures.
struct ShopTotalsRows: View {
    let subtotal: Int
    let shipping: Int

    var body: some View {
        VStack(spacing: 0) {
            LabeledContent("Subtotal", value: shopPrice(subtotal))
            LabeledContent("Shipping", value: shipping == 0 ? "Free" : shopPrice(shipping))
            IMDivider(inset: IMTheme.Spacing.lg)
            LabeledContent {
                Text(shopPrice(subtotal + shipping))
                    .fontWeight(.semibold)
                    .foregroundStyle(IMTheme.Text.primary)
            } label: {
                Text("Total")
            }
        }
        .labeledContentStyle(.imRow)
        .monospacedDigit()
    }
}

extension View {
    /// The scene's one background, so the whole app feels like a coffee
    /// shop: roasted beans as an art backdrop behind this view, blurred so
    /// they still read as beans. Light mode's white wash already softens
    /// them; dark mode's black wash leaves the beans' highlights hard against
    /// the dark, so dark blurs more. Public domain, from Wikimedia Commons.
    func shopBackdrop() -> some View {
        modifier(ShopBackdrop())
    }
}

private struct ShopBackdrop: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.imArtBackdrop(
            url: URL(string: "https://commons.wikimedia.org/wiki/Special:FilePath/Roasted_coffee_beans.jpg?width=1000"),
            blur: colorScheme == .dark ? 10 : 2
        )
    }
}
