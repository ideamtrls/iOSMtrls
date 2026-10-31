import SwiftUI

/// The Actions category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Memory/Demo.md →
/// "Adding a component page").
enum ActionsPages {
    @MainActor static let entries: [ComponentEntry] = [
        ButtonStylesPage.entry,
    ]
}
