import SwiftUI

/// The flat row-control pages of the Inputs category, in sidebar order.
enum RowControlsPages {
    @MainActor static let entries: [ComponentEntry] = [
        SliderPage.entry,
        StepperPage.entry,
        TogglePage.entry,
        DatePickerPage.entry,
        ColorPickerPage.entry,
    ]
}
