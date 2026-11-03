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
            let album = model.currentAlbum
            MusicCoverImage(cover: model.cover(album?.id), url: album?.coverURL, cornerRadius: 0) {
                IMRemoteImageFallback(systemImage: "photo")
            }
            .imArtBackdrop(crossfading: album?.id)
            VStack(spacing: 0) {
                MusicArtCard(url: album?.coverURL, cover: model.cover(album?.id))
                    .imCrossfade(value: album?.id)
                    // Room above and below when a short screen shrinks it.
                    .padding(.vertical, IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                MusicControlsCard(model: model)
            }
            .musicControlsPlacement()
        }
    }
}
