import SwiftUI
import iOSMtrls

/// The Artists root, and the art entry it shares with the Artist page: an art
/// card over its name, and an album's counts, in white art text. On both pages each entry
/// carries its own colour (`imArtRow`), which scrolls with it and blends into
/// its neighbors'.

// MARK: - Artists home

/// The Artists root: the "Artists" page header, with the light/dark switch
/// at its trailing end, over one art entry per artist. A tap opens the artist; press and hold opens the queue menu. One
/// scroll view, softened under the status bar, with the FAB's clearance at
/// the bottom. Panels and overlays live at the scene root.
struct MusicArtistsView: View {
    let model: MusicModel

    var body: some View {
        ZStack {
            musicBackdropFallback.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    HStack {
                        IMPageHeader { Text("Artists").imArtText() }
                        Spacer()
                        SceneAppearanceButton()
                    }

                    if let catalog = model.catalog {
                        if catalog.tracks.isEmpty {
                            IMEmptyState(
                                "No music",
                                systemImage: "music.note",
                                description: "Songs you add to your library show up here."
                            )
                        } else {
                            VStack(spacing: IMTheme.Spacing.xl) {
                                ForEach(catalog.artists) { artist in
                                    entry(artist)
                                        .imArtRow {
                                            IMRemoteImage(url: artist.imageURL, cornerRadius: 0) {
                                                musicBackdropFallback
                                            }
                                        }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)
                .padding(.bottom, musicFabClearance)
                .imArtRows()
            }
            .imStatusBarEdge()
        }
    }

    private func entry(_ artist: MusicArtist) -> some View {
        MusicArtEntry(
            art: artist.imageURL,
            aspectRatio: artist.imageAspectRatio,
            title: artist.name,
            isPlaying: model.currentArtist?.id == artist.id,
            target: .artist(artist),
            model: model
        ) {
            model.path.append(.artist(artist.id))
        }
    }
}

// MARK: - Art entry

/// One artist or album: the art card — an artist's photo at its own
/// `aspectRatio`, an album's square cover (its embedded `cover` once it's
/// read) — carrying the now-playing badge while it's the playing
/// entry, over its name (20 bold) and any detail (15 medium) in art text, inset
/// `lg` within the card's edges. A tap runs `action`; press and hold opens
/// the queue menu on `target`. VoiceOver reads one button: the name, any
/// detail, and "Now playing" while it plays.
struct MusicArtEntry: View {
    let art: URL?
    var cover: UIImage?
    var aspectRatio: CGFloat = 1
    let title: String
    var detail: String?
    let isPlaying: Bool
    let target: MusicQueueTarget
    let model: MusicModel
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                MusicArtCard(url: art, cover: cover, aspectRatio: aspectRatio)
                    .overlay(alignment: .topTrailing) {
                        if isPlaying {
                            MusicNowPlayingBadge()
                                .padding(IMTheme.Spacing.md)
                        }
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.title3.bold())
                    if let detail {
                        Text(detail)
                            .font(.subheadline.weight(.medium))
                    }
                }
                .imArtText()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
            // The gap between the card and the text is part of the entry too.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isPlaying ? "Now playing" : "")
        .musicQueueMenu(target, model: model)
    }
}

/// "3 albums · 9 songs": an artist's album and song counts.
func musicArtistSummary(_ artist: MusicArtist, in catalog: MusicCatalog) -> String {
    "\(musicCount(artist.albumIDs.count, "album")) · \(musicCount(catalog.tracks(by: artist).count, "song"))"
}

// MARK: - Previews

// The preview loads the site's catalog, as the scene does; its art needs the
// network.

#Preview("MusicArtistsView") {
    @Previewable @State var model = MusicModel()
    NavigationStack {
        MusicArtistsView(model: model)
            .toolbar(.hidden, for: .navigationBar)
    }
    .task { await model.load() }
}
