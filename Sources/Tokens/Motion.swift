import SwiftUI

// The app-facing motion primitives. iOSMtrls owns motion the way it owns
// spacing and color: apps should not hand-roll `withAnimation`/`withTransaction`
// for structural view changes. Reach for a native affordance first (a
// navigation push, a `.sheet`, a `Picker`); when a scene must swap its own
// content in place, reach for one of these two — never a bespoke transaction.
// Everything here is Reduce Motion–aware and tuned from `IMTheme.Motion`, so
// the whole system slows, stills, and re-tunes together.

/// Swap a scene's root content **instantly**, tab-bar style — the destination
/// is simply *there*, with no slide or fade, exactly as if a system tab bar had
/// switched it. Wrap the state change that selects the new root (the view flip
/// plus any panel/selection resets that should land already-settled on the
/// destination) in this call.
///
/// This is iOSMtrls's answer to "how do I switch between a scene's top-level
/// views" — use it instead of a raw `withTransaction(\.disablesAnimations, …)`.
/// It suppresses the `.animation(_:value:)` slide baked into `.imPanel` and any
/// scene-level value animation, so nothing animates across the swap.
///
/// Keep overlay *dismissals* (closing the actions menu that triggered the swap)
/// **outside** the closure — those should still fade normally over the
/// already-swapped view:
///
/// ```swift
/// imInstantSwitch { model.currentView = .alerts }   // instant root swap
/// showMenu = false                                   // menu still fades away
/// ```
@MainActor
public func imInstantSwitch(_ changes: () -> Void) {
    withTransaction(\.disablesAnimations, true, changes)
}

extension View {
    /// Crossfade this view whenever `value` changes — the app-level primitive
    /// for a root/phase swap that legitimately *wants* motion (a sign-in wizard
    /// advancing a step, a screen changing mode) rather than the instant
    /// tab-bar swap of `imInstantSwitch`.
    ///
    /// Prefer this to a hand-rolled `.transition`/`withAnimation`: the fade uses
    /// the package's own `tokens.motion.overlayFade` ease, and it honors Reduce
    /// Motion — under `\.accessibilityReduceMotion` the swap is instant with no
    /// fade at all. Keying is by a `Hashable` value, so give it whatever drives
    /// the content (the wizard phase, the selected mode):
    ///
    /// ```swift
    /// Group {
    ///     switch phase {
    ///     case .email:    EmailStep()
    ///     case .password: PasswordStep()
    ///     case .done:     DoneStep()
    ///     }
    /// }
    /// .imCrossfade(value: phase)
    /// ```
    public func imCrossfade<Value: Hashable>(value: Value) -> some View {
        modifier(IMCrossfadeModifier(value: value))
    }
}

/// Reduce-Motion–aware crossfade keyed on a `Hashable` value. Re-identifies
/// the content on each change so the outgoing and incoming subtrees crossfade
/// inside a stable container; the fade timing comes from `motion.overlayFade`
/// and drops to nothing (instant) under Reduce Motion.
private struct IMCrossfadeModifier<Value: Hashable>: ViewModifier {
    let value: Value

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        ZStack {
            content
                .id(value)
                .transition(.opacity)
        }
        .animation(tokens.motion.resolvedOrNil(tokens.motion.overlayFade, reduceMotion: reduceMotion), value: value)
    }
}

// MARK: - Reduce-Motion policy

extension IMTokens.Motion {
    /// The single place the Reduce-Motion collapse lives. A component passes its
    /// own full-motion spring; when Reduce Motion is on the animation softens to
    /// the gentle `overlayFade`, otherwise the full spring passes through. Every
    /// animated primitive routes its spring through here so the whole system
    /// softens by one policy instead of each site re-deciding the fallback.
    public func resolved(_ full: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? overlayFade : full
    }

    /// Reduce-Motion resolver for sites that should animate to *nothing* (a
    /// `nil` animation) under Reduce Motion rather than softening to
    /// `overlayFade` — an underline slide, a FAB lift, a crossfade that simply
    /// snaps. Returns the full spring when Reduce Motion is off.
    public func resolvedOrNil(_ full: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : full
    }
}
