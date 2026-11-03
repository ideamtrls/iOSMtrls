import SwiftUI
import iOSMtrls

/// The two pages the Artists stack pushes: an artist and an album. Each sits
/// on its own art backdrop under `.imArtPanelChrome`, whose strip shows once
/// the content has scrolled more than `md`, and leaves the FAB's clearance
/// at the bottom. Routes are only pushed once the catalog has loaded, and
/// the catalog never changes after it, so a resolved page stays resolved
/// while it pops.

// MARK: - Artist page

/// An artist: their photo full-bleed under the status bar, fading into the
/// backdrop, with their name and counts over the fade; Play and Shuffle over
/// their songs; then their albums as art entries. The backdrop follows the
/// entry most in view (`MusicEntriesInView`): the photo while the hero is,
/// then each album's cover.
struct MusicArtistPage: View {
    let artistID: String
    let model: MusicModel

    @State private var inView = MusicEntriesInView<Band>()
    @State private var isScrolled = false

    /// What the backdrop can follow: the hero, or one of the albums.
    private enum Band: Hashable {
        case hero
        case album(String)
    }

    /// The hero's height, as a multiple of its width.
    private static let heroAspect: CGFloat = 1.1
    /// Where the name starts, as a fraction of the hero's height.
    private static let heroTextStart: CGFloat = 0.78
    /// The photo is opaque down to this fraction of its height, then fades
    /// to clear at its bottom.
    private static let heroFadeStart: CGFloat = 0.6

