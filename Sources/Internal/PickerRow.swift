import SwiftUI

/// Row chrome shared by the flat picker/adjuster widgets — `IMColorPicker`,
/// `IMMenuPicker`, `IMStepper`, `IMSlider`, and the `.imRow` date/toggle
/// styles: `spacing.lg` horizontal padding, `spacing.md` vertical padding, and
/// the `rowMinHeight` frame. The picker counterpart to `imInputRow()` — one
/// recipe so a stack of pickers reads at the same row rhythm, and re-tuning
/// the rhythm touches one place instead of six. These are flat rows: no fill,
/// no shadow — the caller's card/section/sheet supplies the surface.
private struct IMPickerRow: ViewModifier {
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, tokens.spacing.lg)
            .padding(.vertical, tokens.spacing.md)
            .frame(minHeight: IMTheme.rowMinHeight)
    }
}

extension View {
    /// Apply the shared picker-row chrome (horizontal/vertical padding + row
    /// min-height). Used by `IMColorPicker`, `IMMenuPicker`, `IMStepper`,
    /// `IMSlider`, and the `.imRow` date/toggle styles.
    func imPickerRow() -> some View {
        modifier(IMPickerRow())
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
