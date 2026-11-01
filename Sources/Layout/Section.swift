import SwiftUI

/// Titled group surface. Bundles the common pattern of `IMSectionHeader` over a
/// surface-backed content block, with an optional footer caption below.
/// Replaces the hand-rolled `VStack { IMSectionHeader; content; footer }` stack
/// callers were composing in every screen.
///
/// Two styles drive the content-block treatment:
///
/// - `.card` (default) — content goes inside a `.imCard()` (rounded corners,
///   elevation, inset from screen edges). Use for grouped settings, action
///   blocks, structured forms.
/// - `.flat` — content sits on a full-bleed `IMTheme.Surface.primary` fill
///   without rounded corners or elevation, matching the row treatment
///   `IMListRow` uses. Use for prose / reading-style blocks where the card
///   chrome would be visual noise. Like `IMListRow`, the block paints that
///   fill only when standing on the page (`\.imSurfaceStyle == .elevated`);
///   inside a `.imCard()` it paints none and rides on the card's surface.
///
/// The header sits inset from the screen edge (matching `catalogGroup`'s
/// horizontal-inset convention); for `.card` the card stretches full width
/// inside that horizontal padding, while `.flat` extends to the screen edges.
/// Pass `inset: false` to opt out of the header's horizontal padding for
/// full-bleed hosting contexts.
///
/// The `IM` prefix keeps `IMSection` from shadowing SwiftUI's own `Section`.
public struct IMSection<Content: View>: View {
    public enum Style: Sendable {
        case card
        case flat
    }

    public let title: String
    public let footer: String?
    public let inset: Bool
    public let style: Style
    public let elevation: IMElevation
    /// The section's content block, built once at init.
    public let content: Content
    @Environment(\.imTokens) private var tokens

    /// Creates a titled section. `footer` adds a secondary caption below the
    /// content; `style` picks the card or full-bleed flat block; `elevation`
    /// sets the card's shadow (`.none` draws a flat card; the `.flat` style
    /// ignores it); `inset: false` drops the horizontal screen-edge padding.
    /// The `content` builder runs here, so the section stores the built view.
    public init(
        _ title: String,
        footer: String? = nil,
        style: Style = .card,
        elevation: IMElevation = .low,
        inset: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.footer = footer
        self.inset = inset
        self.style = style
        self.elevation = elevation
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: tokens.spacing.md) {
            IMSectionHeader(title)
                .padding(.horizontal, inset ? tokens.spacing.lg : 0)

            contentBlock

            if let footer {
                Text(footer)
                    .font(.footnote)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .padding(.horizontal, inset ? tokens.spacing.lg : 0)
            }
        }
    }

    @ViewBuilder
    private var contentBlock: some View {
        switch style {
        case .card:
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: tokens.blockInsets, elevation: elevation)
                .padding(.horizontal, inset ? tokens.spacing.lg : 0)
        case .flat:
            // Full-bleed surface fill, no rounded corners, no elevation —
            // same treatment IMListRow uses for in-flow reading blocks, and
            // the same nesting contract: no fill inside a card.
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(tokens.spacing.lg)
                .imFlatRowSurface()
        }
    }
}

// MARK: - Previews

struct SectionPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Default card style
            IMSection("Account", footer: "Changes take effect at next sign-in.") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    Text("Display name")
                        .font(.headline)
                    Text("Jane Appleseed")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }

            // Flat style — full-bleed reading block
            IMSection("About", style: .flat) {
                Text("IMSection bundles the IMSectionHeader + card + optional footer pattern into one call.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        .padding(.vertical, IMTheme.Spacing.lg)
    }
}

#Preview("Section") {
    ScrollView {
        SectionPreviewContent()
    }
    .background(IMTheme.Surface.page)
}

#Preview("Section · Dark") {
    ScrollView {
        SectionPreviewContent()
    }
    .background(IMTheme.Surface.page)
    .preferredColorScheme(.dark)
}
