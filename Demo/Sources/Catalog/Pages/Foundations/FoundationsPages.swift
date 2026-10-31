import SwiftUI

/// The Foundations category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Memory/Demo.md →
/// "Adding a component page").
enum FoundationsPages {
    @MainActor static let entries: [ComponentEntry] = [
        ColorPage.entry,
        TypographyPage.entry,
        PageHeaderPage.entry,
        SectionHeaderPage.entry,
        SpacingPage.entry,
        RadiusPage.entry,
        ElevationPage.entry,
        HairlinePage.entry,
        MotionPage.entry,
        ThemingPage.entry,
    ]
}
