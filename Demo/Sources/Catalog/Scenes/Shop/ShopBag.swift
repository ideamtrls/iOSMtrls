import SwiftUI
import iOSMtrls

/// The bag: a row per line (swipe to remove, step the quantity), the
/// Standard-shipping summary, and Checkout. An empty bag shows an empty state
/// whose Browse goes back to the shop. As the root view (the FAB's Bag tile)
/// it carries the page header; as a panel (`isPanel`, pushed by the shop's
/// bag button) the panel chrome titles it, Back returns to the shop, Browse
/// pops back there, and it brings the scene's backdrop.
struct ShopBagView: View {
    let model: ShopModel
    var isPanel = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                if !isPanel {
                    IMPageHeader("Bag")
                }
                if model.bag.isEmpty {
                    IMEmptyState(
                        "Your bag is empty",
                        systemImage: "bag",
                        description: "Coffee and gear you add show up here.",
                        action: .init(title: "Browse") {
                            if isPanel { model.path.removeLast() } else { model.switchTo(.shop) }
                        }
                    )
                    .frame(maxWidth: .infinity)
                } else {
                    IMSection("Items", style: .rows, fill: .frosted, inset: false) {
                        ForEach(model.bag) { line in
                            IMSwipeableRow(actions: [
                                IMSwipeAction("Remove", systemImage: "trash", role: .destructive) {
                                    model.remove(line.id)
                                },
                            ]) {
                                BagLineRow(line: line, model: model)
                            }
                        }
                    }
                    IMSection(
                        "Summary",
                        footer: "Standard shipping is free over $50.",
                        style: .rows,
                        fill: .frosted, inset: false
                    ) {
                        ShopTotalsRows(
                            subtotal: model.bagSubtotal,
                            shipping: ShopDelivery.standard.shipping(subtotal: model.bagSubtotal)
                        )
                    }
                    Button("Checkout") { model.beginCheckout() }
                        .buttonStyle(.imPrimary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, isPanel ? IMTheme.Spacing.md : IMTheme.Spacing.lg)
            .padding(.bottom, shopFabClearance)
        }
        .modifier(BagSurface(isPanel: isPanel))
    }
}

/// A root view softens what scrolls under the status bar; a panel lets its
/// bar do that and brings the backdrop the root content would have given it.
private struct BagSurface: ViewModifier {
    let isPanel: Bool

    func body(content: Content) -> some View {
        if isPanel {
            // The panel chrome is transparent, so the beans run up behind the
            // bar.
            content.background { ShopBackdrop() }
        } else {
            content.imStatusBarEdge()
        }
    }
}

/// One bag line: the label thumb beside the name over "500 g · Whole bean"
/// and "Qty 2 · $82.00" (gear: the count line alone), with the quantity
/// stepper trailing. The stepper shows no value, so the count line spells it
/// out. The stepper carries the line's whole name, so the label is hidden
/// and VoiceOver reads the row once.
private struct BagLineRow: View {
    let line: ShopLine
    let model: ShopModel

    var body: some View {
        if let product = model.product(line.productID) {
            IMStepper(
                value: Binding(
                    get: { line.quantity },
                    set: { model.setQuantity(line.id, to: $0) }
                ),
                in: 1...99,
                accessibilityLabel: spokenName(product)
            ) {
                HStack(spacing: IMTheme.Spacing.md) {
                    ShopLabelArt(product: product, style: .thumb)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(product.name)
                            .lineLimit(2)
                        Group {
                            if !line.detail.isEmpty {
                                Text(line.detail)
                            }
                            Text("Qty \(line.quantity) · \(shopPrice(line.total))")
                        }
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
                .accessibilityHidden(true)
            }
        }
    }

    /// "Kenya Gatomboya, 500 g, Whole bean, $82.00"; "Hand Grinder, $95.00".
    private func spokenName(_ product: ShopProduct) -> String {
        ([product.name, line.size?.title, line.grind?.title].compactMap(\.self) + [shopPrice(line.total)])
            .joined(separator: ", ")
    }
}
