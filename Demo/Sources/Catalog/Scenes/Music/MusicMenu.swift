import SwiftUI
import iOSMtrls

/// The FAB's actions grid: `[Library, Artist, Album]` over `[Player, Queue,
/// Exit]`, the same rows wherever the scene stands. Library greys while the
/// scan runs; Artist, Album and Queue grey with no current track. Artist and
/// Album land in the Library at the current track's artist or album, with
/// the artist under the album so Back walks up.
struct MusicMenu: View {
    let model: MusicModel
    /// Dismisses the whole scene; the root reads `\.dismiss` once.
    let onExit: () -> Void

    var body: some View {
        IMActionGrid {
            IMActionGridRow(
                IMActionGridButton(systemImage: "books.vertical", title: "Library") {
                    model.switchTo(.library)
                }
                .disabled(model.catalog == nil),
                IMActionGridButton(systemImage: "music.mic", title: "Artist") {
                    if let artist = model.currentArtist {
                        model.switchTo(.library, path: [.artist(artist.id)])
                    }
                }
                .disabled(model.currentArtist == nil),
                IMActionGridButton(systemImage: "square.stack", title: "Album") {
                    if let album = model.currentAlbum {
                        model.switchTo(.library, path: [.artist(album.artistID), .album(album.id)])
                    }
                }
                .disabled(model.currentAlbum == nil)
            )
            IMActionGridRow(
                IMActionGridButton(systemImage: "play.circle", title: "Player") {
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
