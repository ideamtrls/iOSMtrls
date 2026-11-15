import SwiftUI
import iOSMtrls

// MARK: - Catalog

/// What a product is: one of the three coffee kinds, or brewing gear.
enum ShopCategory: String, CaseIterable, Hashable {
    case espresso, filter, decaf, gear

    var title: String {
        switch self {
        case .espresso: "Espresso"
        case .filter: "Filter"
        case .decaf: "Decaf"
        case .gear: "Gear"
        }
    }
}

/// The Shop's category chips: everything, or one category.
enum ShopFilter: Hashable, CaseIterable, Identifiable {
    case all, espresso, filter, decaf, gear

    var id: Self { self }

    var title: String {
        switch self {
        case .all: "All"
        case .espresso: "Espresso"
        case .filter: "Filter"
        case .decaf: "Decaf"
        case .gear: "Gear"
        }
    }

    func includes(_ product: ShopProduct) -> Bool {
        switch self {
        case .all: true
        case .espresso: product.category == .espresso
        case .filter: product.category == .filter
        case .decaf: product.category == .decaf
        case .gear: product.category == .gear
        }
    }
}

/// A coffee's roast level.
enum ShopRoast: Hashable {
    case light, medium, dark

    /// "Light roast".
    var title: String {
        switch self {
        case .light: "Light roast"
        case .medium: "Medium roast"
        case .dark: "Dark roast"
        }
    }

    /// The level alone, the Roast detail's value: "Light".
    fileprivate var level: String {
        switch self {
        case .light: "Light"
        case .medium: "Medium"
        case .dark: "Dark"
        }
    }
}

/// A coffee bag's size. Prices follow from the 250 g bag.
enum ShopSize: CaseIterable, Identifiable, Hashable {
    case small, medium, large

    var id: Self { self }

    var title: String {
        switch self {
        case .small: "250\u{00A0}g"
        case .medium: "500\u{00A0}g"
        case .large: "1\u{00A0}kg"
        }
    }

    /// The bag's price in cents from the 250 g price `base`: the base, × 1.8,
    /// or × 3.3, rounded to whole dollars.
    func price(base: Int) -> Int {
        let factor: Double = switch self {
        case .small: 1
        case .medium: 1.8
        case .large: 3.3
        }
        return Int((Double(base) * factor / 100).rounded()) * 100
    }
}

/// How a coffee is ground.
enum ShopGrind: CaseIterable, Identifiable, Hashable {
    case wholeBean, espresso, filter

    var id: Self { self }

    var title: String {
        switch self {
        case .wholeBean: "Whole bean"
        case .espresso: "Espresso"
        case .filter: "Filter"
        }
    }
}

/// The steps a product page shows: a brewing guide for coffee, how to use a
/// piece of gear.
enum ShopGuide: Hashable {
    case pourOver, espresso, dripper, grinder, kettle

    var title: String {
        switch self {
        case .pourOver, .espresso: "Brewing guide"
        case .dripper, .grinder, .kettle: "How to use"
        }
    }

    var steps: [String] {
        switch self {
        case .pourOver:
            [
                "Grind 15\u{00A0}g medium-fine, like sea salt.",
                "Rinse the filter and warm the dripper with hot water.",
                "Pour 50\u{00A0}g of water just off the boil, then wait 30 seconds.",
                "Pour to 250\u{00A0}g in slow circles and finish by 3:00.",
            ]
        case .espresso:
            [
                "Dose 18\u{00A0}g, ground fine.",
                "Tamp level and firm.",
                "Pull 36\u{00A0}g in 27 to 30 seconds.",
                "Sour means grind finer; bitter means coarser.",
            ]
        case .dripper:
            [
                "Fold a #2 filter along its seams and seat it.",
                "Warm the dripper with hot water, then pour it out.",
                "Brew 15\u{00A0}g of coffee to 250\u{00A0}g of water.",
                "Rinse it by hand or run it through the dishwasher.",
            ]
        case .grinder:
            [
                "Close the dial all the way, then count clicks back.",
                "About 12 clicks for espresso, 24 for pour-over.",
                "Fill up to 30\u{00A0}g and grind in steady turns.",
                "Brush the burrs clean every few weeks.",
            ]
        case .kettle:
            [
                "Fill to the line inside, 0.9\u{00A0}L at most.",
                "Heat it on gas, electric or induction.",
                "Take it off at 94\u{00A0}°C on the lid's thermometer.",
                "Pour from the tip of the spout for a thin, steady stream.",
            ]
        }
    }
}

