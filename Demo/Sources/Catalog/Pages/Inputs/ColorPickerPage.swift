import SwiftUI
import iOSMtrls

struct ColorPickerPage: View {
    static let entry = ComponentEntry(
        id: "colorPicker",
        category: .inputs,
        title: "Color Picker",
        summary: "Flat row with a color swatch",
        systemImage: "paintpalette",
        keywords: ["IMColorPicker", "ColorPicker", "swatch", "tint", "supportsOpacity"],
        related: ["color", "toggle", "datePicker"]
    ) { ColorPickerPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewColorPicker()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewColorPicker()
                .imCard()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Single row") {
                    FlatColorPicker()
                } card: {
                    CardColorPicker()
                }
                ExamplePair("Stacked") {
                    FlatColorPickers()
                } card: {
                    CardColorPickers()
                }
            }

            ExampleGroup("Options") {
                Example("Without opacity") {
                    OpaqueColorPicker()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("label", type: "String", "Visible leading title (headline). Also names the swatch for VoiceOver."),
        .init("selection", type: "Binding<Color>", "The chosen color."),
        .init("supportsOpacity", type: "Bool", default: "true", "Passed to the system sheet. `false` hides its opacity slider."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the row's spacing for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the label as a color well button. The label is handed to the native picker, so the swatch is named even though the text is drawn separately."),
        .dynamicType("The label uses the headline style and wraps; the row grows with it, keeping 22 pt above and below. The swatch keeps its system size."),
        .reduceMotion("No motion of its own. The picker sheet is the system's."),
    ]
}

private struct PreviewColorPicker: View {
    @State private var accent = Color.blue

    var body: some View {
        IMColorPicker("Accent Color", selection: $accent)
    }
}

// example: Single row / Flat
private struct FlatColorPicker: View {
    @State private var accent = Color.blue

    var body: some View {
        IMColorPicker("Accent Color", selection: $accent)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Single row / Card
private struct CardColorPicker: View {
    @State private var accent = Color.blue

    var body: some View {
        IMColorPicker("Accent Color", selection: $accent)
            .imCard()
    }
}
// end example

// example: Stacked / Flat
private struct FlatColorPickers: View {
    @State private var background = Color.indigo
    @State private var text = Color.white

    var body: some View {
        VStack(spacing: 0) {
            IMColorPicker("Background", selection: $background)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMColorPicker("Text", selection: $text)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Stacked / Card
private struct CardColorPickers: View {
    @State private var background = Color.indigo
    @State private var text = Color.white

    var body: some View {
        VStack(spacing: 0) {
            IMColorPicker("Background", selection: $background)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMColorPicker("Text", selection: $text)
        }
        .imCard()
    }
}
// end example

// example: Without opacity
private struct OpaqueColorPicker: View {
    @State private var tag = Color.orange

    var body: some View {
        IMColorPicker("Label Color", selection: $tag, supportsOpacity: false)
            .imCard()
    }
}
// end example
