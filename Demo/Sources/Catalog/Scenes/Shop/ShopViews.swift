import SwiftUI
import iOSMtrls

// MARK: - Shared sizes

/// A label thumbnail's edge in a row: the `IMAvatar` `.md` diameter (the
/// Music thumb).
let shopThumbSize: CGFloat = 44

/// The height of a featured carousel page.
let shopFeatureHeight: CGFloat = 180

/// How much of a featured page's width its type takes over a photo: the
/// side its leading scrim darkens.
let shopBannerTypeWidth: CGFloat = 0.6

/// The width of the product card the quick-add overlay previews.
let shopPreviewCardWidth: CGFloat = 220

// MARK: - Label art

/// A product's picture: a coffee's bag photo, or for gear its typographic
/// label, its `color` fill and `ink` type, set in fixed sizes because it is
/// packaging art, not UI text. A photo carries no label type (the name sits
/// beside it everywhere); the banner keeps its copy over a dark scrim, darkest
/// under the copy's leading column, as art text on dark art. Always
/// hidden from VoiceOver, since the card or row around it names the product.
/// Redacted (loading), it is the label in the skeleton gray, so no photo or
/// coffee color shows before the shop lands; a photo still loading shows the
/// product's `color`.
struct ShopLabelArt: View {
    enum Style: Hashable {
        /// A `shopThumbSize` square with the label's first letter.
        case thumb
        /// A square grid tile, square-cornered: it fills its card's top
        /// edge to edge, and the card's corners round it.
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

    private var isRedacted: Bool { redactionReasons.contains(.placeholder) }

    @ViewBuilder
    private var art: some View {
        if !isRedacted, let small = product.photoURL(width: 600), let large = product.photoURL(width: 1200) {
            photo(small: small, large: large)
        } else {
            label
        }
    }

    @ViewBuilder
    private func photo(small: URL, large: URL) -> some View {
        switch style {
        case .thumb:
            IMRemoteImage(url: small, size: shopThumbSize, cornerRadius: IMTheme.Radius.sm) { product.color }
        case .tile:
            IMRemoteImage(url: small, cornerRadius: 0) { product.color }
                .aspectRatio(1, contentMode: .fit)
        case .hero:
            IMRemoteImage(url: large, cornerRadius: IMTheme.Radius.lg) { product.color }
                .aspectRatio(3 / 2, contentMode: .fit)
        case .banner(let kicker, let blurb):
            IMRemoteImage(url: large, cornerRadius: IMTheme.Radius.lg) { product.color }
                .frame(maxWidth: .infinity)
                .frame(height: shopFeatureHeight)
                .overlay {
                    ZStack {
                        LinearGradient(stops: Self.verticalScrim, startPoint: .top, endPoint: .bottom)
                        LinearGradient(stops: Self.leadingScrim, startPoint: .leading, endPoint: .trailing)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                }
                .overlay {
                    // The type keeps to the side the leading scrim darkens,
                    // as art text on dark art: the art's light ink with its
                    // shadow under the glyphs.
                    GeometryReader { proxy in
                        banner(kicker: kicker, blurb: blurb, ink: nil, blurbLines: 3)
                            .padding(IMTheme.Spacing.lg)
                            .frame(width: proxy.size.width * shopBannerTypeWidth, height: proxy.size.height)
                            .imArtText()
                            .imContentBackground(.art(.dark))
                    }
                }
        }
    }

    /// Darkens a banner's photo under its type: lightly behind the kicker,
    /// most behind the title. Black at 45 % at the top, 15 % a third of the
    /// way down, where the photo shows through most, and 75 % at the bottom.
    private static let verticalScrim: [Gradient.Stop] = [
        Gradient.Stop(color: .black.opacity(0.45), location: 0),
        Gradient.Stop(color: .black.opacity(0.15), location: 0.35),
        Gradient.Stop(color: .black.opacity(0.75), location: 1),
    ]

    /// Darkens a banner's photo under its type, over the top-to-bottom
    /// scrim: black at 70 % at the leading edge, easing off (70 % × (1 − t²)
    /// for t across the type's column) to clear at `shopBannerTypeWidth`, so
    /// it holds under the type, a printed label on the bag included, and
    /// falls away past it, where the photo shows.
    private static var leadingScrim: [Gradient.Stop] {
        (0...6).map { step in
            let t = Double(step) / 6
            return Gradient.Stop(color: .black.opacity(0.7 * (1 - t * t)), location: t * shopBannerTypeWidth)
        }
    }

    @ViewBuilder
    private var label: some View {
        switch style {
        case .thumb:
            Text(String(product.labelTitle.prefix(1)))
                .font(.system(size: 20, weight: .black))
                .foregroundStyle(product.ink)
                .frame(width: shopThumbSize, height: shopThumbSize)
                .background(fill, in: RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
        case .tile:
            Rectangle()
                .fill(fill)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    labelType(brand: 9, title: 26, footer: 10)
                        .padding(IMTheme.Spacing.md)
                }
        case .hero:
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg)
                .fill(fill)
                .aspectRatio(3 / 2, contentMode: .fit)
                .overlay {
                    labelType(brand: 11, title: 48, footer: 13)
                        .padding(IMTheme.Spacing.xl)
                }
        case .banner(let kicker, let blurb):
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg)
                .fill(fill)
                .frame(maxWidth: .infinity)
                .frame(height: shopFeatureHeight)
                .overlay {
                    banner(kicker: kicker, blurb: blurb, ink: product.ink, blurbLines: 2)
                        .padding(IMTheme.Spacing.lg)
                }
        }
    }

    /// The tile and hero label: the brand over the label title and footer,
    /// at the given sizes.
    private func labelType(brand: CGFloat, title: CGFloat, footer: CGFloat) -> some View {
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

    /// The carousel page: the kicker over the label title, the blurb (up to
    /// `blurbLines` lines) and the price label, in `ink`, or with no `ink`
    /// in the ink the view inherits (art text over a photo); the kicker and
    /// the blurb a little fainter.
    private func banner(kicker: String, blurb: String, ink: Color?, blurbLines: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(kicker.uppercased())
                .font(.system(size: 11, weight: .bold))
                .tracking(1.5)
                .shopInk(ink, opacity: 0.8)
            Spacer(minLength: 0)
            Text(product.labelTitle)
                .font(.system(size: 36, weight: .black))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .shopInk(ink)
            Text(blurb)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(blurbLines)
                .shopInk(ink, opacity: 0.85)
            Text(product.priceLabel)
                .font(.system(size: 13, weight: .semibold))
                .shopInk(ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

private extension View {
    /// `ink` at `opacity`; with no `ink`, the inherited ink at `opacity`.
    @ViewBuilder
    func shopInk(_ ink: Color?, opacity: Double = 1) -> some View {
        if let ink {
            foregroundStyle(ink.opacity(opacity))
        } else {
            self.opacity(opacity)
        }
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
    /// The scene's one background: a frame packed with small roasted beans
    /// as an art backdrop behind this view, lightly frosted (blur 14, washes
    /// 0.25) so the beans still read clearly. The tone follows the mode: the
    /// washed beans are light enough for dark text in light mode and dark
    /// enough for light text in dark mode. Loaded at the file's full 5472 px
    /// width, so filling a phone's height from this 3:2 photo never upscales
    /// it. CC0, by Mark Daynes, from Wikimedia Commons.
    func shopBackdrop() -> some View {
        imArtBackdrop(
            url: commonsPhoto("Coffee beans (Unsplash).jpg", width: 5472),
            blur: 14,
            lightWash: 0.25,
            darkWash: 0.25
        )
    }
}