/// One labeled fact on a product page: "Origin" / "Guji, Ethiopia".
struct ShopDetail: Hashable {
    let label: String
    let value: String
}

/// A coffee or a piece of gear. Its label art is typographic: the label title
/// and footer in `ink` on `color`.
struct ShopProduct: Identifiable, Hashable {
    let id: String
    let name: String
    /// The big word on the label: "Ethiopia".
    let labelTitle: String
    /// The small line under it: "LIGHT ROAST", "CERAMIC".
    let labelFooter: String
    let category: ShopCategory
    /// `nil` for gear.
    let roast: ShopRoast?
    /// Origin / Process / Roast for coffee; the gear's own facts.
    let details: [ShopDetail]
    /// Tasting notes for coffee; the gear's features.
    let notes: [String]
    let guide: ShopGuide
    /// Cents: the 250 g bag, or the gear's price.
    let basePrice: Int
    let color: Color
    let ink: Color

    var isCoffee: Bool { category != .gear }

    /// The price in cents of one `size` bag (the 250 g bag when `nil`); gear
    /// ignores the size.
    func price(_ size: ShopSize?) -> Int {
        guard isCoffee else { return basePrice }
        return (size ?? .small).price(base: basePrice)
    }

    /// "From $21.00" for coffee, "$95.00" for gear.
    var priceLabel: String {
        isCoffee ? "From \(shopPrice(basePrice))" : shopPrice(basePrice)
    }
}

/// A "This week" carousel page. `id` is the product's id.
struct ShopFeature: Identifiable, Hashable {
    let id: String
    let kicker: String
    let blurb: String
}

// MARK: - Bag and orders

/// One line of the bag or an order: a product in one size and grind (both
/// `nil` for gear), at the unit price it was added at.
struct ShopLine: Identifiable, Hashable {
    let id: UUID
    let productID: String
    let size: ShopSize?
    let grind: ShopGrind?
    var quantity: Int
    /// Cents.
    let unitPrice: Int

    var total: Int { unitPrice * quantity }

    /// "500 g · Whole bean"; "" for gear.
    var detail: String {
        [size?.title, grind?.title].compactMap(\.self).joined(separator: " · ")
    }
}

/// How an order ships.
enum ShopDelivery: CaseIterable, Identifiable, Hashable {
    case standard, express

    var id: Self { self }

    var title: String {
        switch self {
        case .standard: "Standard"
        case .express: "Express"
        }
    }

    var detail: String {
        switch self {
        case .standard: "Arrives in 3–5 days. Free over $50."
        case .express: "Arrives in 1–2 days."
        }
    }

    /// Cents. Standard is free from a $50 subtotal; Express is always $15.
    func shipping(subtotal: Int) -> Int {
        switch self {
        case .standard: subtotal < 5000 ? 600 : 0
        case .express: 1500
        }
    }
}

/// Where an order goes.
struct ShopShipTo: Hashable {
    var name: String
    var street: String
    var city: String
    var zip: String

