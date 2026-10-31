import SwiftUI

/// The Lists category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Memory/Demo.md →
/// "Adding a component page").
enum ListsPages {
    @MainActor static let entries: [ComponentEntry] = [
        ListRowPage.entry,
        ListCardPage.entry,
        ReorderableRowListPage.entry,
        ReorderableCardListPage.entry,
        SwipeableRowPage.entry,
        LabeledContentPage.entry,
    ]
}
