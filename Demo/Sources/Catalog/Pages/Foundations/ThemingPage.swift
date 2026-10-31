import SwiftUI
import iOSMtrls

struct ThemingPage: View {
    static let entry = ComponentEntry(
        id: "theming",
        category: .foundations,
        title: "Theming",
        summary: "Re-tune style tokens, keep the signature look",
        systemImage: "slider.horizontal.3",
        keywords: ["IMTokens", "imTokens", "IMTheme", "IMSurfaceStyle", "imSurfaceStyle", "standard", "override", "environment", "brand", "signature tokens"],
        related: ["color", "spacing", "radius", "motion", "card"]
    ) { ThemingPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            HStack(alignment: .top, spacing: IMTheme.Spacing.lg) {
                TokenSpecimen(title: "Standard")
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                TokenSpecimen(title: "Overridden")
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                        .imTokens {
                            $0.semantic.info = .teal
                            $0.radius.lg = 4
                            $0.spacing.sm = 16
                        }
            }
        } playground: {
            ThemingPlayground()
        } examples: {
            ExampleGroup("Overrides") {
                Example("One token") {
                    // example: One token
                    IMTag("Beta", systemImage: "sparkles", tint: .info)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                        .imTokens { $0.semantic.info = .teal }
                    // end example
                }
                Example("A subtree") {
                    // example: A subtree
                    VStack(spacing: IMTheme.Spacing.md) {
                        Text("Brand corners")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock)
                        Text("Brand corners")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock)
                    }
                    .imTokens { $0.radius.lg = 4 }
                    // end example
                }
                Example("A whole set") {
                    BrandedScene()
                }
            }

            ExampleGroup("Locked signature") {
                Example("Overrides leave surfaces alone") {
                    // example: Overrides leave surfaces alone
                    Text("Same surface, same shadow")
                        .frame(maxWidth: .infinity)
                        .imCard(padding: .imBlock)
                        .imTokens {
                            $0.radius.lg = 28
                            $0.spacing.lg = 24
                        }
                    // end example
                }
            }

            ExampleGroup("Surface style") {
                Example("Nested card goes flat") {
                    // example: Nested card goes flat
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        Text("Outer card")
                            .font(.headline)
                        Text("Inner card")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imRow)
                    }
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Re-lifted inside") {
                    // example: Re-lifted inside
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        Text("Outer card")
                            .font(.headline)
                        Text("Inner card")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imRow)
                            .imSurfaceStyle(.elevated)
                    }
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Installs a whole token set for the view and its descendants."),
        .init(".imTokens(_:)", type: "(inout IMTokens) -> Void", "Tweaks individual fields of the inherited set, so nested overrides compose: `.imTokens { $0.spacing.lg = 20 }`."),
        .init("IMTokens.semantic", type: "IMTokens.Semantic", default: "info blue, success green, warning yellow, destructive red", "Status tints read by tags, banners, alerts, and destructive buttons."),
        .init("IMTokens.spacing", type: "IMTokens.Spacing", default: "xs 4, sm 8, md 12, lg 16, xl 24, xxl 32", "The spacing scale components read."),
        .init("IMTokens.radius", type: "IMTokens.Radius", default: "sm 8, md 12, lg 16", "Corner radii for chips, rows, and cards."),
        .init("IMTokens.input", type: "IMTokens.Input", default: "inset 16, radius 14", "Metrics for the text-input primitives. The inset equals `spacing.lg`: inputs take their side inset from the row recipe, so re-tune `spacing.lg` to move them with every other row."),
        .init("IMTokens.motion", type: "IMTokens.Motion", default: "see Motion", "Springs, fades, and dismiss thresholds."),
        .init("IMTokens.standard", type: "IMTokens", "The stock set. Every member equals its `IMTheme` static, so apps that never override render the stock look."),
        .init("\\.imTokens", type: "EnvironmentValues", default: ".standard", "Read with `@Environment(\\.imTokens)` so your own views follow overrides."),
        .init("IMTheme.Surface / Shadow / selectionRing / separator / hairlineWidth / Text / Icon / Press / Overlay", type: "static members", "Locked signature tokens. They are not in `IMTokens`, so no override changes them."),
        .init(".imSurfaceStyle(_:)", type: "IMSurfaceStyle", default: ".elevated", "`.elevated` is a floating card; `.flat` defers to the parent surface. `.imCard()` sets `.flat` for its content, so a nested card demotes itself."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Tokens aren't announced. A custom semantic tint changes color only, so the meaning still needs a label or icon."),
        .dynamicType("Spacing and radius overrides are fixed points; they don't scale with text size."),
        .contrast("Check any custom tint against both `Surface.primary` and `Surface.page`, in light and dark. Overrides don't adjust contrast for you."),
        .reduceMotion("Overriding `IMTokens.motion` changes the full-motion springs. Reduce Motion still softens them through `resolved` and `resolvedOrNil`."),
    ]
}

