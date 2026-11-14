import SwiftUI

/// Square art at thumbnail size, the leading picture of a track, episode, or
/// album row. Loads through `IMRemoteImage` and its image pipeline, clips to
/// the inherited small radius, and shows a muted placeholder glyph while the
/// art loads, when it fails, or when `url` is `nil`.
///
/// `size` defaults to the medium avatar's diameter, so thumbnails and avatars
/// line up down a list's leading edge.
///
/// ```swift
/// IMListRow(title: track.title, subtitle: track.album, leading: {
///     IMArtThumbnail(url: track.artURL, fallbackSystemImage: "music.note")
/// })
/// ```
///
/// Decorative unless given an `accessibilityLabel`: the row beside it
/// usually names what it shows.
public struct IMArtThumbnail<Fallback: View>: View {
    /// Art source; `nil` renders the fallback immediately.
    public let url: URL?
    /// Edge length of the square, in points.
    public let size: CGFloat
    /// What VoiceOver reads for the art. `nil` marks it decorative, hidden
    /// from VoiceOver.
    public let accessibilityLabel: String?
    /// View rendered while loading, on failure, or when `url` is `nil`.
    public let fallback: Fallback

    @Environment(\.imTokens) private var tokens

    /// Creates a thumbnail with a fully custom fallback view, proposed the
    /// whole square. The `fallback` builder runs once, here, and the built
    /// view is stored. `accessibilityLabel` describes the art; `nil` hides it
    /// from VoiceOver as decorative.
    public init(
        url: URL?,
        size: CGFloat = IMAvatar.Size.md.diameter,
        accessibilityLabel: String? = nil,
        @ViewBuilder fallback: () -> Fallback
    ) {
        self.url = url
        self.size = size
        self.accessibilityLabel = accessibilityLabel
        self.fallback = fallback()
    }

    public var body: some View {
        IMRemoteImage(
            url: url,
            size: size,
            cornerRadius: tokens.radius.sm,
            accessibilityLabel: accessibilityLabel
        ) {
            fallback
        }
    }
}

extension IMArtThumbnail where Fallback == IMRemoteImageFallback {
    /// Creates a thumbnail whose fallback is `fallbackSystemImage`, a muted
    /// SF Symbol centered in the square. `accessibilityLabel` describes the
    /// art; `nil` hides it from VoiceOver as decorative.
    public init(
        url: URL?,
        size: CGFloat = IMAvatar.Size.md.diameter,
        fallbackSystemImage: String = "photo",
        accessibilityLabel: String? = nil
    ) {
        self.init(
            url: url,
            size: size,
            accessibilityLabel: accessibilityLabel,
            fallback: { IMRemoteImageFallback(systemImage: fallbackSystemImage) }
        )
    }
}

// MARK: - Previews

struct ArtThumbnailPreviewContent: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            // nil URL — the default "photo" glyph.
            IMArtThumbnail(url: nil)
            // nil URL — a custom glyph, larger.
            IMArtThumbnail(url: nil, size: 64, fallbackSystemImage: "music.note")
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMArtThumbnail") {
    ArtThumbnailPreviewContent()
}

#Preview("IMArtThumbnail · Dark") {
    ArtThumbnailPreviewContent()
        .preferredColorScheme(.dark)
}
