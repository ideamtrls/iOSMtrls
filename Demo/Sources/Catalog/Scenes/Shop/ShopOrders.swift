import SwiftUI
import iOSMtrls

/// The Orders root. A stub: its final frame only.
struct ShopOrdersView: View {
    let model: ShopModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Orders")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, shopFabClearance)
        }
        .imStatusBarEdge()
    }
}

/// An order's panel, titled with its number; draws nothing for an unknown id.
/// A stub: its final frame only.
struct ShopOrderPanel: View {
    let orderID: UUID
    let model: ShopModel

    var body: some View {
        if let order = model.order(orderID) {
            ScrollView {}
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(IMTheme.Surface.page)
                .imPanelChrome(title: "Order #\(order.number)")
        }
    }
}
