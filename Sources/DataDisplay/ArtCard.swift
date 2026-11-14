import SwiftUI

/// Art as a card: an album cover, a show's art, or an artist's photo, as wide
/// as it is offered and `aspectRatio` (width over height) of that tall. Loads
/// through `IMRemoteImage` and its image pipeline, clips to the inherited
/// large radius, the card radius, and carries the low elevation. The page
/// color shows while the art loads, when it fails, or when `url` is `nil`.
///
/// ```swift
/// IMArtCard(url: album.coverURL)                       // square
///     .padding(.horizontal, IMTheme.Spacing.lg)
///
/// IMArtCard(url: artist.photoURL, aspectRatio: 3 / 2)  // the photo's shape
/// ```
///
/// Pass the picture's own shape as `aspectRatio` so the whole of it shows.
/// Decorative unless given an `accessibilityLabel`: the title beside it
/// usually names what it shows.
public struct IMArtCard<Fallback: View>: View {
    /// Art source; `nil` renders the fallback immediately.
    public let url: URL?
    /// The card's width over its height. Defaults to `1`, a square.
    public let aspectRatio: CGFloat
    /// What VoiceOver reads for the art. `nil` marks it decorative, hidden
    /// from VoiceOver.
    public let accessibilityLabel: String?
    /// View rendered while loading, on failure, or when `url` is `nil`.
    public let fallback: Fallback

    @Environment(\.imTokens) private var tokens

    /// Creates an art card with a fully custom fallback view, proposed the
    /// card's whole frame. The `fallback` builder runs once, here, and the
    /// built view is stored. `accessibilityLabel` describes the art; `nil`
    /// hides it from VoiceOver as decorative.
    public init(
        url: URL?,
        aspectRatio: CGFloat = 1,
        accessibilityLabel: String? = nil,
        @ViewBuilder fallback: () -> Fallback
    ) {
        self.url = url
        self.aspectRatio = aspectRatio
        self.accessibilityLabel = accessibilityLabel
        self.fallback = fallback()
    }

    public var body: some View {
        IMRemoteImage(
            url: url,
            cornerRadius: tokens.radius.lg,
            accessibilityLabel: accessibilityLabel
        ) {
            fallback
        }
        .aspectRatio(aspectRatio, contentMode: .fit)
        .imElevation(.low)
    }
}

extension IMArtCard where Fallback == Color {
    /// Creates an art card that shows the page color while the art loads,
    /// when it fails, or when `url` is `nil`. `aspectRatio` is the card's
    /// width over its height, `1` for a square. `accessibilityLabel` describes
    /// the art; `nil` hides it from VoiceOver as decorative.
    public init(
        url: URL?,
        aspectRatio: CGFloat = 1,
        accessibilityLabel: String? = nil
    ) {
        self.init(
            url: url,
            aspectRatio: aspectRatio,
            accessibilityLabel: accessibilityLabel,
            fallback: { IMTheme.Surface.page }
        )
    }
}

// MARK: - Previews

struct ArtCardPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // nil URL — the page color, square.
            IMArtCard(url: nil)
                .frame(width: 160)
            // nil URL — a custom fallback, wide.
            IMArtCard(url: nil, aspectRatio: 3 / 2) {
                IMRemoteImageFallback(systemImage: "person.crop.rectangle")
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMArtCard") {
    ArtCardPreviewContent()
}

#Preview("IMArtCard · Dark") {
    ArtCardPreviewContent()
        .preferredColorScheme(.dark)
}
