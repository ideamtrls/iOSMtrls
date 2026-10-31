import SwiftUI
import iOSMtrls

struct TypographyPage: View {
    static let entry = ComponentEntry(
        id: "typography",
        category: .foundations,
        title: "Typography",
        summary: "The system type ramp, title to caption",
        systemImage: "textformat.size",
        keywords: ["font", "Dynamic Type", "title", "headline", "body", "callout", "caption", "type ramp", "text style", "weight", "IMTokens.Typography", "type roles"],
        related: ["pageHeader", "sectionHeader", "color", "theming"]
    ) { TypographyPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .fullBleed) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                FoundationsTypeRow(name: "title", font: .title, uiStyle: .title1)
                FoundationsTypeRow(name: "title2", font: .title2, uiStyle: .title2)
                FoundationsTypeRow(name: "title3", font: .title3, uiStyle: .title3)
                FoundationsTypeRow(name: "headline", font: .headline, uiStyle: .headline)
                FoundationsTypeRow(name: "body", font: .body, uiStyle: .body)
                FoundationsTypeRow(name: "callout", font: .callout, uiStyle: .callout)
                FoundationsTypeRow(name: "subheadline", font: .subheadline, uiStyle: .subheadline)
                FoundationsTypeRow(name: "footnote", font: .footnote, uiStyle: .footnote)
                FoundationsTypeRow(name: "caption", font: .caption, uiStyle: .caption1)
                FoundationsTypeRow(name: "caption2", font: .caption2, uiStyle: .caption2)
            }
            .foundationsStrip()
        } examples: {
            ExampleGroup("Hierarchy") {
                Example("Article heading") {
                    // example: Article heading
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                        Text("Harbor at Dawn")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("A walk through the old port")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                        Text("Photographed over three mornings in March.")
                            .font(.body)
                            .foregroundStyle(IMTheme.Text.primary)
                            .padding(.top, IMTheme.Spacing.sm)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Row title and caption") {
                    // example: Row title and caption
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Lisbon Trip")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("12 photos · Shared")
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Weights") {
                Example("Emphasis") {
                    // example: Emphasis
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                        Text("Regular body")
                            .font(.body)
                        Text("Semibold body")
                            .font(.body.weight(.semibold))
                        Text("Bold title")
                            .font(.title3.weight(.bold))
                    }
                    .foregroundStyle(IMTheme.Text.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Monospaced") {
                Example("Identifiers") {
                    // example: Identifiers
                    Text("IMTheme.Spacing.lg")
                        .font(.subheadline.monospaced())
                        .foregroundStyle(IMTheme.Text.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(".font(_:)", type: "Font?", "A SwiftUI text style, such as `.title`, `.headline`, `.body`, or `.caption`. iOSMtrls uses the system ramp; its components take their styles from the `IMTokens.Typography` roles."),
        .init("Font.weight(_:)", type: "Font.Weight", default: "style default", "Adjusts emphasis. `IMPageHeader` uses `.title.weight(.bold)`; `IMSectionHeader` uses `.callout.weight(.semibold)`."),
        .init("Font.monospaced()", type: "Font", "Fixed-width digits and glyphs for identifiers and code."),
        .init("IMTheme.Text.primary / .secondary", type: "Color", "Foreground for text: primary for content, secondary for supporting copy and section headers."),
        .init("tokens.typography", type: "IMTokens.Typography", default: "IMTheme.Typography", "The six type roles the components read: `pageTitle`, `sectionHeader`, `rowTitle`, `body`, `caption`, and `code`. Override one for a subtree with `.imTokens { $0.typography.rowTitle = … }`."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Text reads as written. A heading needs `.accessibilityAddTraits(.isHeader)` to appear in the rotor; `IMPageHeader` and `IMSectionHeader` add it for you."),
        .dynamicType("Every text style scales with the user's text size, up to the accessibility sizes. The point sizes above are read live, so they change with the setting. Avoid fixed `.system(size:)` fonts."),
        .reduceMotion("No motion."),
    ]
}