    /// All four fields are filled in.
    var isComplete: Bool {
        [name, street, city, zip].allSatisfy {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    /// "214 Van Brunt St, Brooklyn, NY 11231".
    var summary: String { "\(street), \(city) \(zip)" }

    static let empty = ShopShipTo(name: "", street: "", city: "", zip: "")
    static let sample = ShopShipTo(
        name: "Ada Lovelace",
        street: "214 Van Brunt St",
        city: "Brooklyn, NY",
        zip: "11231"
    )
}

/// Where an order stands, in order.
enum ShopOrderStatus: Int, CaseIterable, Comparable, Hashable {
    case ordered, roasted, shipped, delivered

    var title: String {
        switch self {
        case .ordered: "Ordered"
        case .roasted: "Roasted"
        case .shipped: "Shipped"
        case .delivered: "Delivered"
        }
    }

    var tint: IMTagTint {
        switch self {
        case .ordered: .neutral
        case .roasted: .warning
        case .shipped: .info
        case .delivered: .success
        }
    }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// One step of an order's tracking timeline.
struct ShopOrderStep: Identifiable, Hashable {
    let status: ShopOrderStatus
    let date: Date
    let isDone: Bool

    var id: ShopOrderStatus { status }

    /// "Thu, Oct 29, 3:15 PM" once done; "Expected Tue, Nov 3" before.
    var subtitle: String {
        if isDone {
            date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute())
        } else {
            "Expected " + date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        }
    }
}

/// A placed order.
struct ShopOrder: Identifiable, Hashable {
    let id: UUID
    let number: Int
    let placed: Date
    let lines: [ShopLine]
    let delivery: ShopDelivery
    let shipTo: ShopShipTo

    var subtotal: Int { lines.reduce(0) { $0 + $1.total } }
    var shipping: Int { delivery.shipping(subtotal: subtotal) }
    var total: Int { subtotal + shipping }
    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }

    /// The four steps, dated from `placed`: roasted the next day at 7:30 AM,
    /// shipped two days after at 3:15 PM, delivered five days after at
    /// 1:20 PM (Standard) or three days after at 11:05 AM (Express). A step
    /// is done once its date has passed `now`.
    func steps(now: Date) -> [ShopOrderStep] {
        let delivered: Date = switch delivery {
        case .standard: shopDate(daysAfter: 5, hour: 13, minute: 20, from: placed)
        case .express: shopDate(daysAfter: 3, hour: 11, minute: 5, from: placed)
        }
        let dates: [(ShopOrderStatus, Date)] = [
            (.ordered, placed),
            (.roasted, shopDate(daysAfter: 1, hour: 7, minute: 30, from: placed)),
            (.shipped, shopDate(daysAfter: 2, hour: 15, minute: 15, from: placed)),
            (.delivered, delivered),
        ]
        return dates.map { ShopOrderStep(status: $0.0, date: $0.1, isDone: $0.1 <= now) }
    }

    /// The last done step.
    func status(now: Date) -> ShopOrderStatus {
        steps(now: now).last(where: \.isDone)?.status ?? .ordered
    }
}

/// `days` after `date`, at `hour`:`minute`.
private func shopDate(daysAfter days: Int, hour: Int, minute: Int, from date: Date) -> Date {
    let calendar = Calendar.current
    let day = calendar.date(byAdding: .day, value: days, to: date) ?? date
    return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
}

// MARK: - Samples

/// Ferry Line's catalog, its featured picks, and three past orders dated
/// relative to `now`.
struct ShopSamples {
    let products: [ShopProduct]
    let featured: [ShopFeature]
    let orders: [ShopOrder]

