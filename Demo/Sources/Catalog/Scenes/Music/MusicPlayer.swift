import SwiftUI
import iOSMtrls

/// The Player root view: the gradient screen. A full-bleed IMCarousel of the
/// queue's cover art drives the model's current entry, with the flat
/// transport band connected directly beneath it — an IMSlider scrubs, an
/// IMIconButton transport row wraps a prominent IMToolbarButton play/pause —
/// and the FAB floats over the exposed gradient below. The per-album gradient
/// adapts to light/dark. While the catalog is still scanning the player
/// layout is rendered from a placeholder track and shimmered; a catalog with
/// no MP3s shows an IMEmptyState.
struct MusicPlayerView: View {
    let model: MusicModel
    @Environment(\.colorScheme) private var colorScheme

    /// Synthetic track shaping the loading skeleton — the real player layout is
    /// rendered from this, then redacted + shimmered, so the loading state
    /// reuses the finished layout instead of a hand-maintained twin.
    private static let placeholderTrack = MusicTrack(
        id: "placeholder",
        title: "Track Title",
        artist: "Artist Name",
        albumID: "",
        trackNumber: 0,
        durationSeconds: 225,
        audioURL: URL(fileURLWithPath: "/dev/null"),
        coverURL: nil
    )

    /// Loading (catalog scanning) → empty (no MP3s) → player.
    var body: some View {
        if let catalog = model.catalog {
            ZStack {
                currentPalette.gradient(for: colorScheme).ignoresSafeArea()
                if catalog.tracks.isEmpty {
                    emptyLayout
                } else {
                    playerLayout
                }
            }
        } else {
            ZStack {
                MusicPalette.neutral.gradient(for: colorScheme).ignoresSafeArea()
                loadingLayout
            }
        }
    }

    /// Player gradient — the current album's palette, or neutral while loading /
    /// empty.
    private var currentPalette: MusicPalette {
        model.currentAlbum?.palette ?? .neutral
    }

    /// The bottom keep-out inset shared by the FAB overlay and the player
    /// layouts: the real safe-area bottom inset, floored at `lg` so there's
    /// always a gap above the screen edge even on devices without a home
    /// indicator.
    private func edgeGap(_ proxy: GeometryProxy) -> CGFloat {
        max(proxy.safeAreaInsets.bottom, IMTheme.Spacing.lg)
    }

    // MARK: - Player layout

    /// The gradient screen's content: a full-bleed cover-art carousel with the
    /// flat transport band connected directly beneath it, so art and controls
    /// read as one sheet. The sheet pins to the top and a bottom spacer drops
    /// the leftover space beneath it — the bottom padding reserves the FAB zone
    /// so that lower gap is measured to the button, not the screen edge.
    private var playerLayout: some View {
        GeometryReader { proxy in
            playerScreen(proxy: proxy, track: model.currentTrack) {
                IMCarousel(
                    model.queue,
                    id: \.id,
                    currentIndex: Binding(get: { model.currentIndex }, set: { model.goTo($0) }),
                    sideInset: 0
                ) { entry in
                    IMRemoteImage(
                        url: entry.track.coverURL,
                        size: proxy.size.width,
                        cornerRadius: 0,
                        fallback: {
                            IMSkeleton.rect(width: proxy.size.width, height: proxy.size.width, cornerRadius: 0)
                        }
                    )
                }
                .frame(height: proxy.size.width)
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }

    // MARK: - Loading layout

    /// The loading state IS the real player layout: `playerScreen` rendered from
    /// a placeholder track (a plain cover block plus the live controls), then
    /// redacted and shimmered. No separate skeleton twin to keep in sync — the
    /// shimmer sweeps the finished silhouette. Disabled so the redacted
    /// controls don't take taps while the catalog scans.
    private var loadingLayout: some View {
        GeometryReader { proxy in
            playerScreen(proxy: proxy, track: Self.placeholderTrack) {
                Rectangle()
                    .fill(IMTheme.separator)
                    .frame(width: proxy.size.width, height: proxy.size.width)
            }
            .redacted(reason: .placeholder)
            .imShimmer()
            .disabled(true)
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }

    /// Shared player-screen recipe: the square cover (a live carousel or a
    /// loading block) atop the flat controls band, top-aligned with a bottom
    /// spacer that reserves the FAB zone below. `track` supplies the band's
    /// meta/scrubber — the placeholder track while loading.
    @ViewBuilder
    private func playerScreen<Cover: View>(
        proxy: GeometryProxy,
        track: MusicTrack?,
        @ViewBuilder cover: () -> Cover
    ) -> some View {
        VStack(spacing: 0) {
            cover()

            if let track {
                MusicPlayerControls(model: model, track: track)
                    .background(IMTheme.Surface.primary)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, edgeGap(proxy) + IMFloatingActionButton.diameter)
    }

    // MARK: - Empty layout

    /// Shown when the scan finds no MP3s. The FAB still switches to the
    /// (empty) library or exits.
    private var emptyLayout: some View {
        IMEmptyState(
            "No Music",
            systemImage: "music.note",
            description: "Add MP3 files to the app's Audio folder to build your library."
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Track meta + transport + scrubber — the player screen's flat band, and the
/// card-framed controls pinned under the queue sheet.
struct MusicPlayerControls: View {
    let model: MusicModel
    /// The track the meta and scrubber show — the placeholder while loading.
    let track: MusicTrack

    /// Tight title↔artist spacing in the track meta — deliberately below
    /// `Spacing.xs` (4) so the two lines read as one stacked label.
    private static let trackMetaSpacing: CGFloat = 2

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            trackMeta
            transportRow
            scrubber
        }
        .padding(IMTheme.Spacing.md)
        .frame(maxWidth: .infinity)
    }

    private var trackMeta: some View {
        VStack(spacing: Self.trackMetaSpacing) {
            Text(track.title)
                .font(.title2.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
                .lineLimit(1)
            Text(track.artist)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }

    private var transportRow: some View {
        HStack(spacing: 0) {
            IMIconButton(
                systemImage: "shuffle",
                active: model.isShuffling,
                accessibilityLabel: "Shuffle"
            ) {
                model.toggleShuffle()
            }
            Spacer()
            IMIconButton(
                systemImage: "backward.fill",
                accessibilityLabel: "Previous"
            ) {
                model.previous()
            }
            .disabled(!model.canGoBack)
            Spacer()

            IMToolbarButton(
                systemImage: model.isPlaying ? "pause.fill" : "play.fill",
                size: .prominent,
                accessibilityLabel: model.isPlaying ? "Pause" : "Play"
            ) {
                model.togglePlay()
            }

            Spacer()
            IMIconButton(
                systemImage: "forward.fill",
                accessibilityLabel: "Next"
            ) {
                model.next()
            }
            .disabled(!model.canGoForward)
            Spacer()
            IMIconButton(
                systemImage: "repeat",
                active: model.repeatMode != .off,
                badge: model.repeatMode == .one ? .count(1) : nil,
                accessibilityLabel: "Repeat"
            ) {
                model.cycleRepeat()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    private var scrubber: some View {
        IMSlider(
            value: Binding(get: { model.currentTime }, set: { model.seek(to: $0) }),
            in: 0...track.durationSeconds,
            leading: .text(musicTimeLabel(seconds: model.currentTime)),
            trailing: .text("-\(musicTimeLabel(seconds: max(0, track.durationSeconds - model.currentTime)))")
        )
    }
}
