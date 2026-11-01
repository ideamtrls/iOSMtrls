import SwiftUI
import iOSMtrls

/// Library half of the `MusicScene` player + library rework: the
/// full-screen library browser and the two panel-content views (artist albums,
/// album track list). The library view reads and changes `MusicModel`; the
/// two panel contents render the `MusicCatalog` and forward taps /
/// long-presses through their closures.

// MARK: - Shared row pieces

/// `musicCoverThumbSize` album/track artwork thumbnail with a shimmer skeleton
/// fallback — the leading slot recipe shared by album and track rows.
@MainActor
private func musicCoverImage(_ url: URL?) -> some View {
    IMRemoteImage(url: url, size: musicCoverThumbSize, cornerRadius: IMTheme.Radius.sm) {
        IMSkeleton.rect(
            width: musicCoverThumbSize,
            height: musicCoverThumbSize,
            cornerRadius: IMTheme.Radius.sm
        )
    }
}

/// Album row (title + "N songs" + cover, drill-down chevron). Used in the
/// artist panel. Tap opens the album's track list; long-press opens the
/// [Play, Add to Queue] menu.
@MainActor
private func musicAlbumRow(
    _ album: MusicAlbum,
    onOpen: @escaping (MusicAlbum) -> Void,
    onLongPress: @escaping (MusicQueueTarget) -> Void
) -> some View {
    IMListRow(
        title: album.title,
        subtitle: "\(album.trackIDs.count) songs",
        showsChevron: true,
        leading: { musicCoverImage(album.coverURL) }
    )
    // IMListRow is visual-only, so tap + long-press live at the caller layer.
    .contentShape(Rectangle())
    .onTapGesture { onOpen(album) }
    .onLongPressGesture { onLongPress(.album(album)) }
}

/// Track row (title + artist + cover, trailing mono-digit duration). The row
/// whose id matches the now-playing track carries the selection ring. Tap
/// plays the track; long-press opens the [Play, Add to Queue] menu for the
/// track in `context`, the list it sits in.
@MainActor
private func musicTrackRow(
    _ track: MusicTrack,
    context: [MusicTrack],
    isPlaying: Bool,
    onPlay: @escaping (MusicTrack) -> Void,
    onLongPress: @escaping (MusicQueueTarget) -> Void
) -> some View {
    IMListRow(
        title: track.title,
        subtitle: track.artist,
        isSelected: isPlaying,
        leading: { musicCoverImage(track.coverURL) },
        trailing: {
            Text(musicTimeLabel(seconds: track.durationSeconds))
                .font(.caption.monospacedDigit())
                .foregroundStyle(IMTheme.Text.secondary)
        }
    )
    .contentShape(Rectangle())
    .onTapGesture { onPlay(track) }
    .onLongPressGesture { onLongPress(.track(track, context: context)) }
}

// MARK: - Library view

/// Full-screen library view. Panels/overlays live at the scene root. A
/// single row — the first artist — drills into the artist's albums.
struct MusicLibraryView: View {
    let model: MusicModel

    var body: some View {
        VStack(spacing: 0) {
            IMPageHeader("Library")
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)

            ScrollView {
                if let catalog = model.catalog, let artist = catalog.artists.first {
                    artistRow(artist, in: catalog)
                        .padding(.top, IMTheme.Spacing.md)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // The library is a "normal" screen; the gradient belongs to the player.
        .background(IMTheme.Surface.page)
    }

    /// The one artist row (the catalog's first artist). Counts come from the
    /// catalog rather than hardcoded numbers. Tap opens the albums panel;
    /// long-press opens the [Play, Add to Queue] menu.
    private func artistRow(_ artist: MusicArtist, in catalog: MusicCatalog) -> some View {
        IMListRow(
            title: artist.name,
            subtitle: "\(catalog.tracks.count) songs · \(catalog.albums.count) albums",
            showsChevron: true,
            leading: { IMAvatar(url: nil, name: artist.name, size: .sm) }
        )
        .contentShape(Rectangle())
        .onTapGesture { model.path.append(.artist(artist.id)) }
        .onLongPressGesture { model.queueMenuTarget = .artist(artist) }
    }
}

// MARK: - Artist panel content

/// Artist panel content: the artist's albums. Tap opens an album's track list;
/// long-press opens the [Play, Add to Queue] menu.
struct MusicArtistPanelContent: View {
    let catalog: MusicCatalog
    let onOpenAlbum: (MusicAlbum) -> Void
    let onLongPress: (MusicQueueTarget) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(catalog.albums, id: \.id) { album in
                    musicAlbumRow(album, onOpen: onOpenAlbum, onLongPress: onLongPress)
                }
            }
        }
        // Panel chrome is transparent — the panel supplies its own page fill.
        .background(IMTheme.Surface.page)
    }
}

// MARK: - Album panel content

/// Album panel content: the album's track list. The now-playing track carries
/// the selection ring. Tap plays a track; long-press opens the [Play, Add to
/// Queue] menu.
struct MusicAlbumPanelContent: View {
    let catalog: MusicCatalog
    let album: MusicAlbum
    let currentTrackID: String?
    let onPlayTrack: (MusicTrack) -> Void
    let onLongPress: (MusicQueueTarget) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                let tracks = catalog.tracks(in: album)
                ForEach(tracks, id: \.id) { track in
                    musicTrackRow(
                        track,
                        context: tracks,
                        isPlaying: track.id == currentTrackID,
                        onPlay: onPlayTrack,
                        onLongPress: onLongPress
                    )
                }
            }
        }
        // Panel chrome is transparent — the panel supplies its own page fill.
        .background(IMTheme.Surface.page)
    }
}

// MARK: - Previews

/// Tiny inline catalog (2 albums / 3 tracks, no artwork) so previews render
/// without running the async loader. Obviously-fake names, not the shipped set.
private let previewCatalog: MusicCatalog = {
    let noURL = URL(fileURLWithPath: "/dev/null")
    let tracks = [
        MusicTrack(id: "track-one", title: "Track One", artist: "Demo Artist", albumID: "album-alpha",
                   trackNumber: 1, durationSeconds: 180, audioURL: noURL, coverURL: nil),
        MusicTrack(id: "track-two", title: "Track Two", artist: "Demo Artist", albumID: "album-alpha",
                   trackNumber: 2, durationSeconds: 205, audioURL: noURL, coverURL: nil),
        MusicTrack(id: "track-three", title: "Track Three", artist: "Demo Artist", albumID: "album-beta",
                   trackNumber: 1, durationSeconds: 150, audioURL: noURL, coverURL: nil),
    ]
    let albums = [
        MusicAlbum(id: "album-alpha", title: "Album Alpha", artistID: "demo-artist", artist: "Demo Artist",
                   trackIDs: ["track-one", "track-two"], palette: .neutral, coverURL: nil),
        MusicAlbum(id: "album-beta", title: "Album Beta", artistID: "demo-artist", artist: "Demo Artist",
                   trackIDs: ["track-three"], palette: .neutral, coverURL: nil),
    ]
    let artists = [MusicArtist(id: "demo-artist", name: "Demo Artist", albumIDs: ["album-alpha", "album-beta"])]
    return MusicCatalog(artists: artists, albums: albums, tracks: tracks)
}()

#Preview("MusicLibraryView") {
    MusicLibraryView(model: MusicModel())
}

#Preview("MusicAlbumPanelContent") {
    MusicAlbumPanelContent(
        catalog: previewCatalog,
        album: previewCatalog.albums[0],
        currentTrackID: previewCatalog.albums[0].trackIDs.first,
        onPlayTrack: { _ in },
        onLongPress: { _ in }
    )
}
