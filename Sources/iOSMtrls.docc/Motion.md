# Motion

Motion belongs to the package. Apps change state, and the components decide how the screen
moves.

## Overview

iOSMtrls treats motion the way it treats spacing and color. It is a design-system decision,
tuned once and applied everywhere. An app built on the library does not call `withAnimation`,
`.animation(_:value:)`, `.transition(_:)`, or `withTransaction` to change its structure. It sets
state, and the motion comes from one of two places.

1. **Native containers.** Navigation pushes (``SwiftUICore/View/imPanel(item:title:content:)`` is a
   styled `NavigationStack` push), system pickers, and menus animate the way the system animates
   them. That includes interactive gestures such as the back-swipe and the system's Reduce Motion
   handling. The package adds no animation code on top of them.
2. **Package components.** Every component that animates owns its timing: sheets, banners,
   toasts, alerts, the actions overlay, tabs, carousels, card stacks, swipeable rows,
   disclosure groups, the FAB, and button presses. Timing comes from ``IMTokens/Motion``, so the
   whole system re-tunes together. See <doc:Theming>.

When a scene needs to change its own content in place, there are exactly two app-facing
primitives.

### Switch instantly with imInstantSwitch

``imInstantSwitch(_:)`` swaps a scene's root content the way a system tab bar does: the
destination is simply there, with no slide or fade. Wrap the state change that selects the new
root, plus any resets that should land already settled. Keep the dismissal of the menu that
triggered the switch outside the closure, so the menu still fades away over the new view.

```swift
IMActionGridButton(systemImage: "bell", title: "Alerts") {
    imInstantSwitch { root = .alerts }   // instant root swap
    showsActions = false                 // the menu still fades out
}
```

### Crossfade with imCrossfade

``SwiftUICore/View/imCrossfade(value:)`` crossfades a view whenever a `Hashable` value changes. Use
it for a swap that should be seen, such as a sign-in flow advancing a step or a screen changing
mode. The fade uses the `overlayFade` token.

```swift
enum Step: Hashable { case email, password, done }

struct SignInFlow: View {
    @State private var step: Step = .email

    var body: some View {
        Group {
            switch step {
            case .email:
                Button("Continue") { step = .password }.buttonStyle(.imPrimary)
            case .password:
                Button("Sign In") { step = .done }.buttonStyle(.imPrimary)
            case .done:
                Text("Welcome back")
            }
        }
        .imCrossfade(value: step)
    }
}
```

### Reduce Motion

Every animating component reads `accessibilityReduceMotion` and adjusts itself. Nothing is
required of the app.

- Slide-in presentations, such as sheets, banners, and toasts, become fades.
- Presentation and settle springs soften to the gentle `overlayFade` ease. Motion that only
  decorates, such as the tab underline slide, the FAB fading out of an overlay's way, and
  ``SwiftUICore/View/imCrossfade(value:)``, becomes instant.
- Skeleton shimmer (``SwiftUICore/View/imShimmer()``) renders static.
- Drag tracking stays 1:1 under the finger, since direct manipulation is exempt. Only the
  release, settle, and removal animations change.

### Building your own animated component

If you build a component on top of iOSMtrls and it needs to animate, take its timing from the
environment's ``IMTokens/Motion``. Route each full-motion animation through
``IMTokens/Motion/resolved(_:reduceMotion:)``, which softens to `overlayFade`, or
``IMTokens/Motion/resolvedOrNil(_:reduceMotion:)``, which drops to no animation. Your component
then follows the same Reduce Motion policy as the rest of the system.

```swift
struct PulseDot: View {
    let isActive: Bool
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Circle()
            .fill(isActive ? Color.accentColor : IMTheme.Icon.muted)
            .frame(width: 10, height: 10)
            .scaleEffect(isActive ? 1.3 : 1)
            .animation(
                tokens.motion.resolvedOrNil(tokens.motion.snapSpring, reduceMotion: reduceMotion),
                value: isActive
            )
    }
}
```

If an app needs motion that no component or primitive covers, treat that as a gap in the
package and fill it there. Hand-rolled animation at the app layer drifts from the system's
timing and from its Reduce Motion behavior.
