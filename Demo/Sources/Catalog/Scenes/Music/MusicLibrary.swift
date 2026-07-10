import SwiftUI
import iOSMtrls

/// Library half of the `NowPlayingScene` player + library rework: the
/// full-screen library browser and the two panel-content views (artist albums,
/// album track list). All three are presentational — the scene root owns the
/// panels, overlays, and every piece of state; these views just render the
/// `MusicCatalog` and forward taps / long-presses through their closures.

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
/// plays the track; long-press opens the [Play, Add to Queue] menu.
@MainActor
private func musicTrackRow(
    _ track: MusicTrack,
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
    .onLongPressGesture { onLongPress(.track(track)) }
}

// MARK: - Library view

/// Full-screen library view. Presentational — panels/overlays live at the
/// scene root. A single artist row drills into the artist's albums.
struct MusicLibraryView: View {
    let catalog: MusicCatalog
    let onOpenArtist: () -> Void
    let onLongPress: (MusicQueueTarget) -> Void

    var body: some View {
        VStack(spacing: 0) {
            IMPageHeader("Library")
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)

            ScrollView {
                artistRow
                    .padding(.top, IMTheme.Spacing.md)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // The library is a "normal" screen; the gradient belongs to the player.
        .background(IMTheme.Surface.page)
    }

    /// The one artist row (the catalog's sole artist = the whole library). Counts
    /// come from the catalog rather than hardcoded numbers. Tap opens the albums
    /// panel; long-press opens the [Play, Add to Queue] menu.
    private var artistRow: some View {
        IMListRow(
            title: catalog.artistName,
            subtitle: "\(catalog.tracks.count) songs · \(catalog.albums.count) albums",
            showsChevron: true,
            leading: { IMAvatar(url: nil, initials: catalog.artistName, size: .sm) }
        )
        .contentShape(Rectangle())
        .onTapGesture { onOpenArtist() }
        .onLongPressGesture { onLongPress(.artist) }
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
    let nowPlayingID: String?
    let onPlayTrack: (MusicTrack) -> Void
    let onLongPress: (MusicQueueTarget) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(catalog.tracks(in: album), id: \.id) { track in
                    musicTrackRow(
                        track,
                        isPlaying: track.id == nowPlayingID,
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
        MusicAlbum(id: "album-alpha", title: "Album Alpha", artist: "Demo Artist",
                   trackIDs: ["track-one", "track-two"], palette: .neutral, coverURL: nil),
        MusicAlbum(id: "album-beta", title: "Album Beta", artist: "Demo Artist",
                   trackIDs: ["track-three"], palette: .neutral, coverURL: nil),
    ]
    return MusicCatalog(albums: albums, tracks: tracks, artistName: "Demo Artist")
}()

#Preview("MusicLibraryView") {
    MusicLibraryView(
        catalog: previewCatalog,
        onOpenArtist: {},
        onLongPress: { _ in }
    )
}

#Preview("MusicLibraryView · Dark") {
    MusicLibraryView(
        catalog: previewCatalog,
        onOpenArtist: {},
        onLongPress: { _ in }
    )
    .preferredColorScheme(.dark)
}

#Preview("MusicAlbumPanelContent") {
    MusicAlbumPanelContent(
        catalog: previewCatalog,
        album: previewCatalog.albums[0],
        nowPlayingID: previewCatalog.albums[0].trackIDs.first,
        onPlayTrack: { _ in },
        onLongPress: { _ in }
    )
}

#Preview("MusicAlbumPanelContent · Dark") {
    MusicAlbumPanelContent(
        catalog: previewCatalog,
        album: previewCatalog.albums[1],
        nowPlayingID: nil,
        onPlayTrack: { _ in },
        onLongPress: { _ in }
    )
    .preferredColorScheme(.dark)
}
