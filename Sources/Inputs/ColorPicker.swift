import SwiftUI
import UIKit

/// Row widget for picking a color: tapping the row brings the field into the
/// spotlight — its name over Apple's full color picker (grid, spectrum,
/// sliders, and opacity unless `supportsOpacity` is `false`) on the
/// spotlight's card — and the color applies as it changes. A tap outside or the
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
///
/// **Its height is the one it reports.** The picker draws in another process,
/// so its view has no intrinsic size and no constraints to fit; it says how
/// tall it is through `preferredContentSize`, the content-container size a
/// child view controller hands its parent, once it has laid out at the width
/// it's given. Its parent passes the change on, SwiftUI asks for the size
/// again, and the card fits the picker, whatever the release lays out.
/// Until then it takes `IMColorPickerHeights`' memory of what pickers
/// reported.
struct IMSystemColorPicker: UIViewControllerRepresentable {
    @Binding var selection: Color
    let supportsOpacity: Bool
    let onClose: () -> Void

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

    func sizeThatFits(_ proposal: ProposedViewSize, uiViewController picker: UIColorPickerViewController, context: Context) -> CGSize? {
        let width = proposal.width ?? IMColorPickerHeights.idealWidth
        let height = IMColorPickerHeights.shared.height(
            atWidth: width,
            supportsOpacity: supportsOpacity,
            reported: picker.preferredContentSize
        )
        return CGSize(width: width, height: height)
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

/// The heights the system color picker reports, by the width it laid out at
/// and whether it shows opacity, for the pickers that haven't reported yet:
/// the copies SwiftUI makes only to measure (the spotlight's card measures its
/// scrolling form with one), which are never on screen, so never report, and
/// a picker opening again, which reports a beat after it draws. Until a
/// picker at that width has reported, the height is the `estimate`.
@MainActor
final class IMColorPickerHeights {
    /// The one memory every picker shares.
    static let shared = IMColorPickerHeights()

    /// The width a picker takes when SwiftUI proposes none.
    static let idealWidth: CGFloat = 375

    /// The height before any picker at the width has reported: the picker's
    /// height on a phone, 370 pt wide at the default text size, on the newest
    /// release measured (iOS 27) — 646 pt with the opacity slider, 567
    /// without. Only a picker's first opening shows it, until the picker
    /// reports.
    static func estimate(supportsOpacity: Bool) -> CGFloat {
        supportsOpacity ? 646 : 567
    }

    private struct Key: Hashable {
        let width: CGFloat
        let supportsOpacity: Bool
    }

    private var heights: [Key: CGFloat] = [:]

    /// How tall a picker at `width` is: what a picker at that width last
    /// reported, else what this one reports (for the width it laid out at),
    /// else `estimate`. A report (`preferredContentSize`, zero until the
    /// picker has laid out) is remembered for the width it came with.
    func height(atWidth width: CGFloat, supportsOpacity: Bool, reported: CGSize) -> CGFloat {
        if reported.height > 0 {
            heights[Key(width: reported.width, supportsOpacity: supportsOpacity)] = reported.height
        }
        if let height = heights[Key(width: width, supportsOpacity: supportsOpacity)] {
            return height
        }
        return reported.height > 0 ? reported.height : Self.estimate(supportsOpacity: supportsOpacity)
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