    static func make(now: Date = .now) -> ShopSamples {
        let products = shopProducts
        let byID = Dictionary(products.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        func line(_ id: String, _ size: ShopSize?, _ grind: ShopGrind?, _ quantity: Int) -> ShopLine {
            ShopLine(
                id: UUID(),
                productID: id,
                size: size,
                grind: grind,
                quantity: quantity,
                unitPrice: byID[id]?.price(size) ?? 0
            )
        }

        func order(
            _ number: Int,
            daysAgo: Int,
            hour: Int,
            minute: Int,
            _ delivery: ShopDelivery,
            _ lines: [ShopLine]
        ) -> ShopOrder {
            ShopOrder(
                id: UUID(),
                number: number,
                placed: shopDate(daysAfter: -daysAgo, hour: hour, minute: minute, from: now),
                lines: lines,
                delivery: delivery,
                shipTo: .sample
            )
        }

        return ShopSamples(
            products: products,
            featured: [
                ShopFeature(
                    id: "kanzu",
                    kicker: "Roaster's pick",
                    blurb: "A light natural from Nyamasheke: hibiscus, raspberry and honey."
                ),
                ShopFeature(
                    id: "gatomboya",
                    kicker: "Just landed",
                    blurb: "This year's Nyeri harvest: blackcurrant and grapefruit."
                ),
                ShopFeature(
                    id: "night-ferry",
                    kicker: "House espresso",
                    blurb: "Dark chocolate and molasses, made for milk."
                ),
                ShopFeature(
                    id: "grinder",
                    kicker: "Back in stock",
                    blurb: "Steel burrs and 40 clicks, from espresso to French press."
                ),
            ],
            orders: [
                order(1043, daysAgo: 3, hour: 20, minute: 12, .standard, [
                    line("night-ferry", .large, .wholeBean, 1),
                    line("dripper", nil, nil, 1),
                ]),
                order(1041, daysAgo: 9, hour: 9, minute: 40, .express, [
                    line("hambela", .small, .filter, 2),
                ]),
                order(1038, daysAgo: 23, hour: 18, minute: 5, .standard, [
                    line("gatomboya", .medium, .wholeBean, 1),
                    line("decaf-mexico", .small, .espresso, 1),
                ]),
            ]
        )
    }
}

/// Each coffee's bag photo: product id → Wikimedia Commons file name (the
/// file's page there credits its author and license). Gear has none and
/// keeps its typographic label.
private let shopBagPhotos: [String: String] = [
    "hambela": "Union Hand-Roasted Coffee - Coffee Bag.jpg",
    "gatomboya": "Vava Coffee Bags.jpg",
    "night-ferry": "Coffeebag(black)-250g.jpg",
    "huila": "CXLT Coffee.jpg",
    "harbor-light": "Intelligentsia (2626669655).jpg",
    "kanzu": "Beautiful coffee packaging at Redemption Roasters (34922221994).jpg",
    "cerrado": "Rondo Kaffeepackung.jpg",
    "atitlan": "Try-Me Coffee New Orleans - 1 pound of Guatemala Antigua freshly roasted.jpg",
    "decaf-colombia": "Counter Culture Coffee Bag.jpg",
    "decaf-mexico": "Kaffee Hag Dose.jpg",
]

extension ShopProduct {
    /// The bag photo at least `width` px wide, or `nil` for gear.
    func photoURL(width: Int) -> URL? {
        shopBagPhotos[id].flatMap { commonsPhoto($0, width: width) }
    }
}

/// The catalog, in grid order: ten coffees, then three pieces of gear.
private let shopProducts: [ShopProduct] = [
    coffee("hambela", "Ethiopia Hambela", label: "Ethiopia", .filter,
           origin: "Guji, Ethiopia", process: "Washed", roast: .light,
           notes: ["Jasmine", "Peach", "Black tea"], dollars: 21,
           color: 0xF2A65A, ink: shopInkDark, guide: .pourOver),
    coffee("gatomboya", "Kenya Gatomboya", label: "Kenya", .filter,
           origin: "Nyeri, Kenya", process: "Washed", roast: .light,
           notes: ["Blackcurrant", "Grapefruit", "Cane sugar"], dollars: 23,
           color: 0xA23B4C, ink: shopInkLight, guide: .pourOver),
    coffee("night-ferry", "Night Ferry", label: "Night Ferry", .espresso,
           origin: "Brazil and Colombia", process: "Natural and washed", roast: .dark,
           notes: ["Dark chocolate", "Hazelnut", "Molasses"], dollars: 18,
           color: 0x1E2A44, ink: shopInkLight, guide: .espresso),
    coffee("huila", "Colombia Huila", label: "Colombia", .filter,
           origin: "Huila, Colombia", process: "Washed", roast: .medium,
           notes: ["Red apple", "Caramel", "Cocoa"], dollars: 19,
           color: 0x3F7A57, ink: shopInkLight, guide: .pourOver),
    coffee("harbor-light", "Harbor Light", label: "Harbor Light", .espresso,
           origin: "Brazil and Ethiopia", process: "Natural", roast: .medium,
           notes: ["Cocoa", "Cherry", "Toffee"], dollars: 19,
           color: 0xB5552B, ink: shopInkLight, guide: .espresso),
    coffee("kanzu", "Rwanda Kanzu", label: "Rwanda", .filter,
           origin: "Nyamasheke, Rwanda", process: "Natural", roast: .light,
           notes: ["Hibiscus", "Raspberry", "Honey"], dollars: 22,
           color: 0xE8A0AE, ink: shopInkDark, guide: .pourOver),
    coffee("cerrado", "Brazil Cerrado", label: "Brazil", .espresso,
           origin: "Cerrado Mineiro, Brazil", process: "Natural", roast: .medium,
           notes: ["Peanut", "Milk chocolate", "Brown sugar"], dollars: 17,
           color: 0xC9A27E, ink: shopInkDark, guide: .espresso),
    coffee("atitlan", "Guatemala Atitlán", label: "Guatemala", .filter,
           origin: "Sololá, Guatemala", process: "Washed", roast: .medium,
           notes: ["Milk chocolate", "Almond", "Orange"], dollars: 19,
           color: 0xE3B341, ink: shopInkDark, guide: .pourOver),
    coffee("decaf-colombia", "Decaf Colombia", label: "Colombia", .decaf,
           origin: "Tolima, Colombia", process: "Sugarcane decaf", roast: .medium,
           notes: ["Plum", "Brown sugar", "Cocoa"], dollars: 19,
           color: 0x8E86C9, ink: shopInkDark, guide: .pourOver),
    coffee("decaf-mexico", "Decaf Mexico", label: "Mexico", .decaf,
           origin: "Chiapas, Mexico", process: "Mountain water decaf", roast: .dark,
           notes: ["Baker's chocolate", "Walnut", "Raisin"], dollars: 18,
           color: 0x8DA38A, ink: shopInkDark, guide: .espresso),
    gear("dripper", "Ceramic Dripper", label: "Dripper", footer: "CERAMIC",
         details: [("Material", "Ceramic"), ("Brews", "1–2 cups")],
         notes: ["Pour-over", "Fits #2 filters", "Dishwasher safe"], dollars: 28,
         color: 0xEFE6D8, ink: shopInkDark, guide: .dripper),
    gear("grinder", "Hand Grinder", label: "Grinder", footer: "STEEL BURRS",
         details: [("Burrs", "Stainless steel"), ("Holds", "30\u{00A0}g")],
         notes: ["Steel burrs", "40 settings", "Travels well"], dollars: 95,
         color: 0x3A3A3C, ink: shopInkLight, guide: .grinder),
    gear("kettle", "Gooseneck Kettle", label: "Kettle", footer: "0.9\u{00A0}L",
         details: [("Capacity", "0.9\u{00A0}L"), ("Heats on", "Gas, electric, induction")],
         notes: ["Stovetop", "Thermometer lid", "0.9\u{00A0}L"], dollars: 65,
         color: 0xB4703C, ink: shopInkLight, guide: .kettle),
]

/// Label ink on light colors.
private let shopInkDark = Color(hex: 0x1C1A17)
/// Label ink on dark colors.
private let shopInkLight = Color(hex: 0xFFF8EE)

/// A coffee: details Origin / Process / Roast, the roast on the label's
/// footer ("DECAF · MEDIUM ROAST" for a decaf), priced by its 250 g bag.
private func coffee(
    _ id: String,
    _ name: String,
    label: String,
    _ category: ShopCategory,
    origin: String,
    process: String,
    roast: ShopRoast,
    notes: [String],
    dollars: Int,
    color: UInt32,
    ink: Color,
    guide: ShopGuide
) -> ShopProduct {
    let roastLine = roast.title.uppercased()
    return ShopProduct(
        id: id,
        name: name,
        labelTitle: label,
        labelFooter: category == .decaf ? "DECAF · \(roastLine)" : roastLine,
        category: category,
        roast: roast,
        details: [
            ShopDetail(label: "Origin", value: origin),
            ShopDetail(label: "Process", value: process),
            ShopDetail(label: "Roast", value: roast.level),
        ],
        notes: notes,
        guide: guide,
        basePrice: dollars * 100,
        color: Color(hex: color),
        ink: ink
    )
}

/// A piece of gear: no roast and no sizes.
private func gear(
    _ id: String,
    _ name: String,
    label: String,
    footer: String,
    details: [(String, String)],
    notes: [String],
    dollars: Int,
    color: UInt32,
    ink: Color,
    guide: ShopGuide
) -> ShopProduct {
    ShopProduct(
        id: id,
        name: name,
        labelTitle: label,
        labelFooter: footer,
        category: .gear,
        roast: nil,
        details: details.map { ShopDetail(label: $0.0, value: $0.1) },
        notes: notes,
        guide: guide,
        basePrice: dollars * 100,
        color: Color(hex: color),
        ink: ink
    )
}

private extension Color {
    /// An sRGB color from `0xRRGGBB`.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// MARK: - Labels

/// Cents as dollars: "$21.00".
func shopPrice(_ cents: Int) -> String {
    (Decimal(cents) / 100).formatted(.currency(code: "USD").locale(Locale(identifier: "en_US")))
}

/// "1 item" / "3 items".
func shopCount(_ items: Int) -> String {
    items == 1 ? "1 item" : "\(items) items"
}
