# Theming

Re-tune spacing, radii, tints, input metrics, and motion through the environment. The signature
look stays fixed.

## Overview

iOSMtrls splits its design tokens into two tiers.

| Tier | Type | Contents | Overridable |
| --- | --- | --- | --- |
| Signature | ``IMTheme`` | Surface and page colors, the two-layer shadow recipe, hairline width, selection ring, text and icon colors, press feedback, modal blur | No |
| Style | ``IMTokens`` | Semantic tints, spacing scale, corner radii, input metrics, motion curves and gesture thresholds | Yes, per app or per subtree |

The signature tier is the reason the library exists, so it is locked. Swapping the inverted
white/black surfaces or the shadow recipe would produce a different design system, not a themed
one. Everything else rides the SwiftUI environment, and every component reads it from there.

### The locked signature

``IMTheme`` is a namespace of static tokens. Read them anywhere. They do not change at runtime.

- ``IMTheme/Surface/primary`` is the floating-surface fill: `systemBackground`, which is pure
  white in light mode and pure black in dark mode.
- ``IMTheme/Surface/page`` is the page behind those surfaces: `secondarySystemBackground` in
  light mode and RGB 12, 12, 13 in dark mode, just above black so black cards still read as
  lifted.
- ``IMTheme/Shadow`` holds the near and far layers that ``IMElevation`` composes. Both are
  stronger in dark mode, where a black shadow has to register against a near-black page.
- ``IMTheme/hairlineWidth`` (0.5 pt) and ``IMTheme/selectionRing`` define the outline drawn by
  ``SwiftUICore/View/imHairline(_:color:width:)``.

`IMTheme` also carries static copies of the style tokens (``IMTheme/Spacing``,
``IMTheme/Radius``, ``IMTheme/Semantic``, ``IMTheme/Motion``). They are the defaults that
``IMTokens/standard`` is built from. They do not reflect overrides.

### Override style tokens

Install a token set with ``SwiftUICore/View/imTokens(_:)-(IMTokens)``, or tweak the inherited set
in place with ``SwiftUICore/View/imTokens(_:)-3f3pw``. Overrides apply to the
receiver and its descendants, so you can theme a whole app or a single subtree.

```swift
@main
struct BrandApp: App {
    private static let tokens: IMTokens = {
        var tokens = IMTokens.standard
        tokens.radius = .init(sm: 4, md: 6, lg: 10)
        tokens.semantic.info = .teal
        return tokens
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .imTokens(Self.tokens)
        }
    }
}
```

```swift
// Loosen spacing for one screen only.
SettingsScreen()
    .imTokens { $0.spacing.lg = 20 }
```

Transforms compose. Each `.imTokens { … }` starts from whatever set its ancestors installed.

### Read tokens in your own views

Custom views that should follow overrides read the environment value instead of the
``IMTheme`` statics.

```swift
struct StatTile: View {
    let title: String
    let value: String
    @Environment(\.imTokens) private var tokens

    var body: some View {
        VStack(alignment: .leading, spacing: tokens.spacing.xs) {
            Text(title).font(.caption).foregroundStyle(IMTheme.Text.secondary)
            Text(value).font(.title2.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: tokens.blockInsets, radius: tokens.radius.md)
    }
}
```

``IMTokens`` derives the standard insets from the live spacing scale:
``IMTokens/rowInsets``, ``IMTokens/blockInsets``, ``IMTokens/listRowInsets``, and
``IMTokens/titleBarInsets``. The static ``SwiftUICore/EdgeInsets/imRow`` and
``SwiftUICore/EdgeInsets/imBlock`` shorthands are the same insets resolved against
``IMTokens/standard``.

### Semantic tints

``IMSemantic`` is the shared info, success, warning, and destructive axis that ``IMTag`` and
``IMBanner`` take. It resolves against ``IMTokens/semantic``, which also colors
`role: .destructive` button labels and destructive alert actions. Overriding
`semantic.destructive` re-tints every destructive label, banner, and tag in the subtree at once.

### Motion tokens

``IMTokens/Motion`` holds every spring, fade, and drag-dismiss threshold the components use.
Re-tuning one, for example `$0.motion.overlayFade = .easeInOut(duration: 0.3)`, retimes every
overlay that fades. Reduce Motion handling stays with the package. See <doc:Motion>.
