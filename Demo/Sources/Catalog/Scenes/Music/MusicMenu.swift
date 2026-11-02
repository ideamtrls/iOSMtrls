import SwiftUI
import iOSMtrls

/// The FAB's actions grid: the controls card over one 4-up row,
/// `[Artists, Player, Queue, Exit]`, with the ring on the root view showing.
/// The card is the Player's own `MusicControlsCard`; as the first row of the
/// stock grid its bottom edge lands where `musicControlsPlacement()` puts it
/// on the Player, so the controls don't move when the menu opens there.
/// Artists and Player swap the root view, and the Artists stack keeps its
/// place while the Player shows, so Artists comes back to where you were.
/// Queue greys with no current track.
struct MusicMenu: View {
    let model: MusicModel
    /// Dismisses the whole scene; the root reads `\.dismiss` once.
    let onExit: () -> Void

    var body: some View {
        IMActionGrid {
            MusicControlsCard(model: model)
            IMActionGridRow(
                IMActionGridButton(
                    systemImage: "music.mic",
                    title: "Artists",
                    active: model.rootView == .artists
                ) {
                    model.switchTo(.artists)
                },
                IMActionGridButton(
                    systemImage: "play.circle",
                    title: "Player",
                    active: model.rootView == .player
                ) {
                    model.switchTo(.player)
                },
                IMActionGridButton(systemImage: "list.bullet", title: "Queue") {
                    model.showingMenu = false
                    model.showingQueue = true
                }
                .disabled(model.currentTrack == nil),
                IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                    onExit()
                }
            )
        }
    }
}
