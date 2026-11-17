import SwiftUI
import iOSMtrls

/// The Checkout sheet's content, under the sheet's "Checkout" title: where
/// it ships, how it ships, and what it costs, with Place Order in a bottom
/// bar. The ship-to and delivery are this sheet's own draft, seeded in init
/// (filled in with `-shopFillsCheckout YES`), so each presentation opens
/// fresh. A drag, a tap outside or escape asks before dropping a change.
/// The totals read the bag as Checkout opened, so they hold while the sheet
/// slides away after the order is placed.
struct ShopCheckoutSheet: View {
    private enum Field: Hashable {
        case name, street, city, zip
    }

    let model: ShopModel
    @State private var shipTo: ShopShipTo
    @State private var delivery: ShopDelivery = .standard
    @State private var focus: Field?
    /// The ship-to as the sheet opened; any other value is a change.
    private let openedWith: ShopShipTo

    init(model: ShopModel) {
        self.model = model
        let start: ShopShipTo = model.prefillsCheckout ? .sample : .empty
        _shipTo = State(initialValue: start)
        openedWith = start
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                shipToGroup
                deliveryGroup
                summaryGroup
            }
            // The gutter.
            .padding(IMTheme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaBar(edge: .bottom, spacing: 0) {
            IMFormActions {
                Button("Place Order") {
                    Task { await model.placeOrder(shipTo: shipTo, delivery: delivery) }
                }
                .disabled(!shipTo.isComplete)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
        .imDiscardGuard(shipTo != openedWith || delivery != .standard)
    }

    /// The four fields share one card, the Calendar Details recipe: the
    /// placeholders name them, and Return moves to the next.
    private var shipToGroup: some View {
        IMSection("Ship to", style: .rows, inset: false) {
            IMTextField(
                text: $shipTo.name,
                placeholder: "Full name",
                autocapitalization: .words,
                returnKey: .next
            ) {
                focus = .street
            }
            .imFocused($focus, equals: .name)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMTextField(
                text: $shipTo.street,
                placeholder: "Street address",
                autocapitalization: .words,
                returnKey: .next
            ) {
                focus = .city
            }
            .imFocused($focus, equals: .street)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMTextField(
                text: $shipTo.city,
                placeholder: "City and state",
                autocapitalization: .words,
                returnKey: .next
            ) {
                focus = .zip
            }
            .imFocused($focus, equals: .city)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMTextField(text: $shipTo.zip, placeholder: "ZIP code", keyboard: .numberPad)
                .imFocused($focus, equals: .zip)
        }
    }

    /// The control stands on the sheet under its header, with the method's
    /// promise under it in the section footer's style; no card around it.
    private var deliveryGroup: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader("Delivery")
            IMSegmentedControl(
                selection: $delivery,
                options: ShopDelivery.allCases.map { .init(label: $0.title, value: $0) }
            )
            Text(delivery.detail)
                .font(.footnote)
                .foregroundStyle(IMTheme.Text.secondary)
        }
    }

    private var summaryGroup: some View {
        IMSection("Summary", style: .rows, inset: false) {
            LabeledContent("Payment", value: "Card ending 4242")
                .labeledContentStyle(.imRow)
            ShopTotalsRows(
                subtotal: model.checkoutSubtotal,
                shipping: delivery.shipping(subtotal: model.checkoutSubtotal)
            )
        }
    }
}
