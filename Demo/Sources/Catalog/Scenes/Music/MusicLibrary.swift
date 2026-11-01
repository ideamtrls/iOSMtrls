import SwiftUI
import iOSMtrls

/// The Library root, and the two panel contents it drills into. The Library
/// reads and changes `MusicModel`; the artist and album panel contents render
/// the `MusicCatalog` and forward taps and long-presses through closures.

// MARK: - Library view

/// The Library: the page header and the Artists / Albums / Songs control over
/// the chosen section, in one scroll view softened under the status bar.
/// Panels and overlays live at the scene root.
struct MusicLibraryView: View {
    @Bindable var model: MusicModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    IMPageHeader("Library")
                    IMSegmentedControl(
                        selection: $model.librarySection,
                        options: MusicLibrarySection.allCases.map { .init(label: $0.title, value: $0) }
                    )
                }
                .padding(.horizontal, IMTheme.Spacing.lg)

                if let catalog = model.catalog {
                    if catalog.tracks.isEmpty {
                        IMEmptyState(
                            "No music",
                            systemImage: "music.note",
                            description: "Songs you add to your library show up here."
                        )
                    } else {
                        section(in: catalog)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, musicFabClearance)
        }
        .imStatusBarEdge()
        .background(IMTheme.Surface.page)
    }

    @ViewBuilder
    private func section(in catalog: MusicCatalog) -> some View {
        switch model.librarySection {
        case .artists:
            VStack(spacing: 0) {
                ForEach(catalog.artists) { artist in
                    MusicArtistRow(artist: artist, model: model)
                }
            }
        case .albums:
            MusicAlbumGrid(albums: catalog.albums, model: model)
        case .songs:
            let songs = catalog.songs
            VStack(spacing: 0) {
                ForEach(songs) { track in
                    MusicTrackRow(
                        track: track,
                        subtitle: [track.artist, catalog.album(track.albumID)?.title]
                            .compactMap(\.self)
                            .joined(separator: " · "),
                        context: songs,
                        model: model
                    )
                }
            }
        }
    }
}

// MARK: - Panel row pieces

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
        subtitle: musicCount(album.trackIDs.count, "song"),
        showsChevron: true,
        leading: { MusicThumb(url: album.coverURL) }
    )
    // IMListRow is visual-only, so tap + long-press live at the caller layer.
    .contentShape(Rectangle())
    .onTapGesture { onOpen(album) }
    .onLongPressGesture { onLongPress(.album(album)) }
}

/// Track row (title + artist + cover, trailing mono-digit duration). The
/// current track's row carries the selection ring. Tap plays the track;
/// long-press opens the [Play, Add to Queue] menu for the track in
/// `context`, the list it sits in.
@MainActor
private func musicTrackRow(
    _ track: MusicTrack,
    context: [MusicTrack],
    isCurrent: Bool,
    onPlay: @escaping (MusicTrack) -> Void,
    onLongPress: @escaping (MusicQueueTarget) -> Void
) -> some View {
    IMListRow(
        title: track.title,
        subtitle: track.artist,
        isSelected: isCurrent,
        leading: { MusicThumb(url: track.coverURL) },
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

/// Album panel content: the album's track list. The current track carries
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
                        isCurrent: track.id == currentTrackID,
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

// Both previews scan the bundled library, as the scene does.

#Preview("MusicLibraryView") {
    @Previewable @State var model = MusicModel()
    MusicLibraryView(model: model)
        .task { await model.load() }
}

#Preview("MusicAlbumPanelContent") {
    @Previewable @State var catalog: MusicCatalog?
    Group {
        if let catalog, let album = catalog.albums.first {
            MusicAlbumPanelContent(
                catalog: catalog,
                album: album,
                currentTrackID: album.trackIDs.first,
                onPlayTrack: { _ in },
                onLongPress: { _ in }
            )
        }
    }
    .task { catalog = await MusicCatalog.load() }
}
