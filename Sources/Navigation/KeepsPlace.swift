import SwiftUI

extension View {
    /// Keeps this view where it was while another view shows, scroll position
    /// included, for an app that switches between root views. Keep every view
    /// in the tree, stacked in a `ZStack`, and flip `isShowing` inside
    /// `imInstantSwitch` rather than swapping views in and out.
    ///
    /// While hidden the view draws nothing, takes no touches, and is out of
    /// VoiceOver, its scroll indicators included; the tone of its art doesn't
    /// reach the status bar.
    ///
    /// ```swift
    /// ZStack {
    ///     FeedView().imKeepsPlace(isShowing: view == .feed)
    ///     AlertsView().imKeepsPlace(isShowing: view == .alerts)
    /// }
    /// ```
    public func imKeepsPlace(isShowing: Bool) -> some View {
        opacity(isShowing ? 1 : 0)
            .allowsHitTesting(isShowing)
            .disabled(!isShowing)
            .accessibilityHidden(!isShowing)
            .scrollIndicators(isShowing ? .automatic : .never)
            // A hidden view's art doesn't decide the status bar.
            .transformPreference(IMArtTonePreferenceKey.self) { if !isShowing { $0 = nil } }
    }
}
