import SwiftUI

extension View {
    /// Softens scrolled content as it passes under the status bar, on a
    /// screen with no top bar. This is iOS 26's own soft scroll-edge effect:
    /// the blur and fade the system draws under a navigation bar.
    ///
    /// The system draws that effect only under a bar. A screen that hides its
    /// navigation bar, or has none, gets no effect: content scrolled to the
    /// top runs straight under the clock. That is the usual shape of an
    /// iOSMtrls screen, whose ``IMPageHeader`` scrolls away with its content.
    /// Attach this to the screen's scrolling root:
    ///
    /// ```swift
    /// ScrollView {
    ///     VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
    ///         IMPageHeader("Settings")
    ///         …
    ///     }
    /// }
    /// .imStatusBarEdge()
    /// ```
    ///
    /// It adds no inset and moves nothing. Nothing shows while the screen
    /// rests at the top; the effect appears as content scrolls under the
    /// status bar, and follows light and dark mode the way the system's does.
    ///
    /// A screen with its own top bar doesn't need it. Host the bar in
    /// `safeAreaBar(edge: .top)` and the system softens content under the bar
    /// and the status bar together.
    ///
    /// What makes the system draw the effect here is observed iOS 26
    /// behavior, not documented API, so re-check it on each iOS release. The
    /// system softens content only beneath a bar's elements: it skips a bar
    /// that draws nothing, and a bar with any height would push the content
    /// down. So this modifier sets the soft top scroll-edge style and puts,
    /// in a top `safeAreaBar`, a blank line of text clipped to zero height:
    /// an element that draws nothing, adds no inset, takes no touches, and is
    /// hidden from VoiceOver. If the system stops drawing the effect, the
    /// edge disappears and the layout stays unchanged.
    public func imStatusBarEdge() -> some View {
        modifier(IMStatusBarEdgeModifier())
    }
}

/// A top bar with no height that the system draws its soft edge under.
///
/// The system softens content only beneath a bar's elements. It skips a bar
/// that draws nothing (`Color.clear`, `EmptyView`) and a shape with no height,
/// and a bar with any height would push the content down. A blank line of
/// text clipped to zero height is an element that draws nothing and adds no
/// inset. It hangs above the bar's bottom edge, inside the status bar, so the
/// system's edge ends at the top of the content: a header resting just below
/// the status bar stays untouched until it scrolls up.
private struct IMStatusBarEdgeModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollEdgeEffectStyle(.soft, for: .top)
            .safeAreaBar(edge: .top, spacing: 0) {
                Text(verbatim: " ")
                    .frame(height: 0, alignment: .bottom)
                    .clipped()
                    .allowsHitTesting(false)
                    // `accessibilityHidden` alone leaves a " " text element in
                    // the tree that `axe` lists; the empty, hidden
                    // representation leaves none, with the same soft edge.
                    .accessibilityRepresentation { Color.clear.accessibilityHidden(true) }
            }
    }
}
