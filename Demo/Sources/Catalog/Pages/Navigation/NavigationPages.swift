import SwiftUI

/// The Navigation category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Digest/Demo.md →
/// "Adding a component page").
enum NavigationPages {
    @MainActor static let entries: [ComponentEntry] = [
        ToolbarPage.entry,
        ToolbarButtonPage.entry,
        PanelPage.entry,
        TabsPage.entry,
        PageIndicatorPage.entry,
    ]
}
