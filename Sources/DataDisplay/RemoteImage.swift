import SwiftUI

/// Async-loaded image with a rounded shape and a fallback view for the
/// loading/error states. Loads through the internal image pipeline — a
/// decoded-image memory cache over `URLSession.shared`, so `URLCache` still
/// applies — and renders a cached image on its first frame.
///
/// Pass `size:` for a square thumbnail or cover. Leave it out and the image
/// fills whatever frame it is given, like a resizable `Image` — any width
/// and height:
///
/// ```swift
/// IMRemoteImage(url: photo.url)
///     .frame(width: 320, height: 180)
///
/// IMRemoteImage(url: post.imageURL)       // full width, 4:3
///     .aspectRatio(4 / 3, contentMode: .fit)
/// ```
///
/// Like any flexible view, a sizeless image needs its frame from outside — a
/// height or aspect ratio in a vertical stack or scroll view, a cell in a
/// grid.
///
/// `contentMode` defaults to `.fill` so thumbnails and covers crop to the
/// frame without letterboxing. Pass `.fit` explicitly when letterbox behavior
/// is genuinely needed.
///
/// Pass `accessibilityLabel` to describe the picture: VoiceOver then reads the
/// whole frame — loaded image or fallback — as one labeled image. Left `nil`,
/// the image is treated as decorative and hidden from VoiceOver.
public struct IMRemoteImage<Fallback: View>: View {
    /// Image source; `nil` renders the fallback immediately.
    public let url: URL?
    /// Edge length of a square frame, in points; `nil` fills the frame the
    /// image is given.
    public let size: CGFloat?
    /// Corner radius for the clip shape; `nil` defaults to the inherited
    /// small-radius token.
    public let cornerRadius: CGFloat?
    /// How the loaded image fills the frame. Defaults to `.fill`.
    public let contentMode: ContentMode
    /// What VoiceOver reads for the image. `nil` marks it decorative, hidden
    /// from VoiceOver.
    public let accessibilityLabel: String?
    /// View rendered while loading, on failure, or when `url` is `nil`.
    public let fallback: Fallback

    @Environment(\.imTokens) private var tokens

    /// Creates a remote image with a fully custom fallback view, proposed the
    /// image's whole frame. The `fallback` builder runs once, here, and the
    /// built view is stored. `size` makes a square; `nil` fills the frame the
    /// image is given. `accessibilityLabel` describes the picture; `nil` hides
    /// it from VoiceOver as decorative.
    public init(
        url: URL?,
        size: CGFloat? = nil,
        cornerRadius: CGFloat? = nil,
        contentMode: ContentMode = .fill,
        accessibilityLabel: String? = nil,
        @ViewBuilder fallback: () -> Fallback
    ) {
        self.url = url
        self.size = size
        self.cornerRadius = cornerRadius
        self.contentMode = contentMode
        self.accessibilityLabel = accessibilityLabel
        self.fallback = fallback()
    }

    public var body: some View {
        // The clear base takes the frame — `size` square, or whatever the
        // caller proposes — and the image or fallback is laid over it, so a
        // `.fill` image overflowing one axis can't grow the frame; the clip
        // trims the overflow.
        Color.clear
            .overlay {
                IMAsyncImageContent(url: url) { img in
                    img.resizable()
                        .aspectRatio(contentMode: contentMode)
                } fallback: {
                    fallback
                }
            }
            .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius ?? tokens.radius.sm, style: .continuous))
        // One image element whatever is showing: labeled when the caller
        // describes it, otherwise decorative and hidden.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel ?? "")
        .accessibilityAddTraits(.isImage)
        .accessibilityHidden(accessibilityLabel == nil)
    }
}

extension IMRemoteImage where Fallback == IMRemoteImageFallback {
    /// Default fallback: a muted SF Symbol glyph centered in the frame.
    /// `size` makes a square; `nil` fills the frame the image is given.
    /// `cornerRadius: nil` defaults to the inherited small-radius token.
    /// `contentMode` defaults to `.fill`; pass `.fit` for letterbox behavior.
    /// `accessibilityLabel` describes the picture; `nil` hides it from
    /// VoiceOver as decorative.
    public init(
        url: URL?,
        size: CGFloat? = nil,
        cornerRadius: CGFloat? = nil,
        contentMode: ContentMode = .fill,
        fallbackSystemImage: String = "photo",
        accessibilityLabel: String? = nil
    ) {
        self.init(
            url: url,
            size: size,
            cornerRadius: cornerRadius,
            contentMode: contentMode,
            accessibilityLabel: accessibilityLabel,
            fallback: { IMRemoteImageFallback(systemImage: fallbackSystemImage) }
        )
    }
}

/// Default `IMRemoteImage` fallback: a muted SF Symbol glyph centered on a
/// faint secondary wash that fills the image's frame, the glyph sized to half
/// its shorter side.
public struct IMRemoteImageFallback: View {
    /// SF Symbol name for the placeholder glyph.
    public let systemImage: String

    /// Wash behind the placeholder glyph — faint enough to read as an empty
    /// slot, not a filled surface.
    private static let placeholderFillOpacity: Double = 0.1

    /// Creates the default placeholder with the given SF Symbol.
    nonisolated public init(systemImage: String) {
        self.systemImage = systemImage
    }

    public var body: some View {
        GeometryReader { proxy in
            Image(systemName: systemImage)
                .font(.system(size: min(proxy.size.width, proxy.size.height) * 0.5))
                .foregroundStyle(.secondary)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .background(Color.secondary.opacity(Self.placeholderFillOpacity))
    }
}

// MARK: - Previews

struct RemoteImagePreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // nil URL — default "photo" glyph fallback.
            IMRemoteImage(url: nil, size: 96)
            // nil URL — custom fallback symbol.
            IMRemoteImage(url: nil, size: 96, fallbackSystemImage: "person.crop.square")
            // nil URL — fully custom fallback view.
            IMRemoteImage(url: nil, size: 96) {
                Text("N/A")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.secondary)
                    .frame(width: 96, height: 96)
                    .background(IMTheme.neutralFill)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMRemoteImage") {
    RemoteImagePreviewContent()
}

#Preview("IMRemoteImage · Dark") {
    RemoteImagePreviewContent()
        .preferredColorScheme(.dark)
}
