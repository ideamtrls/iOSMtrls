import SwiftUI
import Observation
import iOSMtrls

// MARK: - Scene types

/// The three root views, swapped instantly from the FAB.
enum ShopView: Hashable {
    case shop, bag, orders
}

/// The panels the scene pushes, by id.
enum ShopRoute: Hashable {
    case product(String)
    case order(UUID)
    /// The bag as a panel, pushed by the shop's bag button so Back returns
    /// to the shop.
    case bag
}

// MARK: - Model

/// The whole Shop scene: the catalog, the bag, the orders, navigation, and
/// every overlay. Each surface reads it; every action a FAB tile or the
/// quick-add overlay calls closes its menu or overlay first.
@MainActor
@Observable
final class ShopModel {
    let products: [ShopProduct]
    let featured: [ShopFeature]
    /// `-shopFillsCheckout YES`: the checkout opens already filled in.
    let prefillsCheckout: Bool

    /// Newest first.
    private(set) var orders: [ShopOrder]
    private(set) var bag: [ShopLine] = []
    private(set) var isLoading = true

    var currentView: ShopView = .shop
    /// The showing view's panels. Each view keeps its own, so it comes back
    /// as it was left.
    var path: [ShopRoute] {
        get { paths[currentView, default: []] }
        set { paths[currentView] = newValue }
    }
    private var paths: [ShopView: [ShopRoute]] = [:]
    var filter: ShopFilter = .all
    var featuredIndex = 0

    var showingMenu = false
    var showingQuickAdd = false
    /// The product the quick-add overlay shows. Nothing clears it, so the
    /// overlay keeps its card while it fades.
    private(set) var quickAddID: String?

    var searching = false
    var searchQuery = ""

    var checkingOut = false
    /// The bag as Checkout opened. Nothing clears it, so the sheet keeps its
    /// summary while it slides away.
    private(set) var checkoutLines: [ShopLine] = []
    var placingOrder = false

    var toast: IMToast.Item?

    init() {
        let samples = ShopSamples.make()
        products = samples.products
        featured = samples.featured
        orders = samples.orders
        prefillsCheckout = LaunchOptions.shopFillsCheckout
        assert(
            Set(products.map(\.id)).count == products.count,
            "Shop product ids must be unique"
        )
    }

    // MARK: Lookups

    func product(_ id: String) -> ShopProduct? {
        products.first { $0.id == id }
    }

    func order(_ id: UUID) -> ShopOrder? {
        orders.first { $0.id == id }
    }

    /// The filter applied, in catalog order.
    var shownProducts: [ShopProduct] {
        products.filter(filter.includes)
    }

    /// The quantities summed.
    var bagCount: Int {
        bag.reduce(0) { $0 + $1.quantity }
    }

    var bagSubtotal: Int {
        bag.reduce(0) { $0 + $1.total }
    }

    var checkoutSubtotal: Int {
        checkoutLines.reduce(0) { $0 + $1.total }
    }

    var quickAddProduct: ShopProduct? {
        quickAddID.flatMap(product)
    }

