import SwiftUI
import iOSMtrls

/// The Orders root: the orders in progress, then the delivered ones, each
/// group shown only when it holds orders. A row pushes the order's panel.
struct ShopOrdersView: View {
    let model: ShopModel

    var body: some View {
        let inProgress = model.inProgressOrders
        let delivered = model.deliveredOrders

        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Orders")
                if !inProgress.isEmpty {
                    IMSection("In progress", style: .rows, fill: .frosted, inset: false) {
                        ForEach(inProgress) { order in
                            row(order)
                        }
                    }
                }
                if !delivered.isEmpty {
                    IMSection("Delivered", style: .rows, fill: .frosted, inset: false) {
                        ForEach(delivered) { order in
                            row(order)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, shopFabClearance)
        }
        .imStatusBarEdge()
    }

    /// "Order #1043" over "Oct 29 · 2 items · $87.00", the first line's
    /// label leading and the status tag trailing.
    private func row(_ order: ShopOrder) -> some View {
        let status = order.status(now: .now)
        return Button {
            model.openOrder(order.id)
        } label: {
            IMListRow(
                title: "Order #\(order.number)",
                subtitle: "\(order.shortDate) · \(shopCount(order.itemCount)) · \(shopPrice(order.total))",
                showsChevron: true,
                leading: {
                    if let product = order.lines.first.flatMap({ model.product($0.productID) }) {
                        ShopLabelArt(product: product, style: .thumb)
                    }
                },
                trailing: { IMTag(status.title, tint: status.tint) }
            )
        }
        .buttonStyle(.plain)
    }
}

/// An order's panel, titled with its number: when it was placed and where it
/// stands, the tracking timeline, the items, the delivery, and the totals.
/// Draws nothing for an unknown id. The chrome is transparent, so the panel
/// brings its own page fill, and the bar softens what scrolls under it (no
/// status-bar edge).
struct ShopOrderPanel: View {
    let orderID: UUID
    let model: ShopModel

    var body: some View {
        if let order = model.order(orderID) {
            let now = Date.now
            let status = order.status(now: now)

            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    HStack {
                        Text("Placed \(order.longDate)")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                        Spacer()
                        IMTag(status.title, tint: status.tint)
                    }

                    IMSection("Tracking", fill: .frosted, inset: false) {
                        IMTimeline(order.steps(now: now), id: \.status, marker: { step in
                            IMTimelineDot(tint: step.isDone ? IMTheme.Semantic.success : IMTheme.selectionRing)
                        }) { step in
                            IMTimelineLabel(title: step.status.title, subtitle: step.subtitle)
                        }
                    }

                    IMSection("Items", style: .rows, fill: .frosted, inset: false) {
                        ForEach(order.lines) { line in
                            itemRow(line)
                        }
                    }

                    IMSection("Delivery", style: .rows, fill: .frosted, inset: false) {
                        LabeledContent("Method", value: order.delivery.title)
                        LabeledContent("Address", value: order.shipTo.summary)
                    }
                    .labeledContentStyle(.imRow)

                    IMSection("Summary", style: .rows, fill: .frosted, inset: false) {
                        ShopTotalsRows(subtotal: order.subtotal, shipping: order.shipping)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)
                .padding(.bottom, shopFabClearance)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { ShopBackdrop() }
            .imPanelChrome(title: "Order #\(order.number)")
        }
    }

    /// The product over "500 g · Whole bean · Qty 1" ("Qty 1" for gear),
    /// its label leading and the line total trailing.
    @ViewBuilder
    private func itemRow(_ line: ShopLine) -> some View {
        if let product = model.product(line.productID) {
            let quantity = "Qty \(line.quantity)"
            IMListRow(
                title: product.name,
                subtitle: line.detail.isEmpty ? quantity : "\(line.detail) · \(quantity)",
                leading: { ShopLabelArt(product: product, style: .thumb) },
                trailing: {
                    Text(shopPrice(line.total))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(IMTheme.Text.primary)
                }
            )
        }
    }
}

private extension ShopOrder {
    /// "Oct 29".
    var shortDate: String {
        placed.formatted(.dateTime.month(.abbreviated).day())
    }

    /// "Thu, Oct 29".
    var longDate: String {
        placed.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }
}
