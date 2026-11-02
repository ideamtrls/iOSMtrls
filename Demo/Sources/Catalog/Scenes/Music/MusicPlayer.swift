import SwiftUI
import iOSMtrls

/// The Player root view. The current album's cover, as an art backdrop,
/// fills the screen behind two cards: the controls card, placed with
/// `musicControlsPlacement()` (the spot the FAB menu shows the same card
/// in), and the cover as a square art card, centred in the room between the
/// top safe-area edge and the controls, shrinking to fit on short screens.
/// The backdrop and the cover dissolve when the album changes; tracks on
/// the same album share them.
struct MusicPlayerView: View {
    let model: MusicModel

    var body: some View {
        ZStack {
            IMRemoteImage(url: model.currentAlbum?.coverURL, cornerRadius: 0)
                .imArtBackdrop(crossfading: model.currentAlbum?.id)
            VStack(spacing: 0) {
                MusicArtCard(url: model.currentAlbum?.coverURL)
                    .imCrossfade(value: model.currentAlbum?.id)
                    // Room above and below when a short screen shrinks it.
                    .padding(.vertical, IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                MusicControlsCard(model: model)
            }
            .musicControlsPlacement()
        }
    }
}
