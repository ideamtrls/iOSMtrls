import SwiftUI
import UIKit

/// True Gaussian blur of whatever sits behind this view — no vibrancy tint.
///
/// SwiftUI `Material`s and UIKit's `.systemXxxMaterial` blur styles are blur
/// *plus* an adaptive gray tint calibrated to Apple's standard dark surface
/// (~RGB 28,28,30). Our `IMTheme.Surface.page` sits below that at 20,20,22, so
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
/// Mechanism: a `UIVisualEffectView` with a blur style, so iOS builds the
/// internal `_UIVisualEffectBackdropView` (the layer that samples and filters
/// what's behind), whose filter stack becomes a single `gaussianBlur`
/// `CAFilter` while the sibling tint subview is hidden. UIKit resolves the
/// effect again whenever the traits change and restores its filters and tint
/// in the next layout pass, so the view strips them again after every layout
/// pass: the blur is bare in light and dark mode, and after any switch
/// between them.
public struct IMBackdropBlur: View {
    /// How much it blurs: ``IMBlur/mist`` or ``IMBlur/frost``.
    public var blur: IMBlur

    /// Creates a blur of what sits behind this view, ``IMBlur/mist`` by
    /// default.
    nonisolated public init(_ blur: IMBlur = .mist) {
        self.blur = blur
    }

    public var body: some View {
        PureBlurRepresentable(radius: blur.radius)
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

/// `UIVisualEffectView` subclass that renders its backdrop through a single
/// `gaussianBlur` and hides the tint, in every appearance.
///
/// The `.regular` effect adapts to the appearance: when the view's traits
/// change (the app or the system turning dark or light), UIKit resolves the
/// effect again and, in the view's next layout pass, gives the backdrop its
/// own filters back (a blur and a `colorSaturate`) and shows the tint subview
/// again (in dark mode a 0.11 gray at 0.73 opacity, which lays a flat gray
/// over the blur). So the view strips the effect after every layout pass,
/// after UIKit's own, and a trait change asks for a layout pass; it strips
/// on creation and on entering a window too, where UIKit builds the backdrop.
private final class PureBlurView: UIVisualEffectView {
    private var radius: CGFloat
    /// The filter the backdrop was last given; `nil` after a new radius.
    private var gaussian: NSObject?

    /// Create a `PureBlurView` with the given Gaussian blur radius.
    init(radius: CGFloat) {
        self.radius = radius
        // Any blur effect makes UIKit build the backdrop subview; its own blur
        // and tint are replaced below.
        super.init(effect: UIBlurEffect(style: .regular))
        registerForTraitChanges(UITraitCollection.systemTraitsAffectingColorAppearance) { (view: PureBlurView, _: UITraitCollection) in
            view.setNeedsLayout()
        }
        stripEffect()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Update the blur radius. No-ops when the radius is unchanged.
    func update(radius: CGFloat) {
        guard radius != self.radius else { return }
        self.radius = radius
        gaussian = nil
        stripEffect()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        stripEffect()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        stripEffect()
    }

    /// The backdrop subview (the only one whose class name contains
    /// "BackdropView", the one that samples what's behind) renders through
    /// the Gaussian filter alone; every other subview, the tint, is hidden.
    private func stripEffect() {
        for subview in subviews {
            if String(describing: type(of: subview)).contains("BackdropView") {
                installGaussian(on: subview.layer)
            } else if subview.alpha != 0 {
                subview.alpha = 0
            }
        }
    }

    /// Gives the layer a new Gaussian filter as its only filter, unless the
    /// one it was last given is still all it holds, so a layout pass with
    /// nothing to undo commits nothing.
    private func installGaussian(on layer: CALayer) {
        if let gaussian, let filters = layer.filters, filters.count == 1,
           (filters[0] as AnyObject) === gaussian {
            return
        }
        guard let filter = makeGaussian() else { return }
        gaussian = filter
        layer.filters = [filter]
    }

    /// A private `CAFilter` (reached through `NSClassFromString`) of type
    /// `gaussianBlur` at `radius`.
    private func makeGaussian() -> NSObject? {
        guard
            let filterClass = NSClassFromString("CAFilter") as? NSObject.Type,
            let blur = filterClass.perform(
                NSSelectorFromString("filterWithType:"),
                with: "gaussianBlur"
            )?.takeUnretainedValue() as? NSObject
        else {
            return nil
        }
        blur.setValue(radius, forKey: "inputRadius")
        // Without this the blur samples transparent pixels outside the view's
        // bounds and vignettes its edges.
        blur.setValue(true, forKey: "inputNormalizeEdges")
        return blur
    }
}

/// Dark-mode-only full-screen black scrim that pairs with `IMBackdropBlur` on
/// modal overlays. The pure-blur backdrop in dark mode shows
/// `IMTheme.Surface.page` (20,20,22) verbatim — readable but not demoted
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
                        IMBackdropBlur(.mist)
                            .clipShape(
                                RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                            )
                    )
                    .overlay(
                        Text("IMBackdropBlur (mist)")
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
