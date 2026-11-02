import SwiftUI
import iOSMtrls

/// The press-and-hold quick-add overlay, laid out like the Calendar day
/// peek: the held product's card, lifted and centered at a fixed width,
/// riding just above its tile row, which sits where the FAB menu's rows sit
/// (the `IMActionGrid` insets). A coffee gets its three sizes, each adding
/// one Whole bean bag; gear gets `[Add to Bag, Details]`. When large text
/// makes the card taller than the room above the row, it scrolls.
struct ShopQuickAddMenu: View {
    let product: ShopProduct
    let model: ShopModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: IMTheme.Spacing.xxl)
            VStack(spacing: IMTheme.Spacing.md) {
                ViewThatFits(in: .vertical) {
                    preview
                    ScrollView {
                        preview
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
                tiles
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.bottom, IMTheme.Spacing.xxl)
            // Ahead of the spacer, so the preview gets the whole height above
            // the row before the spacer takes what's left.
            .layoutPriority(1)
        }
    }

    /// The grid card the hold lifted, centered at its own height.
    private var preview: some View {
        ShopProductCard(product: product)
            .frame(width: shopPreviewCardWidth)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var tiles: some View {
        if product.isCoffee {
            IMActionGridRow(
                sizeTile(.small),
                sizeTile(.medium),
                sizeTile(.large)
            )
        } else {
            IMActionGridRow(
                IMActionGridButton(systemImage: "bag.badge.plus", title: "Add to Bag") {
                    model.quickAdd(product.id, size: nil)
                },
                IMActionGridButton(systemImage: "info.circle", title: "Details") {
                    model.showingQuickAdd = false
                    model.openProduct(product.id)
                }
            )
        }
    }

    /// "500 g", read as "Add 500 g, $41.00".
    private func sizeTile(_ size: ShopSize) -> some View {
        IMActionGridButton(
            systemImage: "bag.badge.plus",
            title: size.title,
            accessibilityLabel: "Add \(size.title), \(shopPrice(product.price(size)))"
        ) {
            model.quickAdd(product.id, size: size)
        }
    }
}
