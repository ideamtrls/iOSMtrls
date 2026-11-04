import SwiftUI
import iOSMtrls

/// The FAB's actions grid, the same wherever the scene stands: `[Search,
/// Bag]` over `[Shop, Orders, Exit]`. Search opens the Search sheet; Bag,
/// Shop and Orders swap the root view and pop to it. Nothing greys.
struct ShopMenu: View {
    let model: ShopModel
    /// Dismisses the whole scene; the root reads `\.dismiss` once.
    let onExit: () -> Void

    var body: some View {
        IMActionGrid {
            IMActionGridRow(
                IMActionGridButton(systemImage: "magnifyingglass", title: "Search") {
                    model.beginSearch()
                },
                IMActionGridButton(systemImage: "bag", title: "Bag", active: model.currentView == .bag) {
                    model.switchTo(.bag)
                }
            )
            IMActionGridRow(
                IMActionGridButton(systemImage: "storefront", title: "Shop", active: model.currentView == .shop) {
                    model.switchTo(.shop)
                },
                IMActionGridButton(systemImage: "shippingbox", title: "Orders", active: model.currentView == .orders) {
                    model.switchTo(.orders)
                },
                IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                    onExit()
                }
            )
        }
    }
}
