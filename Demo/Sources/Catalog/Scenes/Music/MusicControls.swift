import SwiftUI
import iOSMtrls

/// The playback controls on a frosted card: the track's title over
/// "Artist · Album", the scrubber, then one row of Shuffle · Previous ·
/// Play/Pause · Next · Repeat. The Player places it with
/// `musicControlsPlacement()`, and the FAB menu shows the same view as the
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
        .imCard(fill: .frosted)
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
                .foregroundStyle(IMTheme.Frosted.secondaryText)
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
    /// like the slider's `.text` decorations, in the frosted secondary text
    /// colour, which holds its contrast on the glass.
    private func scrubber(_ track: MusicTrack) -> some View {
        let duration = track.durationSeconds
        let elapsed = musicTimeLabel(seconds: model.currentTime)
        return IMSlider(
            value: Binding(get: { model.currentTime }, set: model.seek),
            in: 0...max(duration, 1),
            accessibilityValue: "\(elapsed) of \(musicTimeLabel(seconds: duration))",
            accessibilityLabel: "Track position"
        ) {
            readout(elapsed)
        } trailing: {
            readout("−" + musicTimeLabel(seconds: max(0, duration - model.currentTime)))
        }
    }

    private func readout(_ time: String) -> some View {
        Text(time)
            .font(IMTheme.Typography.caption.monospacedDigit())
            .foregroundStyle(IMTheme.Frosted.secondaryText)
    }

    // MARK: - Transport

    /// Shuffle · Previous · Play/Pause · Next · Repeat, centred, `lg` apart.
    /// Play/Pause is the large button. Previous and Next grey out at the
    /// queue's ends unless Repeat All wraps; Shuffle and Repeat show their
    /// on state in the now-playing tint.
    private var transport: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle") {
                model.toggleShuffle()
            }
            .accessibilityValue(model.isShuffling ? "On" : "Off")
            .musicOnState(model.isShuffling)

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

            IMIconButton(systemImage: model.repeatMode.systemImage, accessibilityLabel: "Repeat") {
                model.cycleRepeat()
            }
            .accessibilityValue(model.repeatMode.spokenValue)
            .musicOnState(model.repeatMode != .off)
        }
    }
}

// MARK: - Placement

extension View {
    /// Places the controls card where the FAB menu shows it: `lg` from the
    /// sides, and its bottom edge where a stock `IMActionGrid` puts the
    /// bottom of the row above its one tile row, `xxl` + a tile + `md` above
    /// the safe-area bottom. The tile height is fixed, so the two edges stay
    /// together at every text size.
    func musicControlsPlacement() -> some View {
        modifier(MusicControlsPlacement())
    }
}

/// The placement's spacing comes from the environment's tokens, as
/// `IMActionGrid`'s does, so the two edges stay together under an
/// `.imTokens` override too.
private struct MusicControlsPlacement: ViewModifier {
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, tokens.spacing.lg)
            .padding(
                .bottom,
                tokens.spacing.xxl + IMTheme.ActionGrid.tileHeight + tokens.spacing.md
            )
    }
}

// MARK: - On state

private extension View {
    /// Paints an `IMIconButton`'s glyph in the now-playing tint while `isOn`.
    /// `IMIconButton` draws its glyph in a fixed colour, so the tint goes on
    /// top, kept to the glyph's own pixels; the button's size, hit area and
    /// press dimming are unchanged.
    func musicOnState(_ isOn: Bool) -> some View {
        overlay {
            if isOn {
                musicNowPlayingTint
                    .blendMode(.sourceAtop)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .compositingGroup()
    }
}

// MARK: - Previews

#Preview("Controls card") {
    let model = MusicModel()
    ZStack {
        MusicCoverImage(cover: model.cover(model.currentAlbum?.id), url: model.currentAlbum?.coverURL, cornerRadius: 0) {
            IMRemoteImageFallback(systemImage: "photo")
        }
        .imArtBackdrop()
        MusicControlsCard(model: model)
            .musicControlsPlacement()
            .frame(maxHeight: .infinity, alignment: .bottom)
    }
    .task { await model.load() }
}
