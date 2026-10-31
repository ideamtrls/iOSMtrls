import SwiftUI
import iOSMtrls

struct RadiusPage: View {
    static let entry = ComponentEntry(
        id: "radius",
        category: .foundations,
        title: "Radius",
        summary: "Three corner radii: sm, md, and lg",
        systemImage: "square.on.square.squareshape.controlhandles",
        keywords: ["IMTheme.Radius", "IMTokens.Radius", "corner radius", "RoundedRectangle", "continuous", "sm", "md", "lg"],
        related: ["spacing", "theming", "elevation", "card"]
    ) { RadiusPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            HStack(alignment: .top, spacing: IMTheme.Spacing.xl) {
                FoundationsRadiusChip(name: "lg", value: IMTheme.Radius.lg)
                FoundationsRadiusChip(name: "md", value: IMTheme.Radius.md)
                FoundationsRadiusChip(name: "sm", value: IMTheme.Radius.sm)
            }
        } examples: {
            ExampleGroup("Sizes") {
                Example("Large: cards and panels") {
                    // example: Large: cards and panels
                    Text("Card")
                        .frame(maxWidth: .infinity, minHeight: 72)
                        .background(
                            IMTheme.Surface.primary,
                            in: RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                        )
                    // end example
                }
                Example("Medium: inputs and rows") {
                    // example: Medium: inputs and rows
                    Text("Row")
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(
                            IMTheme.Surface.primary,
                            in: RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                        )
                    // end example
                }
                Example("Small: chips and badges") {
                    // example: Small: chips and badges
                    Text("Draft")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, IMTheme.Spacing.md)
                        .padding(.vertical, IMTheme.Spacing.xs)
                        .background(
                            IMTheme.neutralFill,
                            in: RoundedRectangle(cornerRadius: IMTheme.Radius.sm, style: .continuous)
                        )
                    // end example
                }
            }

            ExampleGroup("Overrides") {
                Example("Squarer corners") {
                    SquarerCards()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("IMTheme.Radius.lg", type: "CGFloat", default: "16", "Large floating surfaces: cards, panels, sheets."),
        .init("IMTheme.Radius.md", type: "CGFloat", default: "12", "Medium affordances: toggles and segmented controls."),
        .init("IMTheme.Radius.sm", type: "CGFloat", default: "8", "Small affordances: chips, badges, compact buttons."),
        .init("tokens.radius", type: "IMTokens.Radius", default: "IMTokens.standard.radius", "The overridable copy read by components. Re-tune with `.imTokens { $0.radius.lg = 10 }`."),
        .init("IMTheme.Input.radius", type: "CGFloat", default: "14", "Text inputs use their own off-grid radius, `tokens.input.radius`, shared with their inset."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Corner radius isn't announced."),
        .dynamicType("Radii are fixed in points, so a tall, large-text row keeps the same corner."),
        .reduceMotion("No motion."),
    ]
}

// example: Squarer corners
private struct CornerCard: View {
    @Environment(\.imTokens) private var tokens

    var body: some View {
        Text("Card")
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(
                IMTheme.Surface.primary,
                in: RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous)
            )
    }
}

private struct SquarerCards: View {
    var body: some View {
        CornerCard()
            .imTokens { $0.radius.lg = 4 }
    }
}
// end example