    /// Every product while the query is blank; otherwise the products whose
    /// name, label, detail values, notes or category title contain it, in
    /// catalog order.
    var searchResults: [ShopProduct] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return products }
        return products.filter { product in
            let fields = [product.name, product.labelTitle, product.category.title]
                + product.details.map(\.value)
                + product.notes
            return fields.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    var inProgressOrders: [ShopOrder] {
        let now = Date.now
        return orders.filter { $0.status(now: now) != .delivered }
    }

    var deliveredOrders: [ShopOrder] {
        let now = Date.now
        return orders.filter { $0.status(now: now) == .delivered }
    }

    // MARK: Loading

    /// The shop lands after a beat, once.
    func load() async {
        guard isLoading else { return }
        do {
            try await Task.sleep(for: .seconds(1.0))
        } catch {
            return
        }
        isLoading = false
    }

    // MARK: Navigation

    /// Closes the menu, which fades over the swapped root, then swaps the
    /// root instantly. Each view keeps its own panels.
    func switchTo(_ view: ShopView) {
        showingMenu = false
        imInstantSwitch {
            currentView = view
        }
    }

    func openProduct(_ id: String) {
        path.append(.product(id))
    }

    func openOrder(_ id: UUID) {
        path.append(.order(id))
    }

    /// The shop's bag button: pushes the bag as a panel over the shop, so
    /// Back returns to where it was pressed. The remote's Bag tile switches
    /// the root instead.
    func openBagPanel() {
        path.append(.bag)
    }

    // MARK: Bag

    /// Adds `quantity` of a product, merging into the line with the same
    /// product, size and grind (up to 99), and toasts what went in.
    func add(_ productID: String, size: ShopSize?, grind: ShopGrind?, quantity: Int) {
        guard let product = product(productID) else { return }
        // Gear has no size or grind.
        let size = product.isCoffee ? size : nil
        let grind = product.isCoffee ? grind : nil

        if let index = bag.firstIndex(where: {
            $0.productID == productID && $0.size == size && $0.grind == grind
        }) {
            bag[index].quantity = min(bag[index].quantity + quantity, 99)
        } else {
            bag.append(ShopLine(
                id: UUID(),
                productID: productID,
                size: size,
                grind: grind,
                quantity: min(quantity, 99),
                unitPrice: product.price(size)
            ))
        }

        var text = "Added \(product.name)"
        if let size { text += ", \(size.title)" }
        if quantity > 1 { text += " × \(quantity)" }
        toast = IMToast.Item(text: text, systemImage: "bag.fill")
    }

    /// Opens the quick-add overlay on a product.
    func showQuickAdd(_ productID: String) {
        quickAddID = productID
        showingQuickAdd = true
    }

    /// Closes the quick-add overlay and adds one bag: Whole bean for coffee,
    /// no grind for gear.
    func quickAdd(_ productID: String, size: ShopSize?) {
        showingQuickAdd = false
        let isCoffee = product(productID)?.isCoffee ?? false
        add(productID, size: size, grind: isCoffee ? .wholeBean : nil, quantity: 1)
    }

    func setQuantity(_ lineID: UUID, to quantity: Int) {
        guard let index = bag.firstIndex(where: { $0.id == lineID }) else { return }
        bag[index].quantity = min(max(quantity, 1), 99)
    }

    func remove(_ lineID: UUID) {
        bag.removeAll { $0.id == lineID }
    }

    // MARK: Search

    func beginSearch() {
        showingMenu = false
        searchQuery = ""
        searching = true
    }

    func openSearchResult(_ productID: String) {
        searching = false
        path = [.product(productID)]
    }

    // MARK: Checkout

    func beginCheckout() {
        checkoutLines = bag
        checkingOut = true
    }

    /// Places the order Checkout holds: a beat under "Placing order…", then
    /// the new order goes first, the bag empties, the sheet closes, a toast
    /// confirms, and the order opens on Orders.
    func placeOrder(shipTo: ShopShipTo, delivery: ShopDelivery) async {
        guard !placingOrder else { return }
        placingOrder = true
        do {
            try await Task.sleep(for: .seconds(1.5))
        } catch {
            placingOrder = false
            return
        }

        let order = ShopOrder(
            id: UUID(),
            number: (orders.map(\.number).max() ?? 1043) + 1,
            placed: .now,
            lines: checkoutLines,
            delivery: delivery,
            shipTo: shipTo.trimmed
        )
        orders.insert(order, at: 0)
        bag = []
        placingOrder = false
        checkingOut = false
        toast = IMToast.Item(text: "Order #\(order.number) placed", systemImage: "checkmark.circle.fill")
        imInstantSwitch {
            // The bag the order came from is empty now: close its panel, so
            // the shop opens on its home again.
            if path.last == .bag { path.removeLast() }
            currentView = .orders
            path = [.order(order.id)]
        }
    }
}

private extension ShopShipTo {
    /// Every field without its surrounding whitespace.
    var trimmed: ShopShipTo {
        func trim(_ value: String) -> String {
            value.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return ShopShipTo(name: trim(name), street: trim(street), city: trim(city), zip: trim(zip))
    }
}
