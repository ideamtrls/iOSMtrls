import SwiftUI
import iOSMtrls

/// The two panels the Library pushes: an artist and an album. Each dresses
/// itself with `.imPanelChrome(title:)` and scrolls on its own page fill,
/// softening under the panel bar, with the FAB's clearance at the bottom.
/// Routes are only pushed once the scan has landed, and the catalog never
/// changes after it, so a resolved panel stays resolved while it pops.

// MARK: - Artist panel

/// An artist: their avatar over "3 albums · 9 songs", Play and Shuffle over
/// their songs, then their albums as a grid and their songs as rows.
struct MusicArtistPanel: View {
    let artistID: String
    let model: MusicModel

    var body: some View {
        if let catalog = model.catalog, let artist = catalog.artist(artistID) {
            let albums = catalog.albums(by: artist)
            let tracks = catalog.tracks(by: artist)

            ScrollView {
                VStack(spacing: IMTheme.Spacing.xl) {
                    VStack(spacing: IMTheme.Spacing.sm) {
                        // The panel's title already names the artist.
                        IMAvatar(url: nil, name: artist.name, size: .lg)
                            .accessibilityHidden(true)
                        MusicPanelSummary(
                            text: "\(musicCount(albums.count, "album")) · \(musicCount(tracks.count, "song"))"
                        )
                    }

                    MusicPlayShuffleButtons(tracks: tracks, model: model)

                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        IMSectionHeader("Albums")
                            .padding(.horizontal, IMTheme.Spacing.lg)
                        MusicAlbumGrid(albums: albums, model: model)
                    }

                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        IMSectionHeader("Songs")
                            .padding(.horizontal, IMTheme.Spacing.lg)
                        VStack(spacing: 0) {
                            ForEach(tracks) { track in
                                MusicTrackRow(
                                    track: track,
                                    subtitle: catalog.album(track.albumID)?.title,
                                    context: tracks,
                                    model: model
                                )
                            }
                        }
                    }
                }
                .musicPanelPadding()
            }
            .background(IMTheme.Surface.page)
            .imPanelChrome(title: artist.name)
        }
    }
}

// MARK: - Album panel

/// An album: its cover over "American Food · 3 songs · 11 min", Play and
/// Shuffle, then its tracks as numbered rows.
struct MusicAlbumPanel: View {
    let albumID: String
    let model: MusicModel

    var body: some View {
        if let catalog = model.catalog, let album = catalog.album(albumID) {
            let tracks = catalog.tracks(in: album)
            let length = tracks.reduce(0) { $0 + $1.durationSeconds }

            ScrollView {
                VStack(spacing: IMTheme.Spacing.xl) {
                    VStack(spacing: IMTheme.Spacing.md) {
                        IMRemoteImage(
                            url: album.coverURL,
                            size: musicAlbumCoverSize,
                            cornerRadius: IMTheme.Radius.lg,
                            fallbackSystemImage: "music.note",
                            accessibilityLabel: "Album cover, \(album.title)"
                        )
                        .imCard()
                        MusicPanelSummary(
                            text: [album.artist, musicCount(tracks.count, "song"), musicLengthLabel(seconds: length)]
                                .joined(separator: " · ")
                        )
                    }

                    MusicPlayShuffleButtons(tracks: tracks, model: model)

                    VStack(spacing: 0) {
                        ForEach(Array(tracks.enumerated()), id: \.element.id) { index, track in
                            MusicTrackRow(track: track, number: index + 1, context: tracks, model: model)
                        }
                    }
                }
                .musicPanelPadding()
            }
            .background(IMTheme.Surface.page)
            .imPanelChrome(title: album.title)
        }
    }
}

// MARK: - Shared pieces

/// The secondary line under a panel's header art.
private struct MusicPanelSummary: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(IMTheme.Text.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

/// Play and Shuffle side by side in the gutter: Play starts `tracks` in
/// order from the first, Shuffle from the first with the rest shuffled.
private struct MusicPlayShuffleButtons: View {
    let tracks: [MusicTrack]
    let model: MusicModel

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            Button {
                model.play(tracks, from: 0, shuffled: false)
            } label: {
                Label("Play", systemImage: "play.fill")
            }
            .buttonStyle(.imPrimary)

            Button {
                model.play(tracks, from: 0, shuffled: true)
            } label: {
                Label("Shuffle", systemImage: "shuffle")
            }
            .buttonStyle(.imSecondary)
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

private extension View {
    /// A panel's content padding: a gap under the panel bar, and the FAB's
    /// clearance at the bottom so the last row scrolls clear of it.
    func musicPanelPadding() -> some View {
        frame(maxWidth: .infinity)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, musicFabClearance)
    }
}

// MARK: - Previews

// Both previews scan the bundled library, as the scene does, and push the
// panel inside a stack, where its chrome belongs.

#Preview("MusicArtistPanel") {
    @Previewable @State var model = MusicModel()
    NavigationStack {
        if let artist = model.catalog?.artists.first {
            MusicArtistPanel(artistID: artist.id, model: model)
        }
    }
    .task { await model.load() }
}

#Preview("MusicAlbumPanel") {
    @Previewable @State var model = MusicModel()
    NavigationStack {
        if let album = model.catalog?.albums.first {
            MusicAlbumPanel(albumID: album.id, model: model)
        }
    }
    .task { await model.load() }
}
