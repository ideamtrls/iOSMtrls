import SwiftUI
import iOSMtrls

/// The Shop root, under the roaster's name. A stub: its final frame only.
struct ShopHomeView: View {
    @Bindable var model: ShopModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Ferry Line")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, shopFabClearance)
        }
        .imStatusBarEdge()
    }
}
