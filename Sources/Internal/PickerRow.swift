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
