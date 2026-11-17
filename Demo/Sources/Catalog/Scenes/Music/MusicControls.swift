import SwiftUI
import iOSMtrls

/// The playback controls on a card: the track's title over
/// "Artist · Album", the scrubber, then one row of Shuffle · Previous ·
/// Play/Pause · Next · Repeat. The Player places it with
/// `musicControlsPlacement()`, frosted over the cover's backdrop, and the FAB
/// menu shows the same view, solid like everything in the remote, as the
/// first row of its stock `IMActionGrid`; both put its bottom edge at the
/// same place, so opening the menu on the Player leaves the controls where
/// they were.
///
/// The scrubber is a flat `IMSlider` row that brings its own gutter and the
/// 22 pt above and below it; the title and the transport row take the card's
/// `lg` inset. Until the catalog loads there's no current track, and the card
/// shows a redacted placeholder with its controls off.
struct MusicControlsCard: View {
    let model: MusicModel

    /// Where the scrubber's thumb is while a finger drags it; `nil` when no
    /// drag is under way.
    @State private var scrubPosition: Double?

    /// The track the placeholder card is drawn from.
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

    var body: some View {
        if let track = model.currentTrack {
            card(track)
        } else {
            card(Self.placeholderTrack)
                .redacted(reason: .placeholder)
                .disabled(true)
        }
    }

    private func card(_ track: MusicTrack) -> some View {
        VStack(spacing: 0) {
            heading(track)
                .padding(.horizontal, IMTheme.Spacing.lg)
            scrubber(track)
            transport
        }
        .padding(.top, IMTheme.Spacing.lg)
        .padding(.bottom, IMTheme.Spacing.sm)
        .imCard()
    }

    // MARK: - Heading

    /// The title over "Artist · Album", one line each, 2 pt apart (the list
    /// row's title/subtitle gap). VoiceOver reads the two as one element.
    private func heading(_ track: MusicTrack) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(track.title)
                .font(.title2.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)
            Text(subtitle(track))
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func subtitle(_ track: MusicTrack) -> String {
        guard let album = model.currentAlbum else { return track.artist }
        return "\(track.artist) · \(album.title)"
    }

    // MARK: - Scrubber

    /// Elapsed and remaining time flank the track; VoiceOver reads it as one
    /// adjustable element, "Track position, 1:02 of 3:43". The readouts set
    /// like the slider's `.text` decorations, in `Text.secondary`, which
    /// takes the frosted secondary on the Player's frost. While a finger drags
    /// the thumb, the thumb and readouts follow it and playback carries on;
    /// the release seeks once, to where it let go. A change with no drag
    /// (VoiceOver's adjust) seeks at once.
    private func scrubber(_ track: MusicTrack) -> some View {
        let duration = track.durationSeconds
        let position = scrubPosition ?? model.currentTime
        let elapsed = musicTimeLabel(seconds: position)
        return IMSlider(
            value: Binding(
                get: { scrubPosition ?? model.currentTime },
                set: { time in
                    if scrubPosition == nil { model.seek(to: time) } else { scrubPosition = time }
                }
            ),
            in: 0...max(duration, 1),
            accessibilityValue: "\(elapsed) of \(musicTimeLabel(seconds: duration))",
            accessibilityLabel: "Track position",
            onEditingChanged: scrub
        ) {
            readout(elapsed)
        } trailing: {
            readout("−" + musicTimeLabel(seconds: max(0, duration - position)))
        }
    }

    /// A drag starts holding the thumb where playback is; its end seeks
    /// there once.
    private func scrub(_ isDragging: Bool) {
        if isDragging {
            scrubPosition = model.currentTime
        } else if let target = scrubPosition {
            scrubPosition = nil
            model.seek(to: target)
        }
    }

    private func readout(_ time: String) -> some View {
        Text(time)
            .font(IMTheme.Typography.caption.monospacedDigit())
            .foregroundStyle(IMTheme.Text.secondary)
    }

    // MARK: - Transport

    /// Shuffle · Previous · Play/Pause · Next · Repeat, centred, `lg` apart.
    /// Play/Pause is the large button. Previous and Next grey out at the
    /// queue's ends unless Repeat All wraps; Shuffle and Repeat are on
    /// (`isOn`) while shuffling or repeating, in the tint for the card's look.
    private var transport: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "shuffle", isOn: model.isShuffling, accessibilityLabel: "Shuffle") {
                model.toggleShuffle()
            }

            IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous") {
                model.previous()
            }
            .disabled(!model.canGoBack)

            IMIconButton(
                systemImage: model.isPlaying ? "pause.fill" : "play.fill",
                size: .large,
                accessibilityLabel: model.isPlaying ? "Pause" : "Play"
            ) {
                model.togglePlay()
            }

            IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next") {
                model.next()
            }
            .disabled(!model.canGoForward)

            IMIconButton(
                systemImage: model.repeatMode.systemImage,
                isOn: model.repeatMode != .off,
                accessibilityLabel: "Repeat"
            ) {
                model.cycleRepeat()
            }
            .accessibilityValue(model.repeatMode.spokenValue)
        }
    }
}

// MARK: - Placement

extension View {
    /// Places the controls card where the FAB menu shows it: the grid's side
    /// inset from the sides, and its bottom edge where a stock `IMActionGrid`
    /// puts the bottom of the row above its one tile row
    /// (`tokens.actionGrid.rowBottom(1)`). The tile height is fixed, so the
    /// two edges stay together at every text size.
    func musicControlsPlacement() -> some View {
        modifier(MusicControlsPlacement())
    }
}

/// The placement reads the grid's metrics from the environment's tokens, as
/// `IMActionGrid` does, so the two edges stay together under an `.imTokens`
/// override too.
private struct MusicControlsPlacement: ViewModifier {
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, tokens.actionGrid.sideInset)
            .padding(.bottom, tokens.actionGrid.rowBottom(1))
    }
}

// MARK: - Previews

#Preview("Controls card") {
    let model = MusicModel()
    MusicControlsCard(model: model)
        .musicControlsPlacement()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .imArtBackdrop {
            MusicCoverImage(cover: model.cover(model.currentAlbum?.id), url: model.currentAlbum?.coverURL, cornerRadius: 0) {
                Color.clear
            }
        }
    .task { await model.load() }
}
