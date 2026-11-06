import SwiftUI
import iOSMtrls

struct ColorPickerPage: View {
    static let entry = ComponentEntry(
        id: "colorPicker",
        category: .inputs,
        title: "Color Picker",
        summary: "Flat row with a color swatch",
        systemImage: "paintpalette",
        keywords: ["IMColorPicker", "ColorPicker", "swatch", "tint", "supportsOpacity"]
    ) { ColorPickerPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewColorPicker()
                .background(IMTheme.Surface.primary)
        } loaded: {
            ThemeColors()
        }
    }

}

private struct PreviewColorPicker: View {
    @State private var accent = Color.blue

    var body: some View {
        IMColorPicker("Accent Color", selection: $accent)
    }
}

private struct ThemeColors: View {
    @State private var background = Color.indigo
    @State private var text = Color.white
    @State private var label = Color.orange

    var body: some View {
        VStack(spacing: 0) {
            IMColorPicker("Background", selection: $background)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMColorPicker("Text", selection: $text)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMColorPicker("Label Color", selection: $label, supportsOpacity: false)
        }
        .imCard()
    }
}
