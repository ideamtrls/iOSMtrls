import SwiftUI
import iOSMtrls

/// Shop — Ferry Line, a coffee roaster in Red Hook. One `@Observable`
/// `ShopModel` owns the catalog, the bag, the orders, navigation, and every
/// overlay. A `NavigationStack` on the model's `path` roots the Shop, Bag and
/// Orders views (swapped instantly from the FAB); a product and an order push
/// as `.imPanelChrome` panels, with the native back chip and edge swipe.
///
/// The Search and Checkout sheets, the toast, the loading overlay, the
/// quick-add overlay, and the `.imFloatingActions` hub attach on the stack,
/// so they cover the pushed panels and the FAB floats above them, fading out
/// of the way while any overlay, or its own menu, is up.
public struct ShopScene: View {
    @State private var model = ShopModel()
    @State private var fabOffset: CGSize = .zero
    /// Read once at the scene root, so the Exit tile dismisses the whole
    /// scene. A dismiss read inside a pushed panel would pop the panel.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        @Bindable var model = model

        NavigationStack(path: $model.path) {
            rootContent
                .navigationDestination(for: ShopRoute.self) { route in
                    destination(route)
                }
                // The root views carry their own page headers; pushed panels
                // hide the bar again through `imPanelChrome`.
                .toolbar(.hidden, for: .navigationBar)
        }
        // Headers and footers sit directly on the sharp beans, where secondary
        // text goes faint. The sheets keep the default.
        .imSectionTextForeground(IMTheme.Text.primary)
        .imSheet(isPresented: $model.searching, title: "Search", surface: .frosted) {
            ShopSearchSheet(model: model)
        }
        .imSheet(isPresented: $model.checkingOut, title: "Checkout", surface: .frosted) {
            ShopCheckoutSheet(model: model)
        }
        // Over the sheets, so a toast is never hidden behind them.
        .imToast(item: $model.toast)
        // Over the checkout it places.
        .imLoadingOverlay(isPresented: $model.placingOrder, message: "Placing order…")
        .imSpotlight(item: quickAddProduct) { product in
            ShopQuickAddPreview(product: product)
        } actions: { product in
            ShopQuickAddTiles(product: product, model: model)
        }
        .imFloatingActions(
            isPresented: $model.showingMenu,
            offset: $fabOffset,
            accessibilityLabel: "Actions"
        ) {
            ShopMenu(model: model, onExit: { dismiss() })
        }
        .task { await model.load() }
    }

    // MARK: - Stack root

    private var rootContent: some View {
        ZStack {
            ShopBackdrop()

            ShopHomeView(model: model)
                .imKeepsPlace(isShowing: model.currentView == .shop)
            ShopBagView(model: model)
                .imKeepsPlace(isShowing: model.currentView == .bag)
            ShopOrdersView(model: model)
                .imKeepsPlace(isShowing: model.currentView == .orders)
        }
    }

    // MARK: - Pushed panels

    /// The product and order panels; each applies its own chrome.
    @ViewBuilder
    private func destination(_ route: ShopRoute) -> some View {
        switch route {
        case .product(let id):
            ShopProductPanel(productID: id, model: model)
        case .order(let id):
            ShopOrderPanel(orderID: id, model: model)
        case .bag:
            ShopBagView(model: model, isPanel: true)
                .imPanelChrome(title: "Bag")
        }
    }

    /// The quick-add overlay is up while it shows; dismissing it closes it.
    private var quickAddProduct: Binding<ShopProduct?> {
        Binding(
            get: { model.showingQuickAdd ? model.quickAddProduct : nil },
            set: { if $0 == nil { model.showingQuickAdd = false } }
        )
    }
}

#Preview {
    ShopScene()
}
