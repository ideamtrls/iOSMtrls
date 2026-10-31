import SwiftUI

extension View {
    /// Apply the shared picker-row chrome — the public `.imRowPadding()`,
    /// which holds the one definition: 16 pt sides and 22 pt above and below
    /// the row's tallest content, so a row with a switch or stepper is that
    /// control's height plus the same padding a text row gets. Used by
    /// `IMColorPicker`, `IMMenuPicker`, `IMStepper`, `IMSlider`, and the
    /// `.imRow` date/toggle styles — the picker counterpart to `imInputRow()`.
    /// These are flat rows: no fill, no shadow — the caller's
    /// card/section/sheet supplies the surface.
    func imPickerRow() -> some View {
        imRowPadding()
    }

    /// Apply the shared leading-label treatment for a picker row: the
    /// `typography.rowTitle` font, primary text color, and a leading-aligned
    /// full-width frame so the trailing control is pushed to the row's
    /// trailing edge.
    func imPickerRowLabel() -> some View {
        modifier(IMPickerRowLabel())
    }
}

private struct IMPickerRowLabel: ViewModifier {
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            .font(tokens.typography.rowTitle)
            .foregroundStyle(IMTheme.Text.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Where a labeled picker row puts its control at accessibility text sizes
/// (`DynamicTypeSize.isAccessibilitySize`, AX1–AX5). Every
/// `IMPickerRowStack` names one; there is no default.
enum IMPickerRowControlPlacement {
    /// The control stays at the trailing edge at every text size — a small
    /// fixed-size control: a switch, a color swatch.
    case trailing
    /// At accessibility sizes the control moves under the label, aligned to
    /// its leading edge, `spacing.sm` below it — content that grows with the
    /// text: a value readout, date pills, the stepper.
    case underLabel
}

/// The label + control arrangement every labeled picker row shares: the label
/// with the `imPickerRowLabel()` treatment, then the control, `spacing.md`
/// apart in an `HStack`. A `.underLabel` row at an accessibility text size
/// stacks the control under the label instead — a leading-aligned `VStack`,
/// `spacing.sm` apart. Below the accessibility sizes both placements lay out
/// the same. The row chrome, `imPickerRow()`, goes on the result.
struct IMPickerRowStack<Label: View, Control: View>: View {
    let controlAtAccessibilitySizes: IMPickerRowControlPlacement
    let label: Label
    let control: Control

    @Environment(\.imTokens) private var tokens
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(
        controlAtAccessibilitySizes: IMPickerRowControlPlacement,
        @ViewBuilder label: () -> Label,
        @ViewBuilder control: () -> Control
    ) {
        self.controlAtAccessibilitySizes = controlAtAccessibilitySizes
        self.label = label()
        self.control = control()
    }

    var body: some View {
        if controlAtAccessibilitySizes == .underLabel && dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: tokens.spacing.sm) {
                label
                    .imPickerRowLabel()
                control
            }
        } else {
            HStack(spacing: tokens.spacing.md) {
                label
                    .imPickerRowLabel()
                control
            }
        }
    }
}
