import SwiftUI

/// Titled group surface. Bundles the common pattern of `IMSectionHeader` over a
/// surface-backed content block, with an optional footer caption below.
/// Replaces the hand-rolled `VStack { IMSectionHeader; content; footer }` stack
/// callers were composing in every screen.
///
/// Three styles drive the content-block treatment:
///
/// - `.card` (default) — for block content. The content goes inside a
///   `.imCard()` padded by the block inset (rounded corners, elevation, inset
///   from screen edges). Use for prose in a card, composite blocks, and
///   specimens.
/// - `.flat` — for full-bleed reading blocks. The content sits on a
///   full-bleed fill without rounded corners, elevation or an edge, matching
///   the row treatment `IMListRow` uses, in the look the app's surface
///   setting gives it (`Surface.primary` in a solid app or under Reduce
///   Transparency; frosted, or the tint on frost, in a frosted one). Use for
///   prose / reading-style blocks where the card chrome would be visual
///   noise. Like `IMListRow`, the block paints that fill only when standing
///   on its own (`\.imSurfaceStyle == .elevated`); inside a `.imCard()` it
///   paints none and rides on the card's surface.
/// - `.rows` — for a group of rows. The rows stack bare
///   (`VStack(spacing: 0)`) in a bare `.imCard()` that adds no padding: every
///   row primitive brings the row recipe (`.imRowPadding()`), so row text sits
///   `spacing.lg` inside the card and a one-line row is 64 pt. Put
///   `IMDivider(inset: IMTheme.Spacing.lg)` between rows that want a
///   hairline.
///
/// ```swift
/// IMSection("Ship to", style: .rows, inset: false) {
///     IMTextField(text: $name, placeholder: "Full name")
///     IMDivider(inset: IMTheme.Spacing.lg)
///     IMTextField(text: $street, placeholder: "Street address")
/// }
/// ```
///
/// The header sits inset from the screen edge; for `.card` and `.rows` the card stretches
/// full width inside that horizontal padding, while `.flat` extends to the
/// screen edges.
/// Pass `inset: false` to opt out of the header's horizontal padding for
/// full-bleed hosting contexts.
///
/// The header is a string, or any label through the `header:` builder (an
/// icon beside the title, a count after it), drawn with the section header's
/// treatment either way. The header and footer take their colors from what
/// the section sits on, so on art they read in the art's tone.
///
/// ```swift
/// IMSection(style: .rows, inset: false) {
///     rows
/// } header: {
///     Label("Downloading", systemImage: "arrow.down.circle")
/// }
/// ```
///
/// The `IM` prefix keeps `IMSection` from shadowing SwiftUI's own `Section`.
public struct IMSection<Header: View, Content: View>: View {
    public enum Style: Sendable {
        /// Block content in a card padded by the block inset.
        case card
        /// A reading block on a full-bleed fill, in the look the app's
        /// surface setting gives it.
        case flat
        /// A group of rows, stacked bare in a card that adds no padding.
        case rows
    }

    /// The header's label, built once at init and drawn as an
    /// `IMSectionHeader`.
    public let header: Header
    public let footer: String?
    public let inset: Bool
    public let style: Style
    public let elevation: IMElevation
    /// The section's content block, built once at init.
    public let content: Content
    @Environment(\.imTokens) private var tokens

    /// Creates a section with a custom header label, drawn with the section
    /// header's treatment (`IMSectionHeader`). `footer` adds a secondary
    /// caption below the content; `style` picks the block card, the
    /// full-bleed flat block, or the card of rows; `elevation` sets the
    /// card's shadow for `.card` and `.rows` (`.none` draws a flat card; the
    /// `.flat` style ignores it); `inset: false` drops the horizontal
    /// screen-edge padding. Those cards follow the app's surface setting, as
    /// every `.imCard()` does. Both builders run here, so the section stores
    /// the built views.
    public init(
        footer: String? = nil,
        style: Style = .card,
        elevation: IMElevation = .low,
        inset: Bool = true,
        @ViewBuilder content: () -> Content,
        @ViewBuilder header: () -> Header
    ) {
        self.header = header()
        self.footer = footer
        self.inset = inset
        self.style = style
        self.elevation = elevation
        self.content = content()
    }

    @Environment(\.imSectionTextForeground) private var sectionTextForeground

    public var body: some View {
        VStack(alignment: .leading, spacing: tokens.spacing.md) {
            IMSectionHeader { header }
                .padding(.horizontal, inset ? tokens.spacing.lg : 0)

            contentBlock

            if let footer {
                Text(footer)
                    .font(.footnote)
                    .foregroundStyle(IMTheme.sectionTextStyle(sectionTextForeground))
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
            // Full-bleed surface fill, no rounded corners, no elevation, in
            // the setting's look — same treatment IMListRow uses for in-flow
            // reading blocks, and the same nesting contract: no fill inside
            // a card.
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(tokens.spacing.lg)
                .imFlatRowSurface()
        case .rows:
            // The row-card recipe: the rows bring the row recipe, so the
            // card adds no padding of its own.
            VStack(spacing: 0) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(elevation: elevation)
            .padding(.horizontal, inset ? tokens.spacing.lg : 0)
        }
    }
}

// MARK: - String header

extension IMSection where Header == IMSectionHeaderStringLabel {
    /// Creates a titled section: `title` as its section header, as written.
    /// See `init(footer:style:elevation:inset:content:header:)` for the rest.
    public init(
        _ title: String,
        footer: String? = nil,
        style: Style = .card,
        elevation: IMElevation = .low,
        inset: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.init(footer: footer, style: style, elevation: elevation, inset: inset, content: content) {
            IMSectionHeaderStringLabel(title)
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

/// Sections of rows as they sit on a page: the page gutter around them and
/// between them, on `Surface.page`.
struct SectionRowsPreviewContent: View {
    var elevation: IMElevation = .low

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMSection(
                "Notifications",
                footer: "Email digest sends one summary a day.",
                style: .rows,
                elevation: elevation,
                inset: false
            ) {
                Toggle("Push alerts", isOn: .constant(true))
                Toggle("Email digest", isOn: .constant(false))
            }
            .toggleStyle(.imRow)

            IMSection("About", style: .rows, elevation: elevation, inset: false) {
                LabeledContent("Version", value: "1.0 (42)")
            }
            .labeledContentStyle(.imRow)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(IMTheme.Surface.page)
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

#Preview("Section · Rows") {
    SectionRowsPreviewContent()
}

#Preview("Section · Rows · Dark") {
    SectionRowsPreviewContent()
        .preferredColorScheme(.dark)
}
