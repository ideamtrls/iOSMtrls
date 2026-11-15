import SwiftUI

/// Semantic tint axis for `IMTag`. Top-level (rather than nested in `IMTag`)
/// because the tag is generic and Swift can't reference a nested type of a
/// generic without spelling the type arguments — `IMTagTint` keeps
/// annotations like `let tint: IMTagTint` clean.
///
/// A charged tint's wash is its role's color (`IMSemantic`) at a faint
/// opacity. Its label is a text-grade shade of that color, which holds 4.5:1
/// over the wash on the solid card, the page, frost and the tint, in both
/// modes. An app that sets its own color for a role labels the tag in that
/// color, as given.
public enum IMTagTint: Sendable, Hashable {
    /// Primary text on the neutral fill — categories with no semantic charge.
    case neutral
    /// Informational: a blue wash and label — neutral status worth noticing.
    case info
    /// Success: a green wash and label — completed, active, healthy.
    case success
    /// Warning: a yellow wash and label — needs attention, degraded.
    case warning
    /// Destructive: a red wash and label — errors, blocked, removal.
    case destructive

    /// The shared semantic role backing the four charged cases; `nil` for
    /// `.neutral`, which carries no semantic charge and resolves locally.
    /// `wash(_:)` and `labelInk(_:)` resolve the charged cases through it, so
    /// a tag's wash is the same color as every other `IMSemantic` site's.
    var semantic: IMSemantic? {
        switch self {
        case .neutral:     return nil
        case .info:        return .info
        case .success:     return .success
        case .warning:     return .warning
        case .destructive: return .destructive
        }
    }

    // The Tag fill recipe: semantic fills are faint washes of their semantic
    // color, with the opacity tuned per hue so every pill reads at the same
    // perceived strength (yellow needs more wash to register, blue and red
    // less). `.neutral` uses the flat neutral fill, so its value is unused.
    var fillOpacity: Double {
        switch self {
        case .neutral:     return 1
        case .info:        return 0.12
        case .success:     return 0.15
        case .warning:     return 0.18
        case .destructive: return 0.12
        }
    }

    /// The pill's wash: `IMTheme.neutralFill` for `.neutral`, else the role's
    /// color in `semantic` at the tone's `fillOpacity`.
    func wash(_ semantic: IMTokens.Semantic) -> Color {
        guard let role = self.semantic else { return IMTheme.neutralFill }
        return role.color(semantic).opacity(fillOpacity)
    }

    /// The label's ink; `nil` for `.neutral`, whose label is `Text.primary`.
    /// A charged tone whose role keeps its stock color labels in that tone's
    /// text-grade ink (`IMTheme.TagInk`), which holds 4.5:1 over the wash on
    /// every surface a tag stands on; an app's own color for the role labels
    /// it as given.
    func labelInk(_ semantic: IMTokens.Semantic) -> Color? {
        guard let role = self.semantic else { return nil }
        let color = role.color(semantic)
        return color == role.color(IMTokens.Semantic()) ? IMTheme.TagInk.color(role) : color
    }
}

/// Compact rounded pill for status, filters, or categories. Generic over any
/// `Label` view so callers can supply fully custom content while the capsule
/// shape, tint fill, and foreground color remain on-system.
///
/// A charged tint's wash is its role's color at a faint opacity, the color
/// an `IMBanner` of that role carries, and its label a text-grade shade of
/// that color that holds 4.5:1 over the wash on the solid card, the page,
/// frost and the tint, in both modes. An app's own color for a role
/// (`.imTokens { $0.semantic.info = .teal }`) labels the tag in that color,
/// as given; its contrast is the app's to check.
///
/// The tag's wash — its tint color, or the neutral fill — follows the app's
/// surface setting (`IMTokens.surfaceFill`): in a solid app, or under Reduce
/// Transparency, the wash alone is the pill; in a frosted app it lies over a
/// frosted pill, with the frosted edge, on the backdrop layer, and over the
/// tint (`IMTheme.Frosted.embeddedFill`) when the tag sits on frost — a card
/// or a sheet.
///
/// The pill is always one line at its ideal width — it never wraps or
/// compresses, at any text size. A row holding several tags should wrap
/// itself at large sizes (an ``IMFlowLayout``, or a `ViewThatFits` falling
/// back to a vertical stack) rather than rely on the tags to shrink.
///
/// Use the `@ViewBuilder label` init for custom content:
/// ```swift
/// IMTag(tint: .success) { MyCustomView() }
/// ```
///
/// Use the string convenience init for the standard icon + text layout:
/// ```swift
/// IMTag("Active", systemImage: "checkmark", tint: .success)
/// ```
///
/// Shadows no SwiftUI type — `IMTag` is not in the SwiftUI namespace.
public struct IMTag<Label: View>: View {
    /// Nested spelling of `IMTagTint` for contexts where `IMTag`'s generic
    /// parameter is known.
    public typealias Tint = IMTagTint

