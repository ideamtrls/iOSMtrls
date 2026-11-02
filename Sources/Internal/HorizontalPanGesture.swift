import SwiftUI
import UIKit

/// A horizontal-only drag for the package's swipe surfaces (`IMCarousel`,
/// `IMSwipeableRow`, `IMCardStack`). On iOS 18+ a SwiftUI `DragGesture`
/// inside a vertical `ScrollView` claims the touch, so a vertical swipe that
/// starts on it never scrolls the outer view. This wraps a
/// `UIPanGestureRecognizer` instead, whose delegate refuses to begin unless
/// the movement leans horizontal — a vertical swipe fails it immediately and
/// the enclosing scroll view takes it.
///
/// Once begun it reports both axes, in SwiftUI points: `onChanged` gets the
/// live translation; `onEnded` gets the final translation plus a
/// velocity-projected end translation (the
/// `DragGesture.predictedEndTranslation` analogue). The translation counts
/// from where the pan began, which can be well into a quick flick, so a
/// caller decides direction by the predicted end, never by the translation
/// alone. A cancelled pan reports a zero-travel end, which every caller
/// treats as "no commit" — the drag settles back to its rest point.
struct IMHorizontalPanGesture: UIGestureRecognizerRepresentable {
    let onChanged: (_ translation: CGSize) -> Void
    let onEnded: (_ translation: CGSize, _ predictedEndTranslation: CGSize) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        let travel = context.converter.localTranslation ?? .zero
        let translation = CGSize(width: travel.x, height: travel.y)
        switch recognizer.state {
        case .began, .changed:
            onChanged(translation)
        case .ended:
            let velocity = context.converter.localVelocity ?? .zero
            onEnded(translation, CGSize(
                width: translation.width + Self.projectedDistance(velocity: velocity.x),
                height: translation.height + Self.projectedDistance(velocity: velocity.y)
            ))
        case .cancelled:
            onEnded(.zero, .zero)
        default:
            break
        }
    }

    /// Whether a pan may begin: both the travel so far and the current
    /// velocity must lean horizontal, so an ambiguous diagonal (or a tie)
    /// goes to the scroll view.
    nonisolated static func leansHorizontal(translation: CGPoint, velocity: CGPoint) -> Bool {
        abs(translation.x) > abs(translation.y) && abs(velocity.x) >= abs(velocity.y)
    }

    /// Distance a release at `velocity` (points/s) would coast under the
    /// standard scroll-view deceleration — the same projection UIKit's own
    /// paging uses.
    nonisolated static func projectedDistance(velocity: CGFloat) -> CGFloat {
        let rate = UIScrollView.DecelerationRate.normal.rawValue
        return velocity * rate / (1 - rate) / 1000
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            return IMHorizontalPanGesture.leansHorizontal(
                translation: pan.translation(in: pan.view),
                velocity: pan.velocity(in: pan.view)
            )
        }
    }
}
