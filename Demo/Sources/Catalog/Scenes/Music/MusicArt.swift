import SwiftUI
import iOSMtrls

/// The Music scene's artwork pieces: the album cover image, the art card,
/// the cover thumbnail, and the now-playing marks — the speaker mark
/// and the badge that carries it on an art card.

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

/// Where an album's art loads from: `url` (the project photo) until the
/// model has read the `cover` embedded in the album's MP3s; nothing once it
/// has, or under `-demoArt`, which `MusicArtFallback` draws instead.
@MainActor func musicArtURL(_ url: URL?, cover: UIImage?) -> URL? {
    cover == nil && musicSolidArt == nil ? url : nil
}

/// What an album's art shows in place of a loaded image: the solid color
/// under `-demoArt`, the embedded `cover` once the model has read it, else
/// `placeholder` while the image at the art's URL loads.
struct MusicArtFallback<Placeholder: View>: View {
    let cover: UIImage?
    let placeholder: Placeholder

    init(cover: UIImage?, @ViewBuilder placeholder: () -> Placeholder) {
        self.cover = cover
        self.placeholder = placeholder()
    }

    var body: some View {
        if let solid = musicSolidArt {
            solid
        } else if let cover {
            Image(uiImage: cover)
                .resizable()
                .scaledToFill()
        } else {
            placeholder
        }
    }
}

/// An album's art, or an artist's photo, in `IMRemoteImage`'s frame and
/// clip, loading from `musicArtURL` with `MusicArtFallback` in its place:
/// the substrate of the scene's backdrops and art rows.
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
        IMRemoteImage(url: musicArtURL(url, cover: cover), size: size, cornerRadius: cornerRadius) {
            MusicArtFallback(cover: cover) { fallback }
        }
    }
}

// MARK: - Art card

/// Album or artist art as an `IMArtCard`: as wide as it's offered (callers
/// set it in the page gutter, so it runs the container's width less two
/// `lg` gutters), `aspectRatio` (width over height) of that tall — square
/// for an album, the photo's own shape for an artist, so the whole photo
/// shows. An album passes its embedded `cover` too, which shows once it's
/// read. The page surface shows while the art loads, or when there's none.
/// Decorative: the name beside it says what it is.
struct MusicArtCard: View {
    let url: URL?
    var cover: UIImage?
    var aspectRatio: CGFloat = 1

    var body: some View {
        IMArtCard(url: musicArtURL(url, cover: cover), aspectRatio: aspectRatio) {
            MusicArtFallback(cover: cover) { IMTheme.Surface.page }
        }
    }
}

// MARK: - Thumbnail

/// A cover thumbnail, an `IMArtThumbnail`: the embedded `cover` once it's
/// read, else the image at `url`, with the `music.note` glyph while there's
/// no art; decorative, since the row beside it names the track.
struct MusicThumb: View {
    let url: URL?
    var cover: UIImage?
    var size: CGFloat = musicThumbSize

    var body: some View {
        IMArtThumbnail(url: musicArtURL(url, cover: cover), size: size) {
            MusicArtFallback(cover: cover) { IMRemoteImageFallback(systemImage: "music.note") }
        }
    }
}

// MARK: - Now playing

/// The now-playing mark: `speaker.wave.2.fill` at `size` points, in
/// `IMTheme.Frosted.tint`. Decorative: the playing entry says "Now playing" to
/// VoiceOver itself.
struct MusicSpeakerMark: View {
    var size: CGFloat = 18

    var body: some View {
        Image(systemName: "speaker.wave.2.fill")
            .font(.system(size: size))
            .foregroundStyle(IMTheme.Frosted.tint)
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
