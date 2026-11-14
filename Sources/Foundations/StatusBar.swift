import SwiftUI
import UIKit

/// The status bar's icons: light, dark, or following what's under them.
/// Mirrors UIKit's `UIStatusBarStyle` names.
public enum IMStatusBarStyle: Sendable, Hashable {
    /// Follows the tone under the status bar: the tone the art at the top
    /// reports (or `imStatusBarTone(_:)`), else the color scheme — dark
    /// icons over light, light icons over dark.
    case automatic
    /// Light icons, for a dark background.
    case lightContent
    /// Dark icons, for a light background.
    case darkContent
}

extension View {
    /// Sets the status bar's icons for the scene this view roots. Attach it
    /// once, to the scene's root view.
    ///
    /// `.automatic` (the default) follows the tone under the status bar: the
    /// art backdrop and art rows report theirs (the mode's, or the `tone`
    /// you gave them), as does `imStatusBarTone(_:)`; elsewhere the color
    /// scheme decides. It follows every change of either, including a switch
    /// of the system's appearance. `.lightContent` and `.darkContent` pin the
    /// icons.
    ///
    /// SwiftUI has no status-bar style modifier, so the library shows a
    /// clear window over the scene, which takes no touches and holds nothing
    /// for VoiceOver, whose controller answers the style: UIKit takes the
    /// status bar from the topmost window. The window leaves with this view.
    ///
    /// ```swift
    /// MusicScene()
    ///     .imStatusBar()
    /// ```
    public func imStatusBar(_ style: IMStatusBarStyle = .automatic) -> some View {
        modifier(IMStatusBarModifier(style: style))
    }

    /// Declares the tone under the status bar while this view shows, for
    /// content the library doesn't wash: a sharp photo or a dark hero under
    /// the bar. An `imStatusBar()` above it follows the tone.
    ///
    /// ```swift
    /// HeroPhoto(artist)
    ///     .imStatusBarTone(.dark)
    /// ```
    public func imStatusBarTone(_ tone: IMArtTone) -> some View {
        transformPreference(IMArtTonePreferenceKey.self) { $0 = $0 ?? tone }
    }
}

/// `imStatusBar`: reads the tone reported up the tree and keeps the overlay
/// window's style in step with it.
private struct IMStatusBarModifier: ViewModifier {
    let style: IMStatusBarStyle

    /// The tone the content reports, or `nil` when nothing does.
    @State private var reportedTone: IMArtTone?
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(IMArtTonePreferenceKey.self) { reportedTone = $0 }
            .background {
                IMStatusBarWindow(style: resolvedStyle)
                    .frame(width: 0, height: 0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }

    private var resolvedStyle: UIStatusBarStyle {
        style.resolved(reportedTone: reportedTone, colorScheme: colorScheme)
    }
}

extension IMStatusBarStyle {
    /// The UIKit style for this choice: pinned, or for `.automatic` the
    /// reported tone's (light icons over dark art), else the scheme's.
    func resolved(reportedTone: IMArtTone?, colorScheme: ColorScheme) -> UIStatusBarStyle {
        switch self {
        case .lightContent: return .lightContent
        case .darkContent: return .darkContent
        case .automatic:
            let tone = reportedTone ?? IMArtTone(colorScheme)
            return tone == .dark ? .lightContent : .darkContent
        }
    }
}

/// A zero-size anchor that, while it sits in a window, shows a clear,
/// untouchable, accessibility-hidden window on the same window scene whose
/// root controller answers `style`. UIKit takes the status bar from the
/// topmost window. The window hides and goes when the anchor leaves.
private struct IMStatusBarWindow: UIViewRepresentable {
    let style: UIStatusBarStyle

    func makeUIView(context: Context) -> Anchor {
        Anchor(style: style)
    }

    func updateUIView(_ anchor: Anchor, context: Context) {
        anchor.style = style
    }

    final class Anchor: UIView {
        private let controller: StyleController
        private var overlay: UIWindow?

        var style: UIStatusBarStyle {
            didSet {
                guard style != oldValue else { return }
                controller.style = style
                controller.setNeedsStatusBarAppearanceUpdate()
            }
        }

        init(style: UIStatusBarStyle) {
            self.style = style
            controller = StyleController(style: style)
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) is not supported")
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let scene = window?.windowScene else {
                overlay?.isHidden = true
                overlay = nil
                return
            }
            guard overlay == nil else { return }
            let overlay = UIWindow(windowScene: scene)
            overlay.rootViewController = controller
            overlay.isUserInteractionEnabled = false
            overlay.accessibilityElementsHidden = true
            overlay.isHidden = false
            self.overlay = overlay
        }
    }

    final class StyleController: UIViewController {
        var style: UIStatusBarStyle

        init(style: UIStatusBarStyle) {
            self.style = style
            super.init(nibName: nil, bundle: nil)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) is not supported")
        }

        override var preferredStatusBarStyle: UIStatusBarStyle { style }

        override func loadView() {
            let view = UIView()
            view.backgroundColor = .clear
            view.isUserInteractionEnabled = false
            self.view = view
        }
    }
}
