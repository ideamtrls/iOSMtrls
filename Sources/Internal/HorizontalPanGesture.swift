import SwiftUI
import UIKit

/// A horizontal-only drag for the package's swipe surfaces (`IMCarousel`,
/// `IMSwipeableRow`). On iOS 18+ a SwiftUI `DragGesture` inside a vertical
/// `ScrollView` claims the touch, so a vertical swipe that starts on it never
/// scrolls the outer view. This wraps a `UIPanGestureRecognizer` instead,
/// whose delegate refuses to begin unless the movement leans horizontal — a
/// vertical swipe fails it immediately and the enclosing scroll view takes it.
///
/// Reports in SwiftUI points along x only: `onChanged` gets the live
/// translation; `onEnded` gets the final translation plus a velocity-projected
/// end translation (the `DragGesture.predictedEndTranslation` analogue). A
/// cancelled pan reports a zero-travel end, which every caller treats as "no
/// commit" — the drag settles back to its rest point.
struct IMHorizontalPanGesture: UIGestureRecognizerRepresentable {
    let onChanged: (_ translation: CGFloat) -> Void
    let onEnded: (_ translation: CGFloat, _ predictedEndTranslation: CGFloat) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        switch recognizer.state {
        case .began, .changed:
            onChanged(context.converter.localTranslation?.x ?? 0)
        case .ended:
            let translation = context.converter.localTranslation?.x ?? 0
            let velocity = context.converter.localVelocity?.x ?? 0
            onEnded(translation, translation + Self.projectedDistance(velocity: velocity))
        case .cancelled:
            onEnded(0, 0)
        default:
            break
        }
    }

    /// Distance a release at `velocity` (points/s) would coast under the
    /// standard scroll-view deceleration — the same projection UIKit's own
    /// paging uses.
    private static func projectedDistance(velocity: CGFloat) -> CGFloat {
        let rate = UIScrollView.DecelerationRate.normal.rawValue
        return velocity * rate / (1 - rate) / 1000
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        /// Both the travel so far and the current velocity must lean
        /// horizontal, so an ambiguous diagonal goes to the scroll view.
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            let translation = pan.translation(in: pan.view)
            let velocity = pan.velocity(in: pan.view)
            return abs(translation.x) > abs(translation.y) && abs(velocity.x) >= abs(velocity.y)
        }
    }
}
