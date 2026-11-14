import SwiftUI

/// Sentence-case group label: semibold `.callout` (16 pt at the default text
/// size) in the muted `IMTheme.Text.secondary`, with a two-layer
/// text-legibility shadow so it stays readable over an `IMBackdropBlur`.
/// Generic over any `Content` view so callers can supply custom label content
/// while the font, foreground color, elevation shadow, and leading alignment
/// remain on-system.
///
/// The font is the `typography.sectionHeader` role, read from the
/// environment, so `.imTokens { $0.typography.sectionHeader = … }` re-fonts
/// every section header (and `IMFieldLabel`) in the subtree. The color is the
/// locked signature text color.
///
/// Use the string convenience init for the standard label:
/// ```swift
/// IMSectionHeader("Recents")
/// ```
///
/// Use the `@ViewBuilder content` init for custom label content:
/// ```swift
/// IMSectionHeader { MyCustomBadgedLabel() }
/// ```
public struct IMSectionHeader<Content: View>: View {
    /// Caller-supplied label content rendered inside the header treatment.
    @ViewBuilder public let content: Content

    @Environment(\.imSectionTextForeground) private var foreground

    /// Creates a section header with fully custom content. The
    /// `typography.sectionHeader` font, `IMTheme.Text.secondary` foreground,
    /// and `.imElevation(.text)` shadow are applied by the generic body; the
    /// content supplies only what sits inside that treatment.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content.imHeaderTreatment(\.sectionHeader, foreground: IMTheme.sectionTextStyle(foreground))
    }
}

extension IMTheme {
    /// Section header and footer text: the `imSectionTextForeground`
    /// override when one is set, else `Text.secondary` resolved from what
    /// the section sits on.
    static func sectionTextStyle(_ override: AnyShapeStyle?) -> AnyShapeStyle {
        override ?? AnyShapeStyle(IMTheme.Text.secondary)
    }
}

extension EnvironmentValues {
    /// The style of section headers and `IMSection` footers; `nil` keeps
    /// `IMTheme.Text.secondary`.
    @Entry public var imSectionTextForeground: AnyShapeStyle? = nil
}

extension View {
    /// Sets the color of the section headers and `IMSection` footers inside
    /// this view. Use `IMTheme.Text.primary` where they sit directly on a sharp
    /// picture, whose light and dark patches leave the default secondary text
    /// too faint.
    public func imSectionTextForeground(_ style: some ShapeStyle) -> some View {
        environment(\.imSectionTextForeground, AnyShapeStyle(style))
    }
}

// MARK: - String convenience

/// Concrete label used by the string convenience init. Renders the title as
/// written — sentence case, no letterspacing.
public struct IMSectionHeaderStringLabel: View {
    /// The title, rendered as written.
    let title: String

    /// Creates the standard label from a title. Not for direct construction —
    /// reach for `IMSectionHeader(_:)`, which builds it.
    nonisolated init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title)
            // A `Form` or `List` section header uppercases its text by
            // default; keep the title as written.
            .textCase(nil)
    }
}

extension IMSectionHeader where Content == IMSectionHeaderStringLabel {
    /// Creates a section header from a string title — `IMSectionHeader("Title")`.
    /// Write the title in sentence case; it renders as written.
    ///
    /// The shared generic body contributes font, foreground, shadow, and
    /// leading alignment.
    nonisolated public init(_ title: String) {
        self.content = IMSectionHeaderStringLabel(title)
    }
}

// MARK: - Previews

struct SectionHeaderPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // String convenience — the title, as written.
            IMSectionHeader("Recents")

            // Custom content — caller supplies the label, the header
            // contributes font, foreground, shadow, and alignment.
            IMSectionHeader {
                HStack(spacing: IMTheme.Spacing.xs) {
                    Image(systemName: "star.fill")
                    Text("Favorites")
                    Spacer()
                    Text("12")
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMSectionHeader") {
    SectionHeaderPreviewContent()
}

#Preview("IMSectionHeader · Dark") {
    SectionHeaderPreviewContent()
        .preferredColorScheme(.dark)
}
