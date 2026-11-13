import SwiftUI
import UIKit

/// Keeps the system's swipe back working under the panel chromes.
///
/// Both chromes hide the navigation bar (`imPanelBar`) and draw their own.
/// With the bar hidden, the navigation controller's own delegate for its pop
/// gestures (the edge swipe and iOS 26's content swipe) turns every touch
/// away before either gesture can begin, so a panel could only be left
/// through its back chip. SwiftUI has no modifier that hides the bar and
/// keeps the swipe, so this bridge drops to UIKit for one thing: while a
/// panel is the top of its stack, a stand-in delegate
/// (`IMPanelPopGestureDelegate`) answers for both pop gestures and lets them
/// begin; once the panel leaves the top, the system's delegate is back. The
/// pop itself, its finger tracking, and Reduce Motion stay the system's.
///
/// Attached by `imPanelBar` behind the destination's content: an empty,
/// untouchable view controller whose only job is to hear the panel appear
/// and disappear.
struct IMPanelSwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> IMPanelSwipeBackController {
        IMPanelSwipeBackController()
    }

    func updateUIViewController(_ controller: IMPanelSwipeBackController, context: Context) {}
}

/// Hands its panel to the stack's pop delegate once the panel is on screen
/// as the top, and takes it back when the panel leaves. The timing is
/// UIKit's own: a push or pop has finished by `viewDidAppear`, and a
/// cancelled swipe never sends `viewDidDisappear`.
final class IMPanelSwipeBackController: UIViewController {
    /// The navigation controller and stack entry this panel handed over,
    /// remembered because a popped panel has left its stack by the time it
    /// hears `viewDidDisappear`.
    private weak var stack: UINavigationController?
    private weak var entry: UIViewController?

    override func loadView() {
        view = UIView()
        view.isUserInteractionEnabled = false
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard let stack = navigationController, let entry = stackEntry(in: stack) else { return }
        self.stack = stack
        self.entry = entry
        IMPanelPopGestureDelegate.delegate(for: stack).activate(panel: entry)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        guard let stack, let entry else { return }
        IMPanelPopGestureDelegate.delegate(for: stack).deactivate(panel: entry)
    }

    /// The view controller in `stack.viewControllers` that hosts this panel:
    /// the ancestor whose parent is the navigation controller.
    private func stackEntry(in stack: UINavigationController) -> UIViewController? {
        var candidate: UIViewController = self
        while let parent = candidate.parent {
            if parent === stack { return candidate }
            candidate = parent
        }
        return nil
    }
}

/// Where each navigation controller keeps its `IMPanelPopGestureDelegate`.
@MainActor private var popGestureDelegateKey: UInt8 = 0

/// The pop gestures' delegate while a panel is the top of the stack. One per
/// navigation controller, retained by it, so a gesture never outlives its
/// delegate.
///
/// A pop begins only when there is something to pop to, no push or pop is
/// already running, and the panel that handed over is still the top, and then
/// only if the system's delegate would begin it too. The system's delegate
/// also answers which touches each gesture takes and which other gestures it
/// runs with, so a content swipe over a horizontal scroll view, a carousel
/// or a swipeable row still moves that content. Two orderings the system's
/// delegate keeps to itself are restated here, so they hold as on a plain
/// push: a swipe from the edge goes to the pop before any gesture in the
/// panel, and the content swipe waits for the edge swipe to fail.
@MainActor
private final class IMPanelPopGestureDelegate: NSObject, UIGestureRecognizerDelegate {
    private weak var stack: UINavigationController?
    /// The top panel this delegate stands in for, `nil` while the system's
    /// delegate is in place.
    private weak var panel: UIViewController?
    /// The system's delegate for each pop gesture, put back on deactivation.
    /// Held weakly, as the gesture holds its own delegate: the navigation
    /// controller owns it, and this object must never extend its life.
    private var systemDelegates: [ObjectIdentifier: WeakDelegate] = [:]

    private struct WeakDelegate {
        weak var value: (any UIGestureRecognizerDelegate)?
    }

    private init(stack: UINavigationController) {
        self.stack = stack
    }

    static func delegate(for stack: UINavigationController) -> IMPanelPopGestureDelegate {
        if let existing = objc_getAssociatedObject(stack, &popGestureDelegateKey) as? IMPanelPopGestureDelegate {
            return existing
        }
        let created = IMPanelPopGestureDelegate(stack: stack)
        objc_setAssociatedObject(stack, &popGestureDelegateKey, created, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return created
    }

    private var edgeSwipe: UIGestureRecognizer? { stack?.interactivePopGestureRecognizer }
    private var contentSwipe: UIGestureRecognizer? { stack?.interactiveContentPopGestureRecognizer }

    func activate(panel: UIViewController) {
        self.panel = panel
        for gesture in [edgeSwipe, contentSwipe].compactMap({ $0 }) where gesture.delegate !== self {
            if let system = gesture.delegate {
                systemDelegates[ObjectIdentifier(gesture)] = WeakDelegate(value: system)
            }
            gesture.delegate = self
        }
    }

    /// Puts the system's delegates back, unless another panel has handed
    /// over since (a panel pushed onto this one appears before this one
    /// hears it disappear).
    func deactivate(panel: UIViewController) {
        guard self.panel === panel else { return }
        self.panel = nil
        for gesture in [edgeSwipe, contentSwipe].compactMap({ $0 }) where gesture.delegate === self {
            gesture.delegate = systemDelegates[ObjectIdentifier(gesture)]?.value
        }
    }

    private func systemDelegate(of gesture: UIGestureRecognizer) -> (any UIGestureRecognizerDelegate)? {
        systemDelegates[ObjectIdentifier(gesture)]?.value
    }

    // MARK: UIGestureRecognizerDelegate

    func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
        guard let stack, let panel,
              stack.viewControllers.count > 1,
              stack.topViewController === panel,
              stack.transitionCoordinator == nil
        else { return false }
        return systemDelegate(of: gesture)?.gestureRecognizerShouldBegin?(gesture) ?? true
    }

    func gestureRecognizer(_ gesture: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        systemDelegate(of: gesture)?.gestureRecognizer?(gesture, shouldReceive: touch) ?? true
    }

    func gestureRecognizer(
        _ gesture: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
        systemDelegate(of: gesture)?.gestureRecognizer?(gesture, shouldRecognizeSimultaneouslyWith: other) ?? false
    }

    func gestureRecognizer(
        _ gesture: UIGestureRecognizer,
        shouldRequireFailureOf other: UIGestureRecognizer
    ) -> Bool {
        // The content swipe covers what the edge swipe doesn't.
        if gesture === contentSwipe, other === edgeSwipe { return true }
        return systemDelegate(of: gesture)?.gestureRecognizer?(gesture, shouldRequireFailureOf: other) ?? false
    }

    func gestureRecognizer(
        _ gesture: UIGestureRecognizer,
        shouldBeRequiredToFailBy other: UIGestureRecognizer
    ) -> Bool {
        // A swipe from the edge is the pop's first, even over a horizontal
        // scroll view or pan in the panel. The edge swipe fails at once on a
        // touch away from the edge, so nothing else waits on it there.
        if gesture === edgeSwipe, let panelView = panel?.viewIfLoaded, other.view?.isDescendant(of: panelView) == true {
            return true
        }
        return systemDelegate(of: gesture)?.gestureRecognizer?(gesture, shouldBeRequiredToFailBy: other) ?? false
    }
}
