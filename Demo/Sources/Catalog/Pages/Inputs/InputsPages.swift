import SwiftUI

/// The Inputs category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Memory/Demo.md →
/// "Adding a component page").
enum InputsPages {
    @MainActor static let entries: [ComponentEntry] = TextInputsPages.entries + RowControlsPages.entries
}
