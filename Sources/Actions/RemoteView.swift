import SwiftUI

extension View {
    /// Marks this view as one of the views a remote switches between, so it
    /// stays as it was left, scroll position included, while another shows.
    /// Keep every view in the tree, stacked in a `ZStack`, and flip `isShowing`
    /// inside `imInstantSwitch` rather than swapping views in and out.
    ///
    /// While hidden the view draws nothing, takes no touches, and is out of
    /// VoiceOver, its scroll indicators included.
    ///
    /// ```swift
    /// ZStack {
    ///     FeedView().imRemoteView(isShowing: view == .feed)
    ///     AlertsView().imRemoteView(isShowing: view == .alerts)
    /// }
    /// ```
    public func imRemoteView(isShowing: Bool) -> some View {
        opacity(isShowing ? 1 : 0)
            .allowsHitTesting(isShowing)
            .disabled(!isShowing)
            .accessibilityHidden(!isShowing)
            .scrollIndicators(isShowing ? .automatic : .never)
    }
}
