import SwiftUI
import iOSMtrls

/// The Player root view. The current cover, blurred under the page wash,
/// fills the screen behind a column that doesn't scroll: the page header, a
/// bound IMCardStack of the queue's covers in the room left over, the
/// track's title and artist, the scrubber, the transport row and the volume
/// slider, ending `musicFabClearance` above the bottom so the FAB has room.
/// A left swipe on the top cover skips to the next entry and a right swipe
/// brings the previous one back; the transport buttons step the stack the
/// same way.
///
/// While the scan runs, the same column is drawn from a one-entry
/// placeholder queue, redacted and shimmered under the live header, so
/// nothing moves when the library lands. A scan with no songs shows an
/// IMEmptyState under the header.
struct MusicPlayerView: View {
    @Bindable var model: MusicModel

    /// The one entry the loading layout is drawn from.
    private static let placeholderEntry = MusicQueueEntry(track: MusicTrack(
        id: "placeholder",
        title: "Track Title",
        artist: "Artist Name",
        albumID: "",
        trackNumber: 0,
        durationSeconds: 225,
        audioURL: URL(fileURLWithPath: "/dev/null"),
        coverURL: nil
    ))

    var body: some View {
        ZStack {
            backdrop
            VStack(spacing: 0) {
                IMPageHeader("Now Playing")
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .padding(.top, IMTheme.Spacing.lg)
                content
            }
            .padding(.bottom, musicFabClearance)
        }
    }

    /// The current cover, full-bleed under the page wash. An album's tracks
    /// share its cover, so the backdrop dissolves only when the album
    /// changes.
    private var backdrop: some View {
        IMRemoteImage(
            url: model.currentTrack?.coverURL,
            cornerRadius: 0,
            fallback: { IMTheme.Surface.page }
        )
        .imPausedBackdrop(.page, crossfading: model.currentAlbum?.id)
    }

    /// Loading (the placeholder, redacted) → empty (no songs) → the player.
    @ViewBuilder
    private var content: some View {
        if let catalog = model.catalog {
            if catalog.tracks.isEmpty {
                IMEmptyState(
                    "No music",
                    systemImage: "music.note",
                    description: "Songs you add to your library show up here."
                )
                .frame(maxHeight: .infinity)
            } else if let track = model.currentTrack {
                player(queue: model.queue, track: track)
            }
        } else {
            player(queue: [Self.placeholderEntry], track: Self.placeholderEntry.track)
                .redacted(reason: .placeholder)
                .imShimmer()
                .disabled(true)
        }
    }

    /// The column under the header. The sliders are flat rows whose own
    /// insets carry the gutter and the gaps above and below them; everything
    /// else takes the gutter here.
    private func player(queue: [MusicQueueEntry], track: MusicTrack) -> some View {
        VStack(spacing: 0) {
            coverStack(queue)
                .padding(.horizontal, IMTheme.Spacing.lg)
                // Room above for the header, and below for the peeks.
                .padding(.vertical, IMTheme.Spacing.lg)
            trackMeta(track)
                .padding(.horizontal, IMTheme.Spacing.lg)
            scrubber(track)
            transportRow
                .padding(.horizontal, IMTheme.Spacing.lg)
            volume
        }
    }

    // MARK: - Cover

    /// The queue's covers, the current one on top: as large a square as the
    /// room left over allows, centered in it.
    private func coverStack(_ queue: [MusicQueueEntry]) -> some View {
        IMCardStack(
            queue,
            currentIndex: Binding(get: { model.currentIndex }, set: model.goTo),
            wraps: model.wraps
        ) { entry in
            IMRemoteImage(
                url: entry.track.coverURL,
                cornerRadius: IMTheme.Radius.lg,
                fallbackSystemImage: "music.note",
                accessibilityLabel: coverLabel(entry.track)
            )
            .imCard()
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func coverLabel(_ track: MusicTrack) -> String {
        guard let album = model.catalog?.album(track.albumID) else { return "Album cover" }
        return "Album cover, \(album.title)"
    }

    // MARK: - Controls

    private func trackMeta(_ track: MusicTrack) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            Text(track.title)
                .font(.title2.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
            Text(track.artist)
                .font(.body)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Elapsed and remaining time flank the track; VoiceOver reads
    /// "Track position, 1:02 of 3:43".
    private func scrubber(_ track: MusicTrack) -> some View {
        let duration = track.durationSeconds
        let elapsed = musicTimeLabel(seconds: model.currentTime)
        return IMSlider(
            value: Binding(get: { model.currentTime }, set: model.seek),
            in: 0...max(duration, 1),
            leading: .text(elapsed),
            trailing: .text("−" + musicTimeLabel(seconds: max(0, duration - model.currentTime))),
            accessibilityValue: "\(elapsed) of \(musicTimeLabel(seconds: duration))",
            accessibilityLabel: "Track position"
        )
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
            .accessibilityValue(model.isShuffling ? "On" : "Off")
            Spacer()
            IMIconButton(
                systemImage: "backward.fill",
                size: .large,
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
                size: .large,
                accessibilityLabel: "Next"
            ) {
                model.next()
            }
            .disabled(!model.canGoForward)
            Spacer()
            IMIconButton(
                systemImage: model.repeatMode.systemImage,
                active: model.repeatMode != .off,
                accessibilityLabel: "Repeat"
            ) {
                model.cycleRepeat()
            }
            .accessibilityValue(model.repeatMode.spokenValue)
        }
    }

    private var volume: some View {
        IMSlider(
            value: $model.volume,
            in: 0...1,
            leading: .icon("speaker.fill"),
            trailing: .icon("speaker.wave.3.fill"),
            accessibilityLabel: "Volume"
        )
    }
}

// MARK: - Queue sheet controls

/// Track meta + transport + scrubber, the card pinned under the Queue
/// sheet.
struct MusicPlayerControls: View {
    let model: MusicModel
    /// The track the meta and scrubber show.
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
