import SwiftUI
import iOSMtrls

struct ColorPage: View {
    static let entry = ComponentEntry(
        id: "color",
        category: .foundations,
        title: "Color",
        summary: "Surfaces, text, icons, tints, and outlines",
        systemImage: "paintpalette",
        keywords: ["IMTheme", "Surface", "Text", "Icon", "Semantic", "selectionRing", "separator", "dark mode", "tint", "adaptive"],
        related: ["theming", "elevation", "hairline", "typography", "card"]
    ) { ColorPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .fullBleed) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                swatchGroup("Surface") {
                    FoundationsSwatch(name: "Surface.primary", color: IMTheme.Surface.primary, note: "Floating surfaces: white, then black")
                    FoundationsSwatch(name: "Surface.page", color: IMTheme.Surface.page, note: "The page behind them: gray, then off-black")
                }
                swatchGroup("Text & icon") {
                    FoundationsSwatch(name: "Text.primary", color: IMTheme.Text.primary, style: .glyph)
                    FoundationsSwatch(name: "Text.secondary", color: IMTheme.Text.secondary, style: .glyph)
                    FoundationsSwatch(name: "Icon.muted", color: IMTheme.Icon.muted, style: .glyph)
                    FoundationsSwatch(name: "Icon.disabled", color: IMTheme.Icon.disabled, style: .glyph)
                }
                swatchGroup("Semantic") {
                    FoundationsSwatch(name: "Semantic.info", color: IMTheme.Semantic.info)
                    FoundationsSwatch(name: "Semantic.success", color: IMTheme.Semantic.success)
                    FoundationsSwatch(name: "Semantic.warning", color: IMTheme.Semantic.warning)
                    FoundationsSwatch(name: "Semantic.destructive", color: IMTheme.Semantic.destructive)
                }
                swatchGroup("Outlines") {
                    FoundationsSwatch(name: "selectionRing", color: IMTheme.selectionRing, note: "Default .imHairline color")
                    FoundationsSwatch(name: "separator", color: IMTheme.separator, note: "System separator")
                }
            }
            .foundationsStrip()
        } examples: {
            ExampleGroup("Surfaces") {
                Example("Card on the page") {
                    // example: Card on the page
                    Text("Floating surface")
                        .padding(IMTheme.Spacing.lg)
                        .frame(maxWidth: .infinity)
                        .background(
                            IMTheme.Surface.primary,
                            in: RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                        )
                        .imElevation(.low)
                    // end example
                }
            }

            ExampleGroup("Text & icon") {
                Example("Hierarchy") {
                    // example: Hierarchy
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                        Text("Weekly summary")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("Updated 5 minutes ago")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Glyph states") {
                    // example: Glyph states
                    HStack(spacing: IMTheme.Spacing.xl) {
                        Image(systemName: "bell")
                            .foregroundStyle(IMTheme.Text.primary)
                        Image(systemName: "bell")
                            .foregroundStyle(IMTheme.Icon.muted)
                        Image(systemName: "bell")
                            .foregroundStyle(IMTheme.Icon.disabled)
                    }
                    .font(.title2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Semantic") {
                Example("Fixed defaults") {
                    // example: Fixed defaults
                    HStack(spacing: IMTheme.Spacing.lg) {
                        Label("Info", systemImage: "info.circle.fill")
                            .foregroundStyle(IMTheme.Semantic.info)
                        Label("Saved", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(IMTheme.Semantic.success)
                        Label("Low", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(IMTheme.Semantic.warning)
                        Label("Failed", systemImage: "xmark.octagon.fill")
                            .foregroundStyle(IMTheme.Semantic.destructive)
                    }
                    .font(.footnote.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Follows overrides") {
                    TintedStatus()
                }
            }

            ExampleGroup("Outlines") {
                Example("Selection ring") {
                    // example: Selection ring
                    Text("Selected")
                        .padding(IMTheme.Spacing.lg)
                        .frame(maxWidth: .infinity)
                        .background(IMTheme.Surface.primary, in: RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                                .strokeBorder(IMTheme.selectionRing, lineWidth: IMTheme.selectionRingWidth)
                        }
                    // end example
                }
                Example("Separator") {
                    // example: Separator
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        Text("Above")
                        Rectangle()
                            .fill(IMTheme.separator)
                            .frame(height: IMTheme.hairlineWidth)
                        Text("Below")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    private func swatchGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(IMTheme.Text.secondary)
            content()
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("IMTheme.Surface.primary", type: "Color", "Fill for floating surfaces. Pure white in light mode, pure black in dark mode."),
        .init("IMTheme.Surface.page", type: "Color", "The page behind surfaces. Light gray (242, 242, 247) in light mode, off-black (12, 12, 13) in dark mode."),
        .init("IMTheme.Text.primary", type: "Color", "Default text and icon color."),
        .init("IMTheme.Text.secondary", type: "Color", "Subtitles, captions, and supporting copy."),
        .init("IMTheme.Icon.muted", type: "Color", "Quiet glyphs, like a text field's clear button."),
        .init("IMTheme.Icon.disabled", type: "Color", "Glyphs and labels of disabled controls (secondary at 50% opacity)."),
        .init("IMTheme.Semantic.info / .success / .warning / .destructive", type: "Color", "Stock status tints: blue, green, yellow, red. Components read the overridable `IMTokens.Semantic` copy instead."),
        .init("IMTheme.selectionRing", type: "Color", "Outline for selected rows and the default `.imHairline` color. Light gray in light mode, dark gray in dark mode."),
        .init("IMTheme.separator", type: "Color", "The system separator color, for divider-toned outlines."),
        .init("IMTheme.press / .neutralFill", type: "Color", "Primary at 8% opacity: the pressed overlay and the resting fill of quiet pills."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Colors carry no meaning for VoiceOver. Pair a semantic tint with an icon or words so status never relies on color alone."),
        .dynamicType("Not affected."),
        .contrast("Surface, text, and icon colors resolve through the system's light and dark traits, so they follow Dark Mode and Increase Contrast. `Icon.disabled` is intentionally low contrast."),
        .reduceMotion("No motion."),
    ]
}

// example: Follows overrides
private struct StatusLabel: View {
    @Environment(\.imTokens) private var tokens

    var body: some View {
        Label("Sync complete", systemImage: "checkmark.circle.fill")
            .font(.subheadline.weight(.medium))
            .foregroundStyle(tokens.semantic.success)
    }
}

private struct TintedStatus: View {
    var body: some View {
        StatusLabel()
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: .imBlock)
            .imTokens { $0.semantic.success = .teal }
    }
}
// end example
