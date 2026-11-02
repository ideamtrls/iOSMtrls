import SwiftUI
import iOSMtrls

/// A product's panel, titled with its name; draws nothing for an unknown id.
/// A stub: its final frame only.
struct ShopProductPanel: View {
    let productID: String
    @Bindable var model: ShopModel

    var body: some View {
        if let product = model.product(productID) {
            ScrollView {}
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(IMTheme.Surface.page)
                .imPanelChrome(title: product.name)
        }
    }
}
