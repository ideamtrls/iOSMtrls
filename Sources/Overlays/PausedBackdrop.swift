import SwiftUI

/// The "paused world" backdrop — the blur-plus-scrim treatment that sits *behind*
/// foreground content to make the world read as stilled. Bundles a
/// `IMBackdropBlur` and a scrim into one modifier so call sites stop hand-rolling
/// the stack (and the crossfade that goes with it).
///
/// Two recipes, chosen with `IMPausedScrim`:
/// - `.modal` (default) — the canonical modal backdrop: pure Gaussian blur plus a
///   dark-mode-only black scrim at `IMTheme.Overlay.scrimOpacity`. Matches what
///   `.imAlert` / `.imLoadingOverlay` / `.imActionsOverlay` render under their content.
/// - `.page` — the photo-detail wash: blur plus a translucent `IMTheme.Surface.page`
///   tint, so a photo's color bleeds through while the page still reads as itself.
///
/// Apply it to the substrate you want paused (a photo, a scene). The receiver
/// becomes the blurred substrate; the blur and scrim layer on top, the whole
/// thing is full-bleed and non-interactive (touches pass through to whatever the
/// caller stacks above it). For a blocking, dismissable layer reach for
/// `.imActionsOverlay` / `.imAlert` instead — this is the decorative backdrop
/// only.
///
/// When the substrate changes identity behind the blur (a gallery swapping the
/// photo under the detail view), pass `crossfading:` and the modifier owns the
/// substrate cross-dissolve — Reduce Motion–aware (instant under
/// `\.accessibilityReduceMotion`), so the call site writes no animation code:
///
/// ```
/// ZStack {
///     photoView.imPausedBackdrop(.page, crossfading: currentPhoto.id)
///     DetailPanel(...)   // stays interactive above the backdrop
/// }
/// ```
public enum IMPausedScrim: Sendable, Hashable {
    /// Canonical modal backdrop: blur + a dark-mode-only black scrim at
    /// `IMTheme.Overlay.scrimOpacity` (light mode shows blur alone, matching
    /// `.imAlert` / `.imLoadingOverlay` / `.imActionsOverlay`).
    case modal
    /// Photo-detail wash: blur + a translucent `IMTheme.Surface.page` tint, so
    /// the substrate's color bleeds through while the page still reads as itself.
    case page
}

/// Opacity of the `.page` recipe's `Surface.page` wash — enough to demote the
/// blurred substrate to a backdrop while letting its color bleed through.
private let pausedPageWashOpacity: Double = 0.55

/// Substrate cross-dissolve timing for `crossfading:`. Bespoke (not a token): a
/// full-frame photo dissolve reads best a touch slower than `overlayFade`, and a
/// theme override must not be able to distort it.
private let pausedSubstrateCrossfade: Animation = .easeInOut(duration: 0.25)

extension View {
    /// Turn the receiver into a paused-world backdrop: blur it and lay a scrim
    /// over it, full-bleed and non-interactive. Default recipe is the canonical
    /// modal backdrop; pass `.page` for the photo-detail wash.
    ///
    /// The whole backdrop ignores the safe area and disables hit-testing — stack
    /// your interactive foreground above it. Attach to a scene-filling substrate.
    ///
    /// - Parameters:
    ///   - scrim: Which scrim recipe to layer over the blur. Defaults to `.modal`.
    ///   - blurRadius: Gaussian blur radius. Defaults to `IMTheme.Overlay.blurRadius`.
    public func imPausedBackdrop(
        _ scrim: IMPausedScrim = .modal,
        blurRadius: CGFloat = IMTheme.Overlay.blurRadius
    ) -> some View {
        modifier(IMPausedBackdropModifier(scrim: scrim, blurRadius: blurRadius))
    }

