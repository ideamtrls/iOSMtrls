import SwiftUI
import iOSMtrls

/// The Artists root, and the pieces it shares with the Artist page: the art
/// entry (a square art card over its name and counts, in white art text) and
/// the tracker that picks which entry the backdrop follows. Both pages sit
/// on an art backdrop of the entry most in view — the first at least half in
/// view, or the last once it's wholly in view — which cross-fades when that
/// entry changes.

// MARK: - Artists home

/// The Artists root: the "Artists" page header, with the light/dark switch
/// at its trailing end, over one art entry per artist. A tap opens the artist; press and hold opens the queue menu. One
/// scroll view, softened under the status bar, with the FAB's clearance at
/// the bottom. Panels and overlays live at the scene root.
struct MusicArtistsView: View {
    let model: MusicModel

    @State private var inView = MusicEntriesInView<String>()

    var body: some View {
        let artists = model.catalog?.artists ?? []
        let backdrop = artists.first { $0.id == inView.active } ?? artists.first

        ZStack {
            IMRemoteImage(url: backdrop?.imageURL, cornerRadius: 0) {
                musicBackdropFallback
            }
            .imArtBackdrop(crossfading: backdrop?.id)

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
                                    entry(artist, in: catalog)
                                        .musicBackdropEntry(artist.id, order: catalog.artists.map(\.id), in: $inView)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)
                .padding(.bottom, musicFabClearance)
            }
            .imStatusBarEdge()
        }
    }

    private func entry(_ artist: MusicArtist, in catalog: MusicCatalog) -> some View {
        MusicArtEntry(
            art: artist.imageURL,
            title: artist.name,
            detail: musicArtistSummary(artist, in: catalog),
            isPlaying: model.currentArtist?.id == artist.id,
            target: .artist(artist),
            model: model
        ) {
            model.path.append(.artist(artist.id))
        }
    }
}

// MARK: - Art entry

/// One artist or album: the square art card, carrying the now-playing badge
/// while it's the playing entry, over its name (20 bold) and counts
/// (15 medium) in art text, inset `lg` within the card's edges. A tap runs
/// `action`; press and hold opens the queue menu on `target`. VoiceOver
/// reads one button: the name, the counts, and "Now playing" while it plays.
struct MusicArtEntry: View {
    let art: URL?
    let title: String
    let detail: String
    let isPlaying: Bool
    let target: MusicQueueTarget
    let model: MusicModel
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                MusicArtCard(url: art)
                    .overlay(alignment: .topTrailing) {
                        if isPlaying {
                            MusicNowPlayingBadge()
                                .padding(IMTheme.Spacing.md)
                        }
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.title3.bold())
                    Text(detail)
                        .font(.subheadline.weight(.medium))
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

// MARK: - The entry the backdrop follows

/// Which entry a page's backdrop follows: the first, in page order, at least
/// half in view — or the last, once it's wholly in view. The last needs the
/// exception: the FAB's clearance under it keeps the entry above it more than
/// half in view even when the page is scrolled to its end. While no entry
/// counts as in view (a push covering the page, say), `active` holds the
/// last one that did.
struct MusicEntriesInView<ID: Hashable> {
    /// The entry the backdrop follows; `nil` until one reports.
    private(set) var active: ID?
    private var shown: Set<ID> = []

    /// Records whether the entry `id` is in view. `order` is every entry's
    /// id in page order.
    mutating func update(_ id: ID, isInView: Bool, order: [ID]) {
        if isInView {
            shown.insert(id)
        } else {
            shown.remove(id)
        }
        if let last = order.last, shown.contains(last) {
            active = last
        } else if let firstShown = order.first(where: shown.contains) {
            active = firstShown
        }
    }
}

extension View {
    /// Reports this entry, `id` in a page whose entries are `order`, to the
    /// page's backdrop tracker: in view while at least half of it shows, or,
    /// for the last entry, while all of it does (all but a sliver, so a
    /// fraction of a point can't keep it out).
    func musicBackdropEntry<ID: Hashable>(
        _ id: ID,
        order: [ID],
        in entries: Binding<MusicEntriesInView<ID>>
    ) -> some View {
        onScrollVisibilityChange(threshold: id == order.last ? 0.99 : 0.5) { isInView in
            entries.wrappedValue.update(id, isInView: isInView, order: order)
        }
    }
}

// MARK: - Previews

// The previews scan the bundled library, as the scene does; the second adds
// the stress library's three made-up artists, whose art needs the network.

#Preview("MusicArtistsView") {
    @Previewable @State var model = MusicModel(stressLibrary: false)
    NavigationStack {
        MusicArtistsView(model: model)
            .toolbar(.hidden, for: .navigationBar)
    }
    .task { await model.load() }
}

#Preview("MusicArtistsView · Stress library") {
    @Previewable @State var model = MusicModel(stressLibrary: true)
    NavigationStack {
        MusicArtistsView(model: model)
            .toolbar(.hidden, for: .navigationBar)
    }
    .task { await model.load() }
}
