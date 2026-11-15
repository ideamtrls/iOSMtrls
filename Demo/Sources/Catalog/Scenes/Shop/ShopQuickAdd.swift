import SwiftUI
import iOSMtrls

/// The quick-add overlay's two halves, which the scene brings into the
/// spotlight (`.imSpotlight`, on its card, low on the screen): the held
/// product's grid card, lifted and centered at a fixed width, and its tiles.
/// A coffee gets its three sizes, each adding one Whole bean bag; gear gets
/// `[Add to Bag, Details]`.
struct ShopQuickAddPreview: View {
    let product: ShopProduct

    /// The grid card the hold lifted. Its own card nests in the spotlight's
    /// card, frosted in this app, and draws nothing, so it comes up on the
    /// spotlight's frost.
    var body: some View {
        ShopProductCard(product: product)
            .frame(width: shopPreviewCardWidth)
            .accessibilityElement(children: .combine)
    }
}

/// The held product's tiles.
struct ShopQuickAddTiles: View {
    let product: ShopProduct
    let model: ShopModel

    var body: some View {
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
