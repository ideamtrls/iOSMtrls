import SwiftUI

/// Profile glyph in either a circular or rounded-square silhouette. When `url`
/// resolves, renders the image clipped to the chosen shape. Otherwise renders
/// the initials of `name` on a tinted background — the hue is derived from a
/// stable hash of the name so the same person always lands on the same color.
///
/// VoiceOver reads the avatar as one image labeled with `name` — photo or
/// initials alike — whenever `name` has any non-whitespace text.
public struct IMAvatar: View {
    /// Fixed diameter presets — 32/44/64 pt — with a matched initials font
    /// size so the glyph scales with the circle.
    public enum Size: Sendable, Hashable {
        case sm, md, lg

        /// Point diameter of this preset — 32/44/64 pt. Public so callers can
        /// size matching placeholders (skeletons, badges) off the same metric
        /// instead of hard-coding the number.
        public var diameter: CGFloat {
            switch self {
            case .sm: return 32
            case .md: return 44
            case .lg: return 64
            }
        }

        fileprivate var fontSize: CGFloat {
            switch self {
            case .sm: return 13
            case .md: return 17
            case .lg: return 24
            }
        }
    }

    /// Outline silhouette for the avatar. Circles are the default; rounded
    /// squares suit grid and workspace contexts — pass one of the
    /// `IMTheme.Radius` values (`sm`/`md`/`lg`) as the corner radius so square
    /// avatars stay on the system's radius scale.
    public enum Shape: Sendable, Hashable {
        case circle
        case square(cornerRadius: CGFloat)
    }

    /// Image source; `nil` (or a load failure) falls back to initials.
    public let url: URL?
    /// The person's name — the fallback shows the first letter of up to two
    /// of its words ("Christopher Knight" → "CK") and hashes the whole string
    /// for the fill hue. `nil` renders a generic person glyph instead.
    public let name: String?
    /// Diameter preset for the avatar.
    public let size: Size
    /// Silhouette shape. `.circle` is the default; `.square(cornerRadius:)`
    /// suits grid and workspace layouts.
    public let shape: Shape

    // Derived once at init so `body` doesn't re-parse the name and re-hash
    // for the hue on every render.
    private let extractedInitials: String
    private let backgroundHue: Double
    /// `name` when it has any non-whitespace text, else `nil` — the avatar's
    /// accessibility label.
    private let spokenName: String?

    /// Saturation/brightness for the hashed-hue fallback fill — tuned so
    /// every hue lands as a mid-pastel that keeps white initials legible.
    private static let fallbackSaturation: Double = 0.55
    private static let fallbackBrightness: Double = 0.85

    /// Creates an avatar. Pass `url: nil` to always render the initials
    /// fallback; pass `name: nil` for the generic person-glyph fallback.
    /// `name` is the full name the initials are derived from, not the
    /// initials themselves. `shape` controls the clip silhouette: `.circle`
    /// (default) or `.square(cornerRadius:)` for grid/workspace contexts.
    nonisolated public init(url: URL?, name: String? = nil, size: Size = .md, shape: Shape = .circle) {
        self.url = url
        self.name = name
        self.size = size
        self.shape = shape
        self.extractedInitials = Self.extractInitials(name)
        self.backgroundHue = Self.hue(for: name ?? "")
        self.spokenName = name.flatMap { $0.allSatisfy(\.isWhitespace) ? nil : $0 }
    }

    /// A `RoundedRectangle` that represents the chosen shape.
    /// For `.circle`, half-diameter corner radius with `.circular` style
    /// produces a true circle without introducing `AnyShape`.
    private var clipRect: RoundedRectangle {
        switch shape {
        case .circle:
            return RoundedRectangle(cornerRadius: size.diameter / 2, style: .circular)
        case .square(let r):
            return RoundedRectangle(cornerRadius: r, style: .continuous)
        }
    }

    public var body: some View {
        IMAsyncImageContent(url: url) { image in
            image.resizable().scaledToFill()
        } fallback: {
            fallback
        }
        .frame(width: size.diameter, height: size.diameter)
        .clipShape(clipRect)
        .imHairline(clipRect, color: IMTheme.separator)
        // One image element. With a name, it is the label whether the photo or
        // the initials are showing (the initials alone read as letters); with
        // no name, the element keeps whatever its content reports.
        .accessibilityElement(children: .combine)
        .accessibilityLabel(spokenName ?? "", isEnabled: spokenName != nil)
        .accessibilityAddTraits(.isImage)
    }

    @ViewBuilder
    private var fallback: some View {
        ZStack {
            clipRect.fill(Color(
                hue: backgroundHue,
                saturation: Self.fallbackSaturation,
                brightness: Self.fallbackBrightness
            ))
            if extractedInitials.isEmpty {
                Image(systemName: "person.fill")
                    .font(.system(size: size.fontSize, weight: .semibold))
                    .foregroundStyle(.white)
            } else {
                Text(extractedInitials)
                    .font(.system(size: size.fontSize, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
    }

    /// Take the first character of up to two whitespace-separated words.
    /// "Christopher Knight" → "CK", "Jane" → "J", "" → "".
    nonisolated static func extractInitials(_ raw: String?) -> String {
        guard let raw, !raw.isEmpty else { return "" }
        let parts = raw.split(whereSeparator: { $0.isWhitespace })
        let chars = parts.prefix(2).compactMap { $0.first.map(Character.init) }
        return String(chars).uppercased()
    }

    /// Stable hue in [0,1) derived from the raw string. Same string always
    /// maps to the same hue so the same person lands on the same color.
    nonisolated static func hue(for raw: String) -> Double {
        var hash: UInt64 = 5381
        for scalar in raw.unicodeScalars {
            hash = ((hash << 5) &+ hash) &+ UInt64(scalar.value)
        }
        return Double(hash % 360) / 360.0
    }
}

// MARK: - Previews

struct AvatarPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // All three sizes largest → smallest, initials fallback.
            HStack(spacing: IMTheme.Spacing.lg) {
                IMAvatar(url: nil, name: "Jane Doe", size: .lg)
                IMAvatar(url: nil, name: "Jane Doe", size: .md)
                IMAvatar(url: nil, name: "Jane Doe", size: .sm)
            }
            // Shape axis at .lg: circle, then rounded squares from largest to
            // smallest corner radius.
            HStack(spacing: IMTheme.Spacing.lg) {
                IMAvatar(url: nil, name: "Jane Doe", size: .lg, shape: .circle)
                IMAvatar(url: nil, name: "Jane Doe", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.lg))
                IMAvatar(url: nil, name: "Jane Doe", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.md))
                IMAvatar(url: nil, name: "Jane Doe", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.sm))
            }
            // Fallback variants: hashed-hue initials, person glyph, remote URL.
            HStack(spacing: IMTheme.Spacing.lg) {
                IMAvatar(url: nil, name: "Christopher Knight")
                IMAvatar(url: nil)
                IMAvatar(
                    url: URL(string: "https://example.com/avatar.png"),
                    name: "Jane Doe"
                )
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMAvatar") {
    AvatarPreviewContent()
}

#Preview("IMAvatar · Dark") {
    AvatarPreviewContent()
        .preferredColorScheme(.dark)
}