// MARK: - Specimen

/// Built-in components that read tokens: a card (radius), a tag (info tint),
/// and a chip group (spacing).
private struct TokenSpecimen: View {
    var title: String?

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            if let title {
                Text(title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            IMTag("Info", systemImage: "info.circle.fill", tint: .info)
            IMChipGroup(["Swift", "UI", "Kit"], id: \.self, label: \.self, selection: .constant(["Swift"]))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: .imBlock)
    }
}

// example: A whole set
private struct BrandedScene: View {
    private static let brand: IMTokens = {
        var tokens = IMTokens.standard
        tokens.semantic.info = .teal
        tokens.radius = .init(sm: 4, md: 6, lg: 10)
        return tokens
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMTag("Beta", systemImage: "sparkles", tint: .info)
            Text("Brand card")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: .imBlock)
        .imTokens(Self.brand)
    }
}
// end example

// MARK: - Playground

/// Info tint, large radius, and chip spacing, live.
private struct ThemingPlayground: View {
    @State private var tint = Tint.blue
    @State private var radius = RadiusChoice.standard
    @State private var spacing = SpacingChoice.standard

    var body: some View {
        Playground {
            TokenSpecimen()
                .imTokens {
                    $0.semantic.info = tint.color
                    $0.radius.lg = radius.value
                    $0.spacing.sm = spacing.value
                }
        } controls: {
            IMMenuPicker("Info tint", selection: $tint, options: Tint.allCases, display: \.title)
            PlaygroundRow("Card radius") {
                IMSegmentedControl(
                    selection: $radius,
                    options: RadiusChoice.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Chip gap") {
                IMSegmentedControl(
                    selection: $spacing,
                    options: SpacingChoice.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            if overrides.isEmpty {
                "// Standard tokens: no override needed."
            } else {
                "content"
                "    .imTokens {"
                overrides
                "    }"
            }
        }
    }

    private var overrides: [String] {
        var lines: [String] = []
        if tint != .blue { lines.append("        $0.semantic.info = \(tint.code)") }
        if radius != .standard { lines.append("        $0.radius.lg = \(Int(radius.value))") }
        if spacing != .standard { lines.append("        $0.spacing.sm = \(Int(spacing.value))") }
        return lines
    }

    enum Tint: CaseIterable {
        case blue, teal, purple, orange

        var title: String {
            switch self {
            case .blue: "Blue (standard)"
            case .teal: "Teal"
            case .purple: "Purple"
            case .orange: "Orange"
            }
        }

        var color: Color {
            switch self {
            case .blue: IMTheme.Semantic.info
            case .teal: .teal
            case .purple: .purple
            case .orange: .orange
            }
        }

        var code: String {
            switch self {
            case .blue: ".blue"
            case .teal: ".teal"
            case .purple: ".purple"
            case .orange: ".orange"
            }
        }
    }

    enum RadiusChoice: CaseIterable {
        case sharp, standard, round

        var title: String {
            switch self {
            case .sharp: "4"
            case .standard: "16"
            case .round: "28"
            }
        }

        var value: CGFloat {
            switch self {
            case .sharp: 4
            case .standard: IMTheme.Radius.lg
            case .round: 28
            }
        }
    }

    enum SpacingChoice: CaseIterable {
        case standard, wide, wider

        var title: String {
            switch self {
            case .standard: "8"
            case .wide: "16"
            case .wider: "24"
            }
        }

        var value: CGFloat {
            switch self {
            case .standard: IMTheme.Spacing.sm
            case .wide: 16
            case .wider: 24
            }
        }
    }
}