    /// Semantic tint driving the capsule fill and foreground color.
    public let tint: Tint
    /// Caller-supplied label content rendered inside the capsule.
    @ViewBuilder public let label: Label

    @Environment(\.imTokens) private var tokens

    /// Creates a tag with a fully custom label view. The capsule shape, tint
    /// fill, and foreground are applied by the generic body; the label supplies
    /// only the content.
    public init(tint: Tint = .neutral, @ViewBuilder label: () -> Label) {
        self.tint = tint
        self.label = label()
    }

    // The tint resolves both colors against the inherited `\.imTokens`
    // semantic set, so overrides flow through.
    private var foreground: AnyShapeStyle {
        guard let ink = tint.labelInk(tokens.semantic) else { return AnyShapeStyle(IMTheme.Text.primary) }
        return AnyShapeStyle(ink)
    }

    private var fill: Color {
        tint.wash(tokens.semantic)
    }

    public var body: some View {
        label
            .foregroundStyle(foreground)
            // A pill never wraps: one line, at its ideal width. In a tight
            // row the neighbors give way (or the caller wraps the row); the
            // label is never hyphenated mid-word.
            .lineLimit(1)
            .padding(.horizontal, tokens.spacing.sm)
            .padding(.vertical, tokens.spacing.xs)
            .background(
                Capsule(style: .continuous).fill(fill)
            )
            .modifier(TagSurface())
            .fixedSize(horizontal: true, vertical: false)
    }
}

/// What the tag's wash sits on, in the look the app's surface setting gives
/// it: nothing when solid, the wash alone being the pill; otherwise the
/// frosted recipe with no shadow, so the wash lies over a frosted pill on the
/// backdrop layer and over the tint on frost.
private struct TagSurface: ViewModifier {
    @Environment(\.imSurfaceLook) private var look

    @ViewBuilder
    func body(content: Content) -> some View {
        if look == .solid {
            content
        } else {
            content.imElevatedSurface(Capsule(style: .continuous), elevation: .none)
        }
    }
}

// MARK: - String convenience

/// Concrete label used by the string + system-image convenience init. Renders
/// an optional SF Symbol followed by a text string at caption-semibold weight.
public struct IMTagStringLabel: View {
    /// Text rendered after the optional symbol.
    let text: String
    /// Optional SF Symbol name rendered before the text.
    let systemImage: String?

    @Environment(\.imTokens) private var tokens

    /// Creates the standard icon + text tag label. Not for direct construction
    /// — reach for `IMTag(_:systemImage:tint:)`, which builds it for you.
    nonisolated init(text: String, systemImage: String? = nil) {
        self.text = text
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(spacing: tokens.spacing.xs) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(tokens.typography.caption.weight(.semibold))
            }
            Text(text)
                .font(tokens.typography.caption.weight(.semibold))
        }
    }
}

extension IMTag where Label == IMTagStringLabel {
    /// Creates a tag with the standard icon + text layout — an optional SF
    /// Symbol followed by caption-semibold text. Use the `@ViewBuilder label`
    /// init when the pill needs anything beyond that layout.
    nonisolated public init(_ text: String, systemImage: String? = nil, tint: Tint = .neutral) {
        self.tint = tint
        self.label = IMTagStringLabel(text: text, systemImage: systemImage)
    }
}

// MARK: - Previews

struct TagPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMTag("Neutral", tint: .neutral)
            IMTag("Info", systemImage: "info.circle", tint: .info)
            IMTag("Active", systemImage: "checkmark", tint: .success)
            IMTag("Pending", systemImage: "clock", tint: .warning)
            IMTag("Failed", systemImage: "xmark.octagon", tint: .destructive)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMTag") {
    TagPreviewContent()
}

#Preview("IMTag · Dark") {
    TagPreviewContent()
        .preferredColorScheme(.dark)
}
