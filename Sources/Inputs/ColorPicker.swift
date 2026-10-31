import SwiftUI

/// Row widget that wraps SwiftUI's `ColorPicker`. SwiftUI exposes no
/// publicly conformable `ColorPickerStyle` protocol, so — like
/// `IMSegmentedControl` and `IMMenuPicker` — this is a wrapper view rather
/// than a style extension. A flat row widget — the caller's card/section
/// provides the surface.
///
/// Visual: caller's label leading, the stock label-hidden `ColorPicker`
/// trailing (Apple's small color swatch that taps open the system picker
/// sheet). Row framing matches the other picker primitives so a stack
/// of inputs reads as one consistent rhythm.
///
/// ```
/// IMColorPicker("Accent", selection: $accent)
/// IMColorPicker("Fill", selection: $fill, supportsOpacity: false)
/// ```
public struct IMColorPicker: View {
    public let label: String
    @Binding public var selection: Color
    public let supportsOpacity: Bool

    /// Creates a color-picker row. `supportsOpacity` passes through to the
    /// system picker — set it `false` to hide the opacity slider.
    nonisolated public init(
        _ label: String,
        selection: Binding<Color>,
        supportsOpacity: Bool = true
    ) {
        self.label = label
        self._selection = selection
        self.supportsOpacity = supportsOpacity
    }

    public var body: some View {
        // The swatch is a small fixed-size control: it stays trailing at
        // every text size.
        IMPickerRowStack(controlAtAccessibilitySizes: .trailing) {
            Text(label)
        } control: {
            // Pass the real label into the stock ColorPicker so VoiceOver names
            // the color well, then hide it visually — the leading Text carries
            // the on-screen label.
            ColorPicker(
                label,
                selection: $selection,
                supportsOpacity: supportsOpacity
            )
            .labelsHidden()
        }
        .imPickerRow()
    }
}

// MARK: - Previews

struct ColorPickerPreviewContent: View {
    @Binding var accent: Color
    @Binding var fill: Color

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                IMColorPicker("Accent", selection: $accent)
                IMColorPicker("Fill", selection: $fill, supportsOpacity: false)
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("ColorPicker") {
    @Previewable @State var accent = Color.blue
    @Previewable @State var fill = Color.orange
    ColorPickerPreviewContent(accent: $accent, fill: $fill)
}

#Preview("ColorPicker · Dark") {
    @Previewable @State var accent = Color.blue
    @Previewable @State var fill = Color.orange
    ColorPickerPreviewContent(accent: $accent, fill: $fill)
        .preferredColorScheme(.dark)
}
