import SwiftUI

/// The Selection category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Memory/Demo.md →
/// "Adding a component page").
enum SelectionPages {
    @MainActor static let entries: [ComponentEntry] = [
        SegmentedControlPage.entry,
        MenuPickerPage.entry,
        ChipGroupPage.entry,
        SelectionCheckPage.entry,
        CalendarPage.entry,
    ]
}
