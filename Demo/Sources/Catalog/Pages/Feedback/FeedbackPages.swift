import SwiftUI

/// The Feedback category's entries, in sidebar order. Owned by this folder:
/// add a page file here and list its `entry` below (Digest/Demo.md →
/// "Adding a component page").
enum FeedbackPages {
    @MainActor static let entries: [ComponentEntry] = [
        BannerPage.entry,
        ToastPage.entry,
        LoadingOverlayPage.entry,
        ProgressPage.entry,
        SkeletonPage.entry,
        EmptyStatePage.entry,
    ]
}
