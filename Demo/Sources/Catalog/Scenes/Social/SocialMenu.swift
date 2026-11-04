import SwiftUI
import iOSMtrls

/// The FAB's actions grid: `[Compose, Search]` over `[Feed, Alerts, Profile,
/// Exit]`, the same rows wherever the scene stands. Feed and Alerts swap the
/// root, each coming back as it was left; Profile pushes your own profile over
/// the root that's showing.
struct SocialMenu: View {
    let model: SocialModel
    /// Dismisses the whole scene; the root reads `\.dismiss` once.
    let onExit: () -> Void

    var body: some View {
        IMActionGrid {
            IMActionGridRow(
                IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") {
                    model.beginPost()
                },
                IMActionGridButton(systemImage: "magnifyingglass", title: "Search") {
                    model.beginSearch()
                }
            )
            IMActionGridRow(
                IMActionGridButton(systemImage: "list.bullet.rectangle", title: "Feed", active: model.currentView == .feed) {
                    model.switchTo(.feed)
                },
                IMActionGridButton(systemImage: "bell", title: "Alerts", active: model.currentView == .alerts) {
                    model.switchTo(.alerts)
                },
                IMActionGridButton(systemImage: "person.crop.circle", title: "Profile") {
                    model.openOwnProfile()
                },
                IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                    onExit()
                }
            )
        }
    }
}
