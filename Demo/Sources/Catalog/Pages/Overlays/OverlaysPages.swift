import SwiftUI

/// The Overlays category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Digest/Demo.md →
/// "Adding a component page").
enum OverlaysPages {
    @MainActor static let entries: [ComponentEntry] = [
        SheetPage.entry,
        AlertPage.entry,
        ActionsOverlayPage.entry,
        SpotlightPage.entry,
        BackdropBlurPage.entry,
        PausedBackdropPage.entry,
    ]
}
