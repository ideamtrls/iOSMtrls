import SwiftUI
import UIKit

/// Light status bar content while this view is on screen, in both modes, for
/// a view whose top is dark or saturated art whatever the mode (the Music
/// scene, the Panel page's art-backed album). The status bar follows the
/// color scheme, and iOS 26 has no status-bar style modifier, so this shows a
/// clear, untouchable window over the app whose controller asks for light
/// content: UIKit takes the status bar style from the topmost window. The
/// window shows while this view is in one, so it leaves with the view.
/// Attach it with `.background { LightStatusBar() }`.
struct LightStatusBar: UIViewRepresentable {
    func makeUIView(context: Context) -> Anchor { Anchor() }
    func updateUIView(_ anchor: Anchor, context: Context) {}

    final class Anchor: UIView {
        private var overlay: UIWindow?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let scene = window?.windowScene else {
                overlay?.isHidden = true
                overlay = nil
                return
            }
            guard overlay == nil else { return }
            let overlay = UIWindow(windowScene: scene)
            overlay.rootViewController = LightContent()
            overlay.isUserInteractionEnabled = false
            overlay.accessibilityElementsHidden = true
            overlay.isHidden = false
            self.overlay = overlay
        }
    }

    private final class LightContent: UIViewController {
        override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    }
}
