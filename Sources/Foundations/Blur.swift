import CoreGraphics

/// The library's two blurs of what sits behind: pure Gaussian blurs with no
/// tint or saturation boost, named by how much of the scene they keep.
///
/// ```swift
/// ZStack {
///     IMRemoteImage(url: cover)
///     IMBackdropBlur(.frost)
/// }
/// ```
///
/// - ``frost`` is what frosted surfaces blur the screen behind them by: cards,
///   sections, banners, the art bar strip and sheets in a frosted app.
/// - ``mist`` is lighter: the screen behind the actions overlay, the
///   spotlight, alerts and the loading overlay, a picture stilled in place
///   (`imPausedBackdrop`), and `IMBackdropBlur` by default.
///
/// The art behind a scene (`imArtBackdrop`) has blurs of its own, set by how
/// much of the picture it keeps.
public enum IMBlur: Sendable, Hashable, CaseIterable {
    /// The frosted surfaces' blur: a Gaussian radius of 24 pt.
    case frost
    /// The lighter blur behind modal overlays and of a stilled picture: a
    /// Gaussian radius of 20 pt.
    case mist

    /// The Gaussian blur radius, in points.
    public var radius: CGFloat {
        switch self {
        case .frost: 24
        case .mist: 20
        }
    }
}
