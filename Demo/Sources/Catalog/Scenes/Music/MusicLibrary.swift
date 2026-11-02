import SwiftUI
import iOSMtrls

// MARK: - Artists view

/// The Artists root: the page header over every artist's row, in one scroll
/// view softened under the status bar. Panels and overlays live at the scene
/// root.
struct MusicLibraryView: View {
    let model: MusicModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Artists")
                    .padding(.horizontal, IMTheme.Spacing.lg)

                if let catalog = model.catalog {
                    if catalog.tracks.isEmpty {
                        IMEmptyState(
                            "No music",
                            systemImage: "music.note",
                            description: "Songs you add to your library show up here."
                        )
                    } else {
                        VStack(spacing: 0) {
                            ForEach(catalog.artists) { artist in
                                MusicArtistRow(artist: artist, model: model)
                            }
                        }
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
}

// MARK: - Previews

// The preview scans the bundled library, as the scene does.

#Preview("MusicLibraryView") {
    @Previewable @State var model = MusicModel()
    MusicLibraryView(model: model)
        .task { await model.load() }
}
