import SwiftUI
import UIKit

/// True Gaussian blur of whatever sits behind this view — no vibrancy tint.
///
/// SwiftUI `Material`s and UIKit's `.systemXxxMaterial` blur styles are blur
/// *plus* an adaptive gray tint calibrated to Apple's standard dark surface
/// (~RGB 28,28,30). Our `IMTheme.Surface.page` sits below that at 12,12,13, so
/// the tint reads as a brightness *lift* — exactly wrong for a modal overlay,
/// which should feel like the world is dimming behind it. This primitive
/// bypasses the tint and renders only the blur, so the substrate's own
/// brightness comes through untouched.
///
/// The dark-mode scrim used by the modal overlays (`IMDarkScrim`) is internal.
/// For a paused-world backdrop (blur + scrim, with an optional substrate
/// crossfade) reach for `.imPausedBackdrop(_:)` rather than composing the stack
/// by hand; for a blocking, dismissable layer use `.imActionsOverlay`.
///
/// Mechanism: instantiate `UIVisualEffectView` with any blur style so iOS
/// constructs the internal `_UIVisualEffectBackdropView` (the layer that
/// actually samples and filters what's behind), then swap that backdrop's
/// filter stack to a single `gaussianBlur` CAFilter and hide the sibling tint
/// subview. `CAFilter` is private — reached via `NSClassFromString` — and
/// has been stable since iOS 9; the same path is used by every shipping app
/// that wants frosted glass without the system tint.
public struct IMBackdropBlur: View {
    /// Gaussian blur radius. Larger values blur more aggressively. The
    /// system `.systemThinMaterial` was roughly equivalent to a 20pt blur.
    public var radius: CGFloat

    nonisolated public init(radius: CGFloat = IMTheme.Overlay.blurRadius) {
        self.radius = radius
    }

    public var body: some View {
        PureBlurRepresentable(radius: radius)
    }
}

/// `UIViewRepresentable` bridge that hosts a `PureBlurView` and forwards
/// radius updates into it when SwiftUI re-renders the representable.
private struct PureBlurRepresentable: UIViewRepresentable {
    var radius: CGFloat

    func makeUIView(context: Context) -> PureBlurView {
        PureBlurView(radius: radius)
    }

    func updateUIView(_ uiView: PureBlurView, context: Context) {
        uiView.update(radius: radius)
    }
}

/// `UIVisualEffectView` subclass that replaces the system blur's filter stack
/// with a single `gaussianBlur` and hides the tint overlay.
private final class PureBlurView: UIVisualEffectView {
    private var currentRadius: CGFloat
    // Cached on first successful discovery so subsequent re-applications
    // skip the subview iteration + string introspection. Weak so UIKit can
    // tear down and recreate the backdrop on window attach; the
    // `superview == self` check below detects a stale reference and falls
    // through to a fresh search.
    private weak var cachedBackdrop: UIView?

    /// Create a `PureBlurView` with the given initial Gaussian blur radius.
    init(radius: CGFloat) {
        self.currentRadius = radius
        // We still need a UIBlurEffect at init so UIKit instantiates the
        // backdrop subview. The effect's own blur radius and tint get
        // overridden once we swap in our own filter below.
        super.init(effect: UIBlurEffect(style: .regular))
        applyPureBlur()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Update the blur radius. No-ops when the radius is unchanged to avoid
    /// unnecessary CAFilter rebuilds.
    func update(radius: CGFloat) {
        guard radius != currentRadius else { return }
        currentRadius = radius
        applyPureBlur()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        // Re-apply after the view enters a window — UIKit can re-create the
        // backdrop subview on attach, which resets our filter swap. Removal
        // (`window == nil`) has nothing to re-apply.
        guard window != nil else { return }
        applyPureBlur()
    }

    private func applyPureBlur() {
        if let backdrop = cachedBackdrop, backdrop.superview == self {
            installGaussianFilter(on: backdrop.layer)
            return
        }
        // The backdrop subview is the only one whose class name contains
        // "BackdropView" — it owns the layer that samples the content behind.
        // Sibling subviews are tint/vibrancy overlays we want hidden.
        for subview in subviews {
            let className = String(describing: type(of: subview))
            if className.contains("BackdropView") {
                cachedBackdrop = subview
                installGaussianFilter(on: subview.layer)
            } else {
                subview.alpha = 0
            }
        }
    }

    private func installGaussianFilter(on layer: CALayer) {
        guard
            let filterClass = NSClassFromString("CAFilter") as? NSObject.Type,
            let blur = filterClass.perform(
                NSSelectorFromString("filterWithType:"),
                with: "gaussianBlur"
            )?.takeUnretainedValue() as? NSObject
        else {
            return
        }
        blur.setValue(currentRadius, forKey: "inputRadius")
        // Without this the blur visibly samples transparent pixels outside
        // the view bounds and produces a vignette at the edges.
        blur.setValue(true, forKey: "inputNormalizeEdges")
        layer.filters = [blur]
    }
}

/// Dark-mode-only full-screen black scrim that pairs with `IMBackdropBlur` on
/// modal overlays. The pure-blur backdrop in dark mode shows
/// `IMTheme.Surface.page` (12,12,13) verbatim — readable but not demoted
/// enough to feel "the world is paused." Layering pure `Color.black` over the
/// blur pulls the apparent brightness below the substrate without inventing a
/// new color. Light mode doesn't need this — 242,242,247 reads as a demoted
/// backdrop on its own once foreground content lands.
struct IMDarkScrim: View {
    /// Black scrim opacity. Applied only in dark mode; ignored in light mode.
    let opacity: Double
    @Environment(\.colorScheme) private var colorScheme

    /// Create a dark scrim with the given opacity. Defaults to
    /// `IMTheme.Overlay.scrimOpacity`.
    init(opacity: Double = IMTheme.Overlay.scrimOpacity) {
        self.opacity = opacity
    }

    var body: some View {
        if colorScheme == .dark {
            Color.black
                .opacity(opacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
    }
}

// MARK: - Previews

struct BackdropBlurPreviewContent: View {
    var body: some View {
        ZStack {
            // Colorful gradient substrate so the tint-free Gaussian blur
            // is easy to verify — no vibrancy lift, just a pure frosted
            // softening of the colors below.
            LinearGradient(
                stops: [
                    .init(color: .indigo,  location: 0.0),
                    .init(color: .purple,  location: 0.25),
                    .init(color: .pink,    location: 0.5),
                    .init(color: .orange,  location: 0.75),
                    .init(color: .yellow,  location: 1.0),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: IMTheme.Spacing.xl) {
                // Clear pane — shows the raw gradient, no blur.
                RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                    .fill(.clear)
                    .frame(height: 120)
                    .overlay(
                        Text("No blur")
                            .font(.headline)
                            .foregroundStyle(.white)
                    )

                // Pure-blur pane — no vibrancy tint, just Gaussian softening.
                RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                    .fill(.clear)
                    .frame(height: 120)
                    .overlay(
                        IMBackdropBlur(radius: IMTheme.Overlay.blurRadius)
                            .clipShape(
                                RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                            )
                    )
                    .overlay(
                        Text("IMBackdropBlur (radius \(Int(IMTheme.Overlay.blurRadius)))")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .imElevation(.text)
                    )
            }
            .padding(IMTheme.Spacing.xl)
        }
    }
}

#Preview("IMBackdropBlur") {
    BackdropBlurPreviewContent()
}

#Preview("IMBackdropBlur · Dark") {
    BackdropBlurPreviewContent()
        .preferredColorScheme(.dark)
}
