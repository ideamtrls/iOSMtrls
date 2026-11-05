import SwiftUI
import iOSMtrls

/// The Shop root: the roaster's name beside the bag button, the "This week"
/// carousel, the category chips, then a two-column grid of product cards.
/// A tap on a card or a page opens the product; a press and hold on a card
/// opens the quick-add overlay. While the shop loads, everything under the
/// header row is this same layout shimmering and inert, so nothing moves
/// when it lands.
struct ShopHomeView: View {
    @Bindable var model: ShopModel

    private let columns = [
        GridItem(.flexible(), spacing: IMTheme.Spacing.md),
        GridItem(.flexible(), spacing: IMTheme.Spacing.md),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                header
                    .padding(.horizontal, IMTheme.Spacing.lg)

                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    thisWeek

                    // Redacted text measures at other widths, which would
                    // shift the chips when the shop lands, so they keep their
                    // titles (still inert and shimmering).
                    IMChipGroup(ShopFilter.allCases, id: \.self, label: \.title, selection: $model.filter)
                        .unredacted()
                        .padding(.horizontal, IMTheme.Spacing.lg)

                    grid
                        .padding(.horizontal, IMTheme.Spacing.lg)
                }
                .shopLoading(model.isLoading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, shopFabClearance)
        }
        .imStatusBarEdge()
    }

    // MARK: - Header

    /// The roaster's name, the light/dark switch, and the bag button, its
    /// badge counting what's in the bag. Live while the shop loads.
    private var header: some View {
        HStack {
            IMPageHeader("Ferry Line")
            Spacer()
            SceneAppearanceButton()
            IMIconButton(
                systemImage: "bag",
                badge: .count(model.bagCount),
                badgeTint: IMTheme.destructive,
                accessibilityLabel: "Bag"
            ) {
                model.switchTo(.bag)
            }
            .accessibilityValue(model.bagCount == 0 ? "Empty" : shopCount(model.bagCount))
        }
    }

    // MARK: - This week

    /// The featured picks: full-bleed pages (the carousel insets its own),
    /// each opening its product, over the page dots.
    private var thisWeek: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMSectionHeader("This week")
                .padding(.horizontal, IMTheme.Spacing.lg)

            IMCarousel(model.featured, currentIndex: $model.featuredIndex) { feature in
                if let product = model.product(feature.id) {
                    Button {
                        model.openProduct(feature.id)
                    } label: {
                        ShopLabelArt(
                            product: product,
                            style: .banner(kicker: feature.kicker, blurb: feature.blurb)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(feature.kicker), \(product.name), \(product.priceLabel)")
                }
            }
            .frame(height: shopFeatureHeight)

            IMPageIndicator(count: model.featured.count, currentIndex: model.featuredIndex)
                .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Grid

    private var grid: some View {
        LazyVGrid(columns: columns, spacing: IMTheme.Spacing.md) {
            ForEach(model.shownProducts) { product in
                Button {
                    model.openProduct(product.id)
                } label: {
                    ShopProductCard(product: product)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(product.name), \(product.priceLabel)")
                .shopQuickAdd(product, model: model)
            }
        }
    }
}

// MARK: - Product card

/// A grid card: the product's square label over its name (two lines
/// reserved, so the cards in a row match) and its price label, in a card.
/// Not interactive itself; the grid cell and the quick-add preview hold it.
struct ShopProductCard: View {
    let product: ShopProduct

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            ShopLabelArt(product: product, style: .tile)
            Text(product.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .lineLimit(2, reservesSpace: true)
            Text(product.priceLabel)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .padding(IMTheme.Spacing.sm)
        .imCard(fill: .frosted)
    }
}

// MARK: - Press and hold

private extension View {
    /// Press and hold opens the quick-add overlay on `product`, with a light
    /// tap of haptics, and cancels the tap underneath. VoiceOver gets the
    /// overlay's adds directly: the three sizes for coffee, Add to Bag for
    /// gear.
    func shopQuickAdd(_ product: ShopProduct, model: ShopModel) -> some View {
        modifier(ShopQuickAddModifier(product: product, model: model))
    }

    /// The home's loading look: this same view, redacted, shimmering, and
    /// inert. It switches once, when the shop lands.
    @ViewBuilder
    func shopLoading(_ isLoading: Bool) -> some View {
        if isLoading {
            redacted(reason: .placeholder)
                .imShimmer()
                .disabled(true)
        } else {
            self
        }
    }
}

private struct ShopQuickAddModifier: ViewModifier {
    let product: ShopProduct
    let model: ShopModel
    /// Bumped on every hold, to fire the haptic.
    @State private var holds = 0

    func body(content: Content) -> some View {
        content
            // Ahead of the button's tap: a hold opens the overlay and cancels
            // the tap; a tap ends the hold early and opens the product.
            .highPriorityGesture(
                LongPressGesture().onEnded { _ in
                    holds += 1
                    model.showQuickAdd(product.id)
                }
            )
            .sensoryFeedback(.impact(weight: .light), trigger: holds)
            // SwiftUI lists these actions last-first, so the sizes are
            // written largest first for VoiceOver to offer 250 g first.
            .accessibilityActions {
                if product.isCoffee {
                    ForEach(ShopSize.allCases.reversed()) { size in
                        Button("Add \(size.title)") {
                            model.quickAdd(product.id, size: size)
                        }
                    }
                } else {
                    Button("Add to Bag") {
                        model.quickAdd(product.id, size: nil)
                    }
                }
            }
    }
}
