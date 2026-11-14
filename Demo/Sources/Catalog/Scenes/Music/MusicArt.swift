import SwiftUI
import iOSMtrls

/// The Music scene's artwork pieces: the album cover image, the square art
/// card, the cover thumbnail, and the now-playing marks — the tint, the
/// speaker mark and the badge that carries it on an art card.

// MARK: - Solid art

/// `-demoArt white|black`: every cover and artist photo draws as this color
/// instead, to check what sits on the lightest and darkest art. `nil`
/// otherwise, and always in Release.
@MainActor var musicSolidArt: Color? {
    switch LaunchOptions.demoArt {
    case "white": .white
    case "black": .black
    default: nil
    }
}

// MARK: - Album cover

/// An album's art, or an artist's photo, in `IMRemoteImage`'s frame and
/// clip: `cover`, the art embedded in an album's MP3s, once the model has
/// read it; until then, or when it can't be read, the image at `url` (the
/// project photo), with `fallback` while that loads. Under `-demoArt`, the
/// solid color.
struct MusicCoverImage<Fallback: View>: View {
    let cover: UIImage?
    let url: URL?
    var size: CGFloat?
    let cornerRadius: CGFloat
    let fallback: Fallback

    init(
        cover: UIImage?,
        url: URL?,
        size: CGFloat? = nil,
        cornerRadius: CGFloat,
        @ViewBuilder fallback: () -> Fallback
    ) {
        self.cover = cover
        self.url = url
        self.size = size
        self.cornerRadius = cornerRadius
        self.fallback = fallback()
    }

    var body: some View {
        if let solid = musicSolidArt {
            solid
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            image
        }
    }

    private var image: some View {
        IMRemoteImage(url: cover == nil ? url : nil, size: size, cornerRadius: cornerRadius) {
            if let cover {
                Image(uiImage: cover)
                    .resizable()
                    .scaledToFill()
            } else {
                fallback
            }
        }
    }
}

// MARK: - Art card

/// Album or artist art as a card: as wide as it's offered (callers set it in
/// the page gutter, so it runs the container's width less two `lg`
/// gutters), `aspectRatio` (width over height) of that tall — square for an
/// album, the photo's own shape for an artist, so the whole photo shows —
/// radius `lg`, the low elevation, and hard edges. An album passes its
/// embedded `cover` too, which shows once it's read. The page surface shows
/// while the art loads, or when there's none. Decorative: the name beside it
/// says what it is.
struct MusicArtCard: View {
    let url: URL?
    var cover: UIImage?
    var aspectRatio: CGFloat = 1

    var body: some View {
        MusicCoverImage(cover: cover, url: url, cornerRadius: IMTheme.Radius.lg) {
            IMTheme.Surface.page
        }
        .aspectRatio(aspectRatio, contentMode: .fit)
        .imElevation(.low)
    }
}

// MARK: - Thumbnail

/// A cover thumbnail: the embedded `cover` once it's read, else the image
/// at `url`, with the `music.note` glyph while there's no art; decorative,
/// since the row beside it names the track.
struct MusicThumb: View {
    let url: URL?
    var cover: UIImage?
    var size: CGFloat = musicThumbSize

    var body: some View {
        MusicCoverImage(cover: cover, url: url, size: size, cornerRadius: IMTheme.Radius.sm) {
            IMRemoteImageFallback(systemImage: "music.note")
        }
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
    let artist = MusicCatalog.site().artist("american-food")
    MusicArtCard(url: artist?.imageURL, aspectRatio: artist?.imageAspectRatio ?? 1)
        .overlay(alignment: .topTrailing) {
            MusicNowPlayingBadge()
                .padding(IMTheme.Spacing.md)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity)
        .background(IMTheme.Surface.page)
}
