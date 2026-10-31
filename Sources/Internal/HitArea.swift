import SwiftUI

/// The smallest hit area a tappable control gets, per Apple's Human Interface
/// Guidelines: 44 × 44 pt.
private let imMinimumHitLength: CGFloat = 44

/// A rectangle centered on the view's bounds and grown, on each axis that is
/// shorter than 44 pt, to 44 pt. Axes already 44 pt or longer keep the bounds.
/// Used as an interaction content shape, so it moves no pixels and no layout —
/// only where a touch lands.
struct IMMinimumHitShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        Path(rect.insetBy(
            dx: min(0, (rect.width - imMinimumHitLength) / 2),
            dy: min(0, (rect.height - imMinimumHitLength) / 2)
        ))
    }
}

extension View {
    /// Gives this view a hit area of at least 44 × 44 pt, centered on it,
    /// without changing its layout or drawing. Apply it to a button's label
    /// (in place of `.contentShape(Rectangle())`) so a control that draws
    /// smaller than 44 pt still takes taps across the full HIG minimum; a
    /// view already at least 44 pt on an axis keeps its own bounds on it.
    func imMinimumHitArea() -> some View {
        contentShape(.interaction, IMMinimumHitShape())
    }
}