    var body: some View {
        if let catalog = model.catalog, let artist = catalog.artist(artistID) {
            let albums = catalog.albums(by: artist)
            let bands = [Band.hero] + albums.map { Band.album($0.id) }
            let backdrop = inView.active ?? .hero

            ZStack {
                MusicCoverImage(
                    cover: cover(backdrop),
                    url: art(backdrop, of: artist, in: catalog),
                    cornerRadius: 0
                ) {
                    musicBackdropFallback
                }
                .imArtBackdrop(crossfading: backdrop)

                GeometryReader { proxy in
                    ScrollView {
                        VStack(spacing: IMTheme.Spacing.xl) {
                            hero(artist, in: catalog, height: proxy.size.width * Self.heroAspect)
                                .musicBackdropEntry(.hero, order: bands, in: $inView)

                            MusicPlayShuffleButtons(target: .artist(artist), model: model)
                                .padding(.horizontal, IMTheme.Spacing.lg)

                            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                                IMSectionHeader { Text("Albums").imArtText() }

                                VStack(spacing: IMTheme.Spacing.xl) {
                                    ForEach(albums) { album in
                                        entry(album, in: catalog)
                                            .musicBackdropEntry(.album(album.id), order: bands, in: $inView)
                                    }
                                }
                            }
                            .padding(.horizontal, IMTheme.Spacing.lg)
                        }
                        .padding(.bottom, musicFabClearance)
                    }
                    // The hero runs up under the bar and the status bar.
                    .ignoresSafeArea(edges: .top)
                    .musicScrolled($isScrolled)
                }
            }
            .imArtPanelChrome(isScrolled: isScrolled)
        }
    }

    /// The name (`pageTitle`) over the counts, centred in art text, starting
    /// `heroTextStart` down a hero `height` tall, with the photo behind:
    /// full-bleed, `height` tall, and fading out from `heroFadeStart`. The
    /// photo hangs past the text, under what follows. Decorative: the name
    /// over it says whose it is.
    private func hero(_ artist: MusicArtist, in catalog: MusicCatalog, height: CGFloat) -> some View {
        VStack(spacing: 2) {
            Text(artist.name)
                .font(IMTheme.Typography.pageTitle)
                .accessibilityAddTraits(.isHeader)
            Text(musicArtistSummary(artist, in: catalog))
                .font(.subheadline.weight(.medium))
        }
        .imArtText()
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, IMTheme.Spacing.lg)
        .padding(.top, height * Self.heroTextStart)
        .background(alignment: .top) {
            IMRemoteImage(url: artist.imageURL, cornerRadius: 0) {
                Color.clear
            }
            .frame(height: height)
            .mask {
                LinearGradient(
                    stops: [
                        .init(color: .black, location: Self.heroFadeStart),
                        .init(color: .clear, location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }

    private func entry(_ album: MusicAlbum, in catalog: MusicCatalog) -> some View {
        MusicArtEntry(
            art: album.coverURL,
            cover: model.cover(album.id),
            title: album.title,
            detail: musicSongsAndLength(catalog.tracks(in: album)),
            isPlaying: model.currentAlbum?.id == album.id,
            target: .album(album),
            model: model
        ) {
            model.path.append(.album(album.id))
        }
    }

    /// The art behind the backdrop for `band`.
    private func art(_ band: Band, of artist: MusicArtist, in catalog: MusicCatalog) -> URL? {
        switch band {
        case .hero: artist.imageURL
        case .album(let id): catalog.album(id)?.coverURL
        }
    }

    /// The embedded cover behind the backdrop for an album's band.
    private func cover(_ band: Band) -> UIImage? {
        switch band {
        case .hero: nil
        case .album(let id): model.cover(id)
        }
    }
}

// MARK: - Album page

/// An album: its cover as an art card, Play and Shuffle, then its tracks in
/// one frosted card, all over the cover's backdrop. The bar names the album
/// over "American Food · 3 songs · 15 min".
struct MusicAlbumPage: View {
    let albumID: String
    let model: MusicModel

    @State private var isScrolled = false
    /// The card's radius comes from the tokens, so the clip below rounds
    /// with the card under an `.imTokens` override too.
    @Environment(\.imTokens) private var tokens

    var body: some View {
        if let catalog = model.catalog, let album = catalog.album(albumID) {
            let tracks = catalog.tracks(in: album)

            ZStack {
                MusicCoverImage(cover: model.cover(album.id), url: album.coverURL, cornerRadius: 0) {
                    musicBackdropFallback
                }
                .imArtBackdrop(crossfading: album.id)

                ScrollView {
                    VStack(spacing: IMTheme.Spacing.md) {
                        MusicArtCard(url: album.coverURL, cover: model.cover(album.id))
                        MusicPlayShuffleButtons(target: .album(album), model: model)
                        trackList(tracks)
                    }
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .padding(.top, IMTheme.Spacing.md)
                    .padding(.bottom, musicFabClearance)
                }
                .musicScrolled($isScrolled)
            }
            .imArtPanelChrome(
                title: album.title,
                subtitle: "\(album.artist) · \(musicSongsAndLength(tracks))",
                isScrolled: isScrolled
            )
        }
    }

    /// The tracks as bare rows with inset hairlines between them, in a
    /// frosted card clipped to the card's own corners (`.imCard`'s
    /// `radius.lg`), so the playing row's highlight rounds with it.
    private func trackList(_ tracks: [MusicTrack]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(tracks.enumerated()), id: \.element.id) { index, track in
                if index > 0 {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
                MusicAlbumTrackRow(track: track, index: index, album: tracks, model: model)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous))
        .imCard(padding: EdgeInsets(), fill: .frosted)
    }
}

/// A track on the album's frosted card: its number in a fixed slot, the title
/// on one line, then the duration, at the row rule's padding. The playing row
/// sits on the frosted highlight with the speaker mark in the number's slot
/// and its title in the now-playing tint, and says "Now playing" to
/// VoiceOver. A tap plays the album from this track; press and hold opens
/// the queue menu on it.
private struct MusicAlbumTrackRow: View {
    let track: MusicTrack
    /// The track's place in `album`, from 0.
    let index: Int
    let album: [MusicTrack]
    let model: MusicModel

    /// The number slot's width, so one- and two-digit numbers and the
    /// speaker mark line up.
    private static let numberWidth: CGFloat = 28

    var body: some View {
        let isCurrent = model.isCurrent(track)
        let duration = musicTimeLabel(seconds: track.durationSeconds)

        Button {
            model.play(album, from: index)
        } label: {
            HStack(spacing: IMTheme.Spacing.md) {
                Group {
                    if isCurrent {
                        MusicSpeakerMark()
                    } else {
                        Text("\(index + 1)")
                            .font(.body.monospacedDigit())
                            .foregroundStyle(IMTheme.Frosted.secondaryText)
                    }
                }
                .frame(width: Self.numberWidth)

                Text(track.title)
                    .font(IMTheme.Typography.rowTitle)
                    .foregroundStyle(isCurrent ? musicNowPlayingTint : IMTheme.Text.primary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(duration)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(IMTheme.Frosted.secondaryText)
            }
            .imRowPadding()
            .background(isCurrent ? IMTheme.Frosted.highlight : .clear)
            // The gaps between the columns are part of the row too.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(index + 1), \(track.title), \(duration)")
        .accessibilityValue(isCurrent ? "Now playing" : "")
        .musicQueueMenu(.track(track, context: album), model: model)
    }
}

// MARK: - Shared pieces

/// Play and Shuffle, frosted, side by side at equal widths: Play plays
/// `target` from its first song with shuffle off, Shuffle with it on. At
/// accessibility text sizes, where a half-width label would break mid-word,
/// Shuffle stacks under Play, as rows stack their trailing content there.
private struct MusicPlayShuffleButtons: View {
    let target: MusicQueueTarget
    let model: MusicModel

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: IMTheme.Spacing.md))
            : AnyLayout(HStackLayout(spacing: IMTheme.Spacing.md))

        layout {
            Button {
                model.play(target, shuffled: false)
            } label: {
                Label("Play", systemImage: "play.fill")
            }
            .buttonStyle(.imPrimary(fill: .frosted))

            Button {
                model.play(target, shuffled: true)
            } label: {
                Label("Shuffle", systemImage: "shuffle")
            }
            .buttonStyle(.imSecondary(fill: .frosted))
        }
    }
}

/// "3 songs · 15 min": a list's song count and running time.
private func musicSongsAndLength(_ tracks: [MusicTrack]) -> String {
    let seconds = tracks.reduce(0) { $0 + $1.durationSeconds }
    return "\(musicCount(tracks.count, "song")) · \(musicLengthLabel(seconds: seconds))"
}

private extension View {
    /// Keeps `isScrolled` true while the scroll view's content has scrolled
    /// more than `md`, the moment the album's cover reaches the bar.
    func musicScrolled(_ isScrolled: Binding<Bool>) -> some View {
        onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top > IMTheme.Spacing.md
        } action: { _, scrolled in
            isScrolled.wrappedValue = scrolled
        }
    }
}

// MARK: - Previews

// Both previews load the site's catalog, as the scene does, and push the
// page inside a stack, where its chrome belongs.

#Preview("MusicArtistPage") {
    @Previewable @State var model = MusicModel()
    NavigationStack {
        if let artist = model.catalog?.artists.first {
            MusicArtistPage(artistID: artist.id, model: model)
        }
    }
    .task { await model.load() }
}

#Preview("MusicAlbumPage") {
    @Previewable @State var model = MusicModel()
    NavigationStack {
        if let album = model.catalog?.albums.first {
            MusicAlbumPage(albumID: album.id, model: model)
        }
    }
    .task { await model.load() }
}
