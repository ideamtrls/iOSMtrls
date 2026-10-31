import SwiftUI
import iOSMtrls

struct ElevationPage: View {
    static let entry = ComponentEntry(
        id: "elevation",
        category: .foundations,
        title: "Elevation",
        summary: "Two-layer shadows cast by a shape",
        systemImage: "square.3.layers.3d",
        keywords: ["imElevation", "IMElevation", "shadow", "drop shadow", "low", "medium", "none", "text", "two-layer"],
        related: ["hairline", "color", "card", "sheet", "pageHeader"]
    ) { ElevationPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            HStack(spacing: IMTheme.Spacing.xl) {
                FoundationsElevationChip(name: ".medium", level: .medium)
                FoundationsElevationChip(name: ".low", level: .low)
                FoundationsElevationChip(name: ".none", level: .none)
            }
        } playground: {
            ElevationPlayground()
        } examples: {
            ExampleGroup("Levels") {
                Example("Medium: sheets and prominent overlays") {
                    // example: Medium: sheets and prominent overlays
                    RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(width: 140, height: 72)
                        .imElevation(.medium)
                    // end example
                }
                Example("Low: cards and buttons") {
                    // example: Low: cards and buttons
                    RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(width: 140, height: 72)
                        .imElevation(.low)
                    // end example
                }
                Example("None: dense grids") {
                    // example: None: dense grids
                    RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(width: 140, height: 72)
                        .imElevation(.none)
                    // end example
                }
            }

            ExampleGroup("Applying") {
                Example("Cast by a background shape") {
                    // example: Cast by a background shape
                    Text("Album")
                        .padding(IMTheme.Spacing.lg)
                        .background {
                            RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                                .fill(IMTheme.Surface.primary)
                                .imElevation(.low)
                        }
                    // end example
                }
                Example("Card elevation") {
                    // example: Card elevation
                    Text("Now Playing")
                        .frame(maxWidth: .infinity)
                        .imCard(padding: .imBlock, elevation: .medium)
                    // end example
                }
                Example("Text legibility") {
                    // example: Text legibility
                    Text("Floating label")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(IMTheme.Text.primary)
                        .imElevation(.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(".imElevation(_:)", type: "IMElevation", "Applies the level's two stacked shadows (near and far) to whatever it modifies. Apply it to a filled shape, not to content with text inside, so glyphs don't each cast a shadow."),
        .init("IMElevation.medium", type: "case", "Deeper lift for sheets and prominent overlays."),
        .init("IMElevation.low", type: "case", "Default for cards, filled buttons, and action grid buttons."),
        .init("IMElevation.none", type: "case", "Zero shadows. Keeps view identity stable when toggling elevation."),
        .init("IMElevation.text", type: "case", "Tight, light shadow for floating labels over blur or busy backdrops. Used by the page and section headers."),
        .init("IMTheme.Shadow.near / .far", type: "Color", "The two layer colors. Adaptive: stronger in dark mode, where a black shadow must register on the near-black page. Locked, not overridable."),
        .init(".imCard(elevation:)", type: "IMElevation", default: ".low", "Card parameter that picks the level the card casts."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Shadows aren't announced."),
        .dynamicType("Not affected."),
        .contrast("Shadows are depth cues, not boundaries. In dark mode an elevated card also gets a hairline so a black card still separates from the page."),
        .reduceMotion("No motion."),
    ]
}

/// Level and corner radius, live.
private struct ElevationPlayground: View {
    @State private var level = Level.low
    @State private var radius = Radius.lg

    var body: some View {
        Playground {
            RoundedRectangle(cornerRadius: radius.value, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .frame(width: 140, height: 84)
                .imElevation(level.elevation)
        } controls: {
            PlaygroundRow("Level") {
                IMSegmentedControl(
                    selection: $level,
                    options: Level.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Radius") {
                IMSegmentedControl(
                    selection: $radius,
                    options: Radius.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "RoundedRectangle(cornerRadius: IMTheme.Radius.\(radius.title), style: .continuous)"
            "    .fill(IMTheme.Surface.primary)"
            "    .frame(width: 140, height: 84)"
            "    .imElevation(.\(level.title))"
        }
    }

    enum Level: CaseIterable {
        case medium, low, none, text

        var title: String {
            switch self {
            case .medium: "medium"
            case .low: "low"
            case .none: "none"
            case .text: "text"
            }
        }

        var elevation: IMElevation {
            switch self {
            case .medium: .medium
            case .low: .low
            case .none: .none
            case .text: .text
            }
        }
    }

    enum Radius: CaseIterable {
        case lg, md, sm

        var title: String {
            switch self {
            case .lg: "lg"
            case .md: "md"
            case .sm: "sm"
            }
        }

        var value: CGFloat {
            switch self {
            case .lg: IMTheme.Radius.lg
            case .md: IMTheme.Radius.md
            case .sm: IMTheme.Radius.sm
            }
        }
    }
}
