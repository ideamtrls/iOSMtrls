import SwiftUI
import iOSMtrls

/// The Music scene's artwork pieces: the backdrop fallback, the square art
/// card, the cover thumbnail, and the now-playing marks — the tint, the
/// speaker mark and the badge that carries it on an art card.

// MARK: - Backdrop fallback

/// What a page's art backdrop shows while its art loads, or when there's
/// none: a dark neutral, so the white art text over it holds its contrast
/// in both modes.
let musicBackdropFallback = Color(white: 0.2)

// MARK: - Art card

/// Album or artist art as a square card: as wide as it's offered (callers
/// set it in the page gutter, so it runs the container's width less two
/// `lg` gutters), radius `lg`, the low elevation, and hard edges. The page
/// surface shows while the art loads, or when there's none. Decorative: the
/// name beside it says what it is.
struct MusicArtCard: View {
    let url: URL?

    var body: some View {
        IMRemoteImage(url: url, cornerRadius: IMTheme.Radius.lg) {
            IMTheme.Surface.page
        }
        .aspectRatio(1, contentMode: .fit)
        .imElevation(.low)
    }
}

// MARK: - Thumbnail

/// A cover thumbnail: the `music.note` glyph while there's no art, and
/// decorative, since the row beside it names the track.
struct MusicThumb: View {
    let url: URL?
    var size: CGFloat = musicThumbSize

    var body: some View {
        IMRemoteImage(
            url: url,
            size: size,
            cornerRadius: IMTheme.Radius.sm,
            fallbackSystemImage: "music.note"
        )
    }
}

// MARK: - Now playing

/// The now-playing tint: the now-playing title, the speaker mark, and the
/// Shuffle and Repeat on-states on frosted surfaces, where the stock accent
/// fails contrast. `#004A99` in light mode, `#6CB0FF` in dark: over the
/// darkest cover, the light tint holds 4.5:1 as a title on the frosted
/// highlight and 3:1 as a glyph on the frosted fill.
let musicNowPlayingTint = Color(uiColor: UIColor { trait in
    trait.userInterfaceStyle == .dark
        ? UIColor(red: 0x6C / 255, green: 0xB0 / 255, blue: 0xFF / 255, alpha: 1)
        : UIColor(red: 0x00 / 255, green: 0x4A / 255, blue: 0x99 / 255, alpha: 1)
})

/// The now-playing mark: `speaker.wave.2.fill` at `size` points, in the
/// now-playing tint. Decorative: the playing entry says "Now playing" to
/// VoiceOver itself.
struct MusicSpeakerMark: View {
    var size: CGFloat = 18

    var body: some View {
        Image(systemName: "speaker.wave.2.fill")
            .font(.system(size: size))
            .foregroundStyle(musicNowPlayingTint)
            .accessibilityHidden(true)
    }
}

/// The playing entry's badge on its art card: an 18 pt speaker mark in a
/// 32 pt `Surface.primary` circle with the low elevation. Callers set it
/// in the card's top-trailing corner, inset `md`. Decorative, like the mark.
struct MusicNowPlayingBadge: View {
    /// The circle's diameter.
    private static let diameter: CGFloat = 32

    var body: some View {
        MusicSpeakerMark()
            .frame(width: Self.diameter, height: Self.diameter)
            .background(IMTheme.Surface.primary, in: Circle())
            .imElevation(.low)
            .accessibilityHidden(true)
    }
}

// MARK: - Previews

#Preview("Art card and badge") {
    MusicArtCard(url: MusicCatalog.site().artist("american-food")?.imageURL)
        .overlay(alignment: .topTrailing) {
            MusicNowPlayingBadge()
                .padding(IMTheme.Spacing.md)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity)
        .background(IMTheme.Surface.page)
}
