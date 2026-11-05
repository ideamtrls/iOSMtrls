import SwiftUI
import UIKit

/// Row widget for picking a color: tapping the row brings the field into the
/// spotlight — its name over Apple's full color picker (grid, spectrum,
/// sliders, and opacity unless `supportsOpacity` is `false`) on the solid
/// card — and the color applies as it changes. A tap outside or the
/// picker's own close button puts it away. SwiftUI exposes no publicly
/// conformable `ColorPickerStyle`, so — like `IMSegmentedControl` and
/// `IMMenuPicker` — this is a wrapper view rather than a style extension. A
/// flat row widget — the caller's card/section provides the surface.
///
/// Visual: caller's label leading, a swatch of the current color trailing
/// (a circle with the selection-ring hairline). Row framing matches the
/// other picker primitives so a stack of inputs reads as one consistent
/// rhythm.
///
/// ```
/// IMColorPicker("Accent", selection: $accent)
/// IMColorPicker("Fill", selection: $fill, supportsOpacity: false)
/// ```
public struct IMColorPicker: View {
    public let label: String
    @Binding public var selection: Color
    public let supportsOpacity: Bool

    @State private var isChoosing = false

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
        Button {
            imInstantSwitch { isChoosing = true }
        } label: {
            // The swatch is a small fixed-size control: it stays trailing at
            // every text size.
            IMPickerRowStack(controlAtAccessibilitySizes: .trailing) {
                Text(label)
            } control: {
                Circle()
                    .fill(selection)
                    .frame(width: IMColorSwatch.diameter, height: IMColorSwatch.diameter)
                    .imHairline(Circle())
            }
            // The whole padded row opens it.
            .imPickerRow()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(UIColor(selection).accessibilityName)
        .accessibilityAddTraits(.isButton)
        .imFieldSpotlight(isPresented: $isChoosing, title: label) {
            IMSystemColorPicker(selection: $selection, supportsOpacity: supportsOpacity) {
                imInstantSwitch { isChoosing = false }
            }
        }
    }
}

/// The row's swatch metrics.
private enum IMColorSwatch {
    /// The stock color well's size.
    static let diameter: CGFloat = 28
}

/// Apple's `UIColorPickerViewController`, embedded on the spotlight's card:
/// the selection follows every change. Embedded, it shows no close button; if
/// it ever finishes on its own, `onClose` puts the spotlight away.
/// The fourth UIKit bridge (`Conventions.md`): SwiftUI's `ColorPicker` only
/// opens the picker in its own sheet.
private struct IMSystemColorPicker: UIViewControllerRepresentable {
    @Binding var selection: Color
    let supportsOpacity: Bool
    let onClose: () -> Void

    /// The picker's natural height on a phone, which its view doesn't report.
    private static let height: CGFloat = 600

    func makeUIViewController(context: Context) -> UIColorPickerViewController {
        let picker = UIColorPickerViewController()
        picker.supportsAlpha = supportsOpacity
        picker.selectedColor = UIColor(selection)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ picker: UIColorPickerViewController, context: Context) {
        context.coordinator.parent = self
        picker.supportsAlpha = supportsOpacity
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiViewController: UIColorPickerViewController, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 375, height: Self.height)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    @MainActor
    final class Coordinator: NSObject, UIColorPickerViewControllerDelegate {
        var parent: IMSystemColorPicker

        init(parent: IMSystemColorPicker) {
            self.parent = parent
        }

        func colorPickerViewController(
            _ viewController: UIColorPickerViewController,
            didSelect color: UIColor,
            continuously: Bool
        ) {
            parent.selection = Color(uiColor: color)
        }

        func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
            parent.onClose()
        }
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