    /// Paused-world backdrop that also owns the substrate cross-dissolve. When
    /// `substrateID` changes, the receiver crossfades to its new content behind
    /// the (stable) blur — Reduce Motion–aware, so the swap is instant under
    /// `\.accessibilityReduceMotion` and the call site writes no animation code.
    ///
    /// - Parameters:
    ///   - scrim: Which scrim recipe to layer over the blur. Defaults to `.modal`.
    ///   - blurRadius: Gaussian blur radius. Defaults to `IMTheme.Overlay.blurRadius`.
    ///   - substrateID: Identity of the current substrate; a change crossfades it.
    public func imPausedBackdrop<ID: Hashable>(
        _ scrim: IMPausedScrim = .modal,
        blurRadius: CGFloat = IMTheme.Overlay.blurRadius,
        crossfading substrateID: ID
    ) -> some View {
        modifier(
            IMPausedBackdropCrossfadeModifier(
                scrim: scrim,
                blurRadius: blurRadius,
                substrateID: substrateID
            )
        )
    }
}

/// Static backdrop: substrate (the receiver) → blur → scrim, full-bleed and
/// non-interactive.
private struct IMPausedBackdropModifier: ViewModifier {
    let scrim: IMPausedScrim
    let blurRadius: CGFloat

    func body(content: Content) -> some View {
        ZStack {
            content
            IMBackdropBlur(radius: blurRadius)
            IMPausedScrimLayer(scrim: scrim)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// Crossfading backdrop: the substrate re-identifies on `substrateID` so it
/// cross-dissolves under a stable blur; the whole stack is full-bleed and
/// non-interactive. Reduce Motion drops the dissolve to an instant swap, matching
/// `imCrossfade`.
private struct IMPausedBackdropCrossfadeModifier<ID: Hashable>: ViewModifier {
    let scrim: IMPausedScrim
    let blurRadius: CGFloat
    let substrateID: ID

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        ZStack {
            // Only the substrate re-identifies and transitions; the blur and
            // scrim keep stable identity so they don't flash on each swap. The
            // blur samples the crossfading substrate live.
            content
                .id(substrateID)
                .transition(.opacity)

            IMBackdropBlur(radius: blurRadius)
            IMPausedScrimLayer(scrim: scrim)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .animation(tokens.motion.resolvedOrNil(pausedSubstrateCrossfade, reduceMotion: reduceMotion), value: substrateID)
    }
}

/// Renders the scrim for a given recipe. Reuses the internal `IMDarkScrim` for
/// `.modal`; `.page` is a translucent `Surface.page` wash.
private struct IMPausedScrimLayer: View {
    let scrim: IMPausedScrim

    var body: some View {
        switch scrim {
        case .modal:
            IMDarkScrim()
        case .page:
            IMTheme.Surface.page
                .opacity(pausedPageWashOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
    }
}

// MARK: - Previews

struct PausedBackdropPreviewContent: View {
    let scrim: IMPausedScrim

    /// Colorful substrate so the tint-free blur and the two scrim recipes are
    /// easy to tell apart.
    private var substrate: some View {
        LinearGradient(
            stops: [
                .init(color: .indigo, location: 0.0),
                .init(color: .purple, location: 0.35),
                .init(color: .pink,   location: 0.7),
                .init(color: .orange, location: 1.0),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            substrate.imPausedBackdrop(scrim)

            VStack(spacing: IMTheme.Spacing.md) {
                Text(scrim == .modal ? ".modal" : ".page")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text("Foreground stays crisp and interactive over the paused backdrop.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(IMTheme.Spacing.xl)
            .frame(maxWidth: 280)
            .imCard()
        }
    }
}

#Preview("IMPausedBackdrop · modal") {
    PausedBackdropPreviewContent(scrim: .modal)
}

#Preview("IMPausedBackdrop · page") {
    PausedBackdropPreviewContent(scrim: .page)
}

#Preview("IMPausedBackdrop · Dark") {
    PausedBackdropPreviewContent(scrim: .modal)
        .preferredColorScheme(.dark)
}
