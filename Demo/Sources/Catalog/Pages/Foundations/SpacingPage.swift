import SwiftUI
import iOSMtrls

struct SpacingPage: View {
    static let entry = ComponentEntry(
        id: "spacing",
        category: .foundations,
        title: "Spacing",
        summary: "A 4 pt scale from xs to xxl",
        systemImage: "arrow.left.and.right",
        keywords: ["IMTheme.Spacing", "IMTokens.Spacing", "padding", "gap", "4pt grid", "xs", "sm", "md", "lg", "xl", "xxl"],
        related: ["radius", "theming", "card", "section"]
    ) { SpacingPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .fullBleed) {
            HStack(alignment: .bottom, spacing: IMTheme.Spacing.md) {
                FoundationsSpacingChip(name: "xxl", value: IMTheme.Spacing.xxl)
                FoundationsSpacingChip(name: "xl", value: IMTheme.Spacing.xl)
                FoundationsSpacingChip(name: "lg", value: IMTheme.Spacing.lg)
                FoundationsSpacingChip(name: "md", value: IMTheme.Spacing.md)
                FoundationsSpacingChip(name: "sm", value: IMTheme.Spacing.sm)
                FoundationsSpacingChip(name: "xs", value: IMTheme.Spacing.xs)
            }
            .foundationsStrip()
        } examples: {
            ExampleGroup("Stacks") {
                Example("Between sections") {
                    // example: Between sections
                    VStack(spacing: IMTheme.Spacing.xl) {
                        Text("Profile")
                            .imRowPadding()
                            .imCard()
                        Text("Privacy")
                            .imRowPadding()
                            .imCard()
                    }
                    // end example
                }
                Example("Between rows") {
                    // example: Between rows
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        Text("Wi-Fi")
                        Text("Bluetooth")
                        Text("Cellular")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Between a glyph and its label") {
                    // example: Between a glyph and its label
                    HStack(spacing: IMTheme.Spacing.xs) {
                        Image(systemName: "mappin.circle.fill")
                        Text("Lisbon")
                    }
                    .imRowPadding()
                    .imCard()
                    // end example
                }
            }

            ExampleGroup("Padding") {
                Example("Card interior") {
                    // example: Card interior
                    Text("Interior at lg")
                        .padding(IMTheme.Spacing.lg)
                        .frame(maxWidth: .infinity)
                        .background(
                            IMTheme.Surface.primary,
                            in: RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                        )
                    // end example
                }
                Example("Page margin", layout: .fullBleed) {
                    // example: Page margin
                    Text("Margin at lg")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                        .padding(.vertical, IMTheme.Spacing.lg)
                        .background(IMTheme.Surface.primary)
                    // end example
                }
            }

            ExampleGroup("Overrides") {
                Example("Wider card spacing") {
                    WiderSpacing()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("IMTheme.Spacing.xxl", type: "CGFloat", default: "32", "Page-level vertical margins and large compositional gaps."),
        .init("IMTheme.Spacing.xl", type: "CGFloat", default: "24", "Breathing room between distinct sections."),
        .init("IMTheme.Spacing.lg", type: "CGFloat", default: "16", "Card interior padding and the gap between sections."),
        .init("IMTheme.Spacing.md", type: "CGFloat", default: "12", "Standard vertical spacing inside a card."),
        .init("IMTheme.Spacing.sm", type: "CGFloat", default: "8", "Compact spacing between elements in a row."),
        .init("IMTheme.Spacing.xs", type: "CGFloat", default: "4", "Tight gaps between related glyphs or inline chips."),
        .init("tokens.spacing", type: "IMTokens.Spacing", default: "IMTokens.standard.spacing", "The overridable copy read by components. Use `@Environment(\\.imTokens)` so `.imTokens { $0.spacing.lg = 20 }` re-tunes your own views too."),
        .init("EdgeInsets.imRow / .imBlock / .imTitleBar", type: "EdgeInsets", "The row recipe's insets (`lg` sides, `md` top and bottom; `.imRowPadding()` adds the 64 pt minimum height), block-card insets (`lg` all round), and the fixed title-bar insets (14 × 10)."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Spacing isn't announced."),
        .dynamicType("The scale is fixed in points and doesn't grow with text size. Layouts that must breathe at large sizes should let text wrap instead of shrinking gaps."),
        .touchTarget("The 4 pt grid is for layout only. Tappable controls still need a 44 pt target regardless of the gap tokens around them."),
        .reduceMotion("No motion."),
    ]
}

// example: Wider card spacing
private struct SpacedStack: View {
    @Environment(\.imTokens) private var tokens

    var body: some View {
        VStack(spacing: tokens.spacing.lg) {
            Text("One")
            Text("Two")
            Text("Three")
        }
    }
}

private struct WiderSpacing: View {
    var body: some View {
        SpacedStack()
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: .imBlock)
            .imTokens { $0.spacing.lg = 28 }
    }
}
// end example
