# Theming

Re-tune spacing, radii, tints, type roles, motion, and the surface fill through the
environment. The signature look stays fixed.

## Overview

iOSMtrls splits its design tokens into two tiers.

| Tier | Type | Contents | Overridable |
| --- | --- | --- | --- |
| Signature | ``IMTheme`` | Surface and page colors, the two-layer shadow recipe, hairline width, selection ring, text and icon colors, press feedback, modal blur | No |
| Style | ``IMTokens`` | Semantic tints, spacing scale, corner radii, type roles, motion curves and gesture thresholds, the surface fill | Yes, per app or per subtree |

The signature tier is the reason the library exists, so it is locked. Swapping the inverted
white/black surfaces or the shadow recipe would produce a different design system, not a themed
one. Everything else rides the SwiftUI environment, and every component reads it from there.

### The locked signature

``IMTheme`` is a namespace of static tokens. Read them anywhere. They do not change at runtime.

- ``IMTheme/Surface/primary`` is the floating-surface fill: `systemBackground`, which is pure
  white in light mode and pure black in dark mode.
- ``IMTheme/Surface/page`` is the page behind those surfaces: `secondarySystemBackground` in
  light mode and RGB 20, 20, 22 in dark mode, far enough above black that black cards stand out
  against it.
- ``IMTheme/Shadow`` holds the near and far layers that ``IMElevation`` composes. Both are
  stronger in dark mode, where a black shadow has to register against a near-black page.
- ``IMTheme/hairlineWidth`` (0.5 pt) and ``IMTheme/selectionRing`` define the outline drawn by
  ``SwiftUICore/View/imHairline(_:color:width:)``.

`IMTheme` also carries static copies of the style tokens (``IMTheme/Spacing``,
``IMTheme/Radius``, ``IMTheme/Semantic``, ``IMTheme/Typography``, ``IMTheme/Motion``). They are the defaults that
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
            Text(title).font(tokens.typography.caption).foregroundStyle(IMTheme.Text.secondary)
            Text(value).font(.title2.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: tokens.blockInsets, radius: tokens.radius.md)
    }
}
```

``IMTokens`` derives the standard insets from the live spacing scale:
``IMTokens/rowInsets`` (16 at the sides from the spacing scale, and a fixed 22 top and bottom that
no spacing override moves) and ``IMTokens/blockInsets`` (16 on every edge).
``IMTokens/titleBarInsets`` is fixed at 14 sides and 10 top and bottom, so toolbars and
panel title bars keep their own tighter rhythm. The static ``SwiftUICore/EdgeInsets/imRow``,
``SwiftUICore/EdgeInsets/imBlock``, and ``SwiftUICore/EdgeInsets/imTitleBar`` shorthands are the
same insets resolved against ``IMTokens/standard``.

Every row-like component shares one row recipe, ``SwiftUICore/View/imRowPadding()``: the row
insets, with no fixed height. A row keeps ``IMTheme/rowVerticalPadding`` (22 pt) above and below
its content, the space a 64 pt row leaves around one line of `rowTitle` text, so a one-line text
row is 64 pt and anything taller (a `caption` subtitle, a switch, a segmented control) adds its
own height. List rows, labeled content, the `.imBar` progress row, ``IMListCard``, text inputs,
pickers, toggles, sliders, steppers, and filled buttons all apply it, and so does any custom row
you pad with it. The sides read `spacing.lg`, so a spacing override moves every row's inset
together, and ``IMFieldLabel`` and ``IMTextEditor`` follow the same side inset.

### Semantic tints

``IMSemantic`` is the shared info, success, warning, and destructive axis that ``IMTag`` and
``IMBanner`` take. It resolves against ``IMTokens/semantic``, which also colors
`role: .destructive` button labels and destructive alert actions. Overriding
`semantic.destructive` re-tints every destructive label, banner, and tag in the subtree at once.

### Type roles

``IMTokens/Typography`` names the six type roles the components share. Each default is a system
text style, so every role scales with Dynamic Type.

| Role | Default | Read by |
| --- | --- | --- |
| `pageTitle` | `.title`, bold | ``IMPageHeader`` |
| `sectionHeader` | `.callout`, semibold (16 pt at the default size) | ``IMSectionHeader``, and through it ``IMFieldLabel`` |
| `rowTitle` | `.headline` | ``IMListRow`` titles, `.imRow` labeled content, picker and toggle row labels, ``IMSlider`` labels, the `.imBar` progress label, the `.imCard` disclosure header, ``IMTimelineLabel`` titles, ``IMBanner`` titles |
| `body` | `.body` | `.imRow` labeled-content values, `.imPrimary`, `.imSecondary`, and `.imGhost` button labels (each at its own weight) |
| `caption` | `.caption` | List-row and timeline subtitles, banner messages, ``IMCardButton``, ``IMActionGridButton``, ``IMTag`` and ``IMChipGroup`` labels (semibold), the `.imSpinner` label, ``IMSlider`` text decorations |
| `code` | `.footnote`, monospaced | Code and identifiers in your own views |

A section header is sentence case, drawn in ``IMTheme/Text/secondary``. Text colors are signature
tokens, so an override changes the font and leaves the color alone. Where a component adds
emphasis (a semibold tag, a medium ghost label), it applies the weight on top of the role, so an
override keeps that emphasis.

```swift
// A tighter section header for one dense settings screen.
SettingsScreen()
    .imTokens { $0.typography.sectionHeader = .subheadline.weight(.semibold) }
