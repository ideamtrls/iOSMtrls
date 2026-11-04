import SwiftUI

/// The Layout category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Digest/Demo.md →
/// "Adding a component page").
enum LayoutPages {
    @MainActor static let entries: [ComponentEntry] = [
        CardPage.entry,
        SectionPage.entry,
        DisclosurePage.entry,
        DividerPage.entry,
    ]
}
