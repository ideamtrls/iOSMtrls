import SwiftUI
import iOSMtrls

/// The Bag root. A stub: its final frame only.
struct ShopBagView: View {
    @Bindable var model: ShopModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Bag")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, shopFabClearance)
        }
        .imStatusBarEdge()
    }
}