```

Text inputs keep the system body style. The UIKit-backed fields take a `UIFont`, so they can't
read a SwiftUI `Font`, and ``IMTextEditor`` matches them. Bar and dialog titles (``IMToolbar``,
the panel title bar, ``IMAlert``) are not rows, so they keep `.headline`.

### Surfaces

``IMTokens/surfaceFill`` is the app's surface setting. The default, ``IMSurfaceFill/solid``,
draws cards and buttons on the opaque white or black surface, and chips and tags in quiet
washes.
``IMSurfaceFill/frosted`` frosts them, so the page or the artwork behind shows through. Set it
once at the root, or on any subtree; the innermost setting wins.

```swift
RootView()
    .imTokens { $0.surfaceFill = .frosted }
```

The setting never changes the backdrop, the page or art a screen stands on; it decides how the
surfaces above it fill. In a frosted app a surface standing on the backdrop is frosted: it blurs
what lies behind it under ``IMTheme/Frosted/fill``. A piece sitting on frost, such as a field in
a frosted card or a row on a sheet, takes the tint, ``IMTheme/Frosted/embeddedFill``:
the solid surface color made translucent and drawn with no blur of its own, so it stands out
from the frost around it. ``IMTheme/Frosted/secondaryText`` and ``IMTheme/Frosted/tint`` hold
4.5:1 on both, over art. A sheet is frosted in either setting, so what it holds sits on frost:
solid in a solid app and tinted in a frosted one. The actions overlay's content is solid in
either setting: the remote's tiles, and any card or button it holds, are never transparent. The spotlight's tiles under a held item are solid in either setting too.
The floating action button that opens it is solid in either setting too, so the way into the
app's main navigation is always easy to see.

Under Reduce Transparency every surface is solid whatever the setting, sheets included: cards,
buttons, tabs and rows draw the opaque surface, and a sheet's card and the backing behind its
title are the opaque ``IMTheme/Surface/primary``. The quiet washes of a chip, a tag and the
segmented control's track stay light washes with no blur.

### Motion tokens

``IMTokens/Motion`` holds every spring, fade, and drag-dismiss threshold the components use.
Re-tuning one, for example `$0.motion.overlayFade = .easeInOut(duration: 0.3)`, retimes every
overlay that fades. Reduce Motion handling stays with the package. See <doc:Motion>.
