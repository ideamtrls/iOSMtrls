import SwiftUI
import iOSMtrls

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

// MARK: - Previews

// The preview scans the bundled library, as the scene does.

#Preview("MusicLibraryView") {
    @Previewable @State var model = MusicModel()
    MusicLibraryView(model: model)
        .task { await model.load() }
}
