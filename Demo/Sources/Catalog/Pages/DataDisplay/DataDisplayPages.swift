import SwiftUI

/// The Data Display category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Digest/Demo.md →
/// "Adding a component page").
enum DataDisplayPages {
    @MainActor static let entries: [ComponentEntry] = [
        AvatarPage.entry,
        TagPage.entry,
        BadgePage.entry,
        RemoteImagePage.entry,
        ArtThumbnailPage.entry,
        ArtCardPage.entry,
        ArtBackdropPage.entry,
        ArtRowsPage.entry,
        TimelinePage.entry,
        CardStackPage.entry,
        CarouselPage.entry,
    ]
}
