---
scope: Design tokens (IMTheme statics + overridable IMTokens, including the typography roles), the inverted-layering signature aesthetic, and the IMPageHeader/IMSectionHeader typographic headers
globs:
  - Sources/Foundations/**
keywords: [IMSurfaceFill, solid, frosted, IMTheme.Frosted, frosted edge, frosted highlight, frosted secondaryText, blurRadius, FrostedShadow, IMTheme.ActionGrid, tileHeight, severityLabel, imStatusBarEdge, ScrollEdge.swift, status bar, scroll edge effect, soft edge, safeAreaBar, scrollEdgeEffectStyle, bar-less screen, row recipe, rowVerticalPadding, rowInsets, titleBarInsets, IMSectionHeader, IMPageHeader, imHeaderTreatment, IMHeaderTreatment, Typography, IMTokens.Typography, IMTheme.Typography, typography roles, pageTitle, sectionHeader, rowTitle, body, caption, code, sentence case, isHeader, headings rotor, IMTheme, IMTokens, imTokens, Surface.primary, Surface.page, inverted layering, IMElevation, imElevation, Shadow.near, Shadow.far, adaptiveBlack, selectionRing, selectionRingWidth, hairlineWidth, imHairline, imElevatedSurface, shadow from shape, IMSurfaceStyle, imSurfaceStyle, CardModifier, separator, Spacing, Radius, Motion, resolved, resolvedOrNil, IMSemantic, controlForeground, "@Entry", signature tokens, two-tier tokens]
updated: 2026-11-02
---

# Foundations

Design tokens and the signature inverted-layering aesthetic for iOSMtrls. Eleven files, all under `Sources/Foundations/`: `Theme.swift`, `Tokens.swift`, `Elevation.swift`, `Hairline.swift`, `SurfaceStyle.swift`, `SurfaceFill.swift`, `Semantic.swift`, `Motion.swift`, `ScrollEdge.swift` (the status-bar scroll edge), and the two typographic headers `PageHeader.swift` and `SectionHeader.swift`.

## Two-tier token system (the central architecture)

Tokens split into two tiers with different override rules:

1. **Signature tokens — locked `IMTheme` statics** (`Theme.swift`). The aesthetic point of the library; NOT themable. Includes: `Surface` (inverted white/black), `Frosted` (the frosted-surface recipe), `Shadow` (two-layer recipe), `selectionRing`, `separator`, `hairlineWidth`, `Text`/`Icon` colors, the press recipe (`press`, `Press`, `neutralFill`), the modal-`Overlay` treatment, and `ActionGrid.tileHeight`. `IMTheme` is a plain `enum` namespace (Apple's `UIFont.TextStyle` / `UIColor.systemBackground` pattern) — every member is a `static let`/`static var`.

2. **Style tokens — overridable `IMTokens` struct** (`Tokens.swift`), flowing through the SwiftUI environment. `IMTokens` and every nested group are `Sendable, Equatable` (`Semantic`, `Spacing`, `Radius`, `Typography` are also `Hashable`; `Motion` and `IMTokens` itself stop at `Equatable` because SwiftUI's `Animation` is only `Equatable`), so SwiftUI can tell an unchanged token set from a changed one when an `.imTokens { }` transform re-runs and skip invalidating every token reader below it. Includes: `semantic` tints, `spacing` scale, `radius`, `input` metrics, `typography` roles, `motion`. A consumer re-tunes them per app or per subtree; every primitive keeps the signature look because the signature tokens stay locked.

`IMTokens.standard` (the environment default) has every member equal to its matching `IMTheme` static — apps that never touch `IMTokens` render the exact stock appearance, and the `IMTheme` statics are valid constants for direct use. Each `IMTokens` sub-struct's `init` defaults each field to the corresponding `IMTheme.*` static (e.g. `info: Color = IMTheme.Semantic.info`), which is what keeps `.standard` in lockstep with the statics.

### How components read tokens (the rule)

- **Overridable values** → `@Environment(\.imTokens) private var tokens`, then read `tokens.spacing.lg`, `tokens.radius.md`, `tokens.semantic.info`, `tokens.motion.snapSpring`, etc. This is what makes `.imTokens(_:)` re-tuning take effect.
- **Signature values** → read the `IMTheme` static directly: `IMTheme.Surface.primary`, `IMTheme.Surface.page`, `.imElevation(...)`, `IMTheme.selectionRing`, `IMTheme.hairlineWidth`. These do NOT route through the environment, so they can't be overridden — by design.

A single component mixes both: e.g. `Buttons.swift` reads `@Environment(\.imTokens)` for spacing/radius but fills with the static `IMTheme.Surface.primary`.

### Environment plumbing (`Tokens.swift`)

- `EnvironmentValues.imTokens` (declared with the `@Entry` macro, default `.standard` — no hand-rolled `EnvironmentKey` struct; the macro synthesizes the key and default in one line).
- `.imTokens(_ tokens: IMTokens)` — install a whole set.
- `.imTokens(_ transform: (inout IMTokens) -> Void)` — tweak individual fields starting from the inherited set (via `IMTokensTransformModifier`, which reads the inherited value, mutates a copy, re-installs). Example: `FeedView().imTokens { $0.spacing.lg = 20 }`.

`IMTokens.rowInsets`/`blockInsets`/`titleBarInsets` are `EdgeInsets` on the token set — the counterparts of the static `EdgeInsets.imRow`/`.imBlock`/`.imTitleBar` in `SurfaceStyle.swift`. `rowInsets` and `blockInsets` derive from the live spacing scale; `titleBarInsets` is fixed (10 × 14) so no token override moves the bars.

## Inverted layering (the signature look) — exact values

The POV: floating surfaces (cards, pills, circles) are *lighter* than the page in light mode and *darker* than Apple's stock dark surfaces in dark mode. Shadows cast onto the substrate — which is why **the page substrate is tuned, not the cards**.

- `IMTheme.Surface.primary` = `Color(uiColor: .systemBackground)` — pure white (light) / pure black (dark). The floating surface itself. NOT a lifted variant of the page; it's inverted from typical Apple layering and sits on top of brighter content.
- `IMTheme.Surface.page` = adaptive: **light** = Apple `secondarySystemBackground` (RGB 242,242,247); **dark** = a custom off-black `UIColor(red: 12/255, green: 12/255, blue: 13/255)`. The dark page is deliberately darker than Apple's lifted-gray dark tone (≈28,28,30) and kept just barely above pure black, so the pure-black `Surface.primary` cards still register as floating layers via their drop shadow.

## Two-layer shadow recipe & `.imElevation(_:)` (`Elevation.swift`)

Every elevation is TWO stacked `.shadow()` calls (near + far) so the cast feels physical, not "Photoshoppy": a tight near shadow close to the surface plus a softer, wider far shadow. Colors live in `IMTheme.Shadow`:

- `Shadow.near` and `Shadow.far` are **trait-adaptive dynamic colors** built by a single private `adaptiveBlack(dark:light:)` helper (a black `UIColor` whose alpha switches on `userInterfaceStyle`): light mode `0.10`/`0.08`; dark mode **`0.55`/`0.45`** — black shadows must register on the RGB(12,12,13) dark page where a 0.10 shadow is invisible.
- `Shadow.textNear` = `0.12`; `Shadow.textFar` = `0.10` (tighter/darker, for glyph legibility; these are NOT adaptive — text shadows are always light-weight).

`IMElevation` (a `Sendable, Hashable` enum) cases and their (radius, y) per layer:

| Level | near (r, y, color) | far (r, y, color) | Use |
|---|---|---|---|
| `.none` | (0, 0, `.clear`) | (0, 0, `.clear`) | Shadowless: surfaces that keep card fill/shape but must not cast (dense tile grids, horizontal card bands). Renders clear/zero rather than branching so view identity stays stable across elevation transitions |
| `.low` | (4, 2, `.near`) | (16, 10, `.far`) | Default: row cards, action grid buttons |
| `.medium` | (6, 4, `.near`) | (28, 18, `.far`) | `IMSheet`'s deeper lift — a bottom sheet sits higher off the page than a row card |
| `.text` | (3, 1, `.textNear`) | (10, 4, `.textFar`) | Floating labels (`IMSectionHeader`) over busy substrates / `IMBackdropBlur` |

Apply with `.imElevation(.low)` (via `ElevationModifier`). Most callers use this rather than hand-rolling `.shadow().shadow()`. `IMTheme.Shadow.near/.far` are read directly only by the elevation modifier.

**Elevated treatment (full recipe):** fill + two-layer shadow + hairline, fused into one internal helper `.imElevatedSurface<S: InsettableShape>(_ shape:, elevation: = .low, fill: IMSurfaceFill = .solid)` (`Hairline.swift`, via `ElevatedSurfaceModifier`, which switches on `fill`). **Solid:** it draws `shape` filled with `IMTheme.Surface.primary` and carrying `.imElevation(elevation)` as the receiver's **background**, then overlays a `IMTheme.selectionRing` `strokeBorder` at `hairlineWidth` on top **only when `colorScheme == .dark`**. **Frosted:** the background is a `ZStack` of the private `FrostedShadow` (the elevation shadow outside the shape only, below), `IMBackdropBlur(radius: Frosted.blurRadius)` clipped to `shape` (not hit-testable), and `shape.fill(Frosted.fill)`; the overlay is a `Frosted.edge` `strokeBorder` at `hairlineWidth` in **both** modes, in place of the dark-mode `selectionRing`. `CardModifier` (Card.swift), `IMFilledButtonBody` (Buttons.swift), and `IMToolbarButton` (Toolbar.swift) all call `.imElevatedSurface(...)` and supply no surface fill of their own, so none of them re-derive the order or carry a `colorScheme` read; the card and filled buttons pass their `fill` through, the toolbar button stays solid. Whatever a caller puts in its own `.background` before the helper (the filled buttons' press wash) sits above either fill. The solid hairline is CONDITIONAL on dark mode — it is NOT drawn in light mode, where the shadow alone separates the surface. (Sheet, Banner, FAB, Alert, Toast, ActionGridButton, Avatar, ChipGroup draw UNCONDITIONAL hairlines via `.imHairline`.)

**`FrostedShadow` — the shadow outside the shape only.** A translucent fill can't cast the shadow itself (a shadow follows its caster's alpha), and a shadow under the glass would be sampled by the backdrop blur and darken it. So an opaque black copy of `shape`, inset 0.5 pt, casts `.imElevation(elevation)`, and a `.mask` of the private `OutsideOf` shape — a rect 100 pt past the frame with `shape` cut out, filled even-odd — keeps only the part outside `shape`. The inset keeps the caster's anti-aliased edge wholly inside the cut-out, so no dark fringe rings the surface. The mask draws past its frame (the shadow below a card renders, verified in `testFrostedCard`).

**Rule: a shadow is cast by a shape, never by content.** SwiftUI's `.shadow` on an uncomposited view shadows every element inside it individually — glyphs and nested buttons would cast smudges onto their own card, nested filled buttons would get their shadow doubled, and the blur passes would re-render whenever the content changes (a press fade, a slider drag, a disclosure toggle). So every package surface puts its shadow on an opaque background shape — `.background { shape.fill(IMTheme.Surface.primary).imElevation(...) }` — never on the content: `imElevatedSurface`, the Sheet card, the Toast pill, and the FAB's animated lift shadow all follow it. The public `.imElevation(_:)` modifier still shadows whatever it is applied to; that is correct for `.text` on glyphs and for a bare shape, and wrong on a surface with content.

## Selection ring (asymmetric adaptive) — `IMTheme.selectionRing`

`Color(uiColor:)` that is **asymmetrically** adaptive: **dark** = `systemGray5` (≈44,44,46, a near-surface dark gray that defines against pure-black `Surface.primary` without glowing); **light** = `systemGray3` (≈199,199,204, soft on white). Symmetric opacity would look harsh in one direction. Selection should read as a quiet hint of state, not a border that fights the card. This is also the DEFAULT color of `.imHairline`.

`IMTheme.selectionRingWidth` = `hairlineWidth * 3` (1.5pt) — the stroke width for a *selected* row/tile's ring (`IMListRow`, `IMActionGridButton`), 3× the plain hairline so "chosen" reads clearly without becoming a heavy border. Distinct from `hairlineWidth` (0.5), which is the resting outline width.

## Hairlines — `IMTheme.hairlineWidth` + `.imHairline(_:)` (`Hairline.swift`)

- `IMTheme.hairlineWidth` = `0.5` (the shared "0.5pt outline" width).
- `IMTheme.separator` = `Color(uiColor: .separator)` (iOS system separator color).
- `.imHairline<S: InsettableShape>(_ shape:, color: = IMTheme.selectionRing, width: = IMTheme.hairlineWidth)` (public) overlays `shape.strokeBorder(color, lineWidth: width)` — `strokeBorder` is inside the bounds so it doesn't grow the surface. Default color is `selectionRing`; pass `color: IMTheme.separator` for divider-toned outlines. Standardizes the *unconditional* outline idiom across Sheet, IMBanner, FAB, IMAvatar, IMChipGroup so every hairline stays in lockstep.
- `.imElevatedSurface<S: InsettableShape>(_ shape:, elevation: = .low, fill: = .solid)` (**internal**, same file) is the conditional-dark counterpart: the surface fill + shadow as background and the dark-mode-only hairline overlay (or, frosted, the blur + translucent fill + outside-only shadow and the always-on frosted edge), the shared elevated-surface chrome for Card / filled buttons / toolbar buttons (see the elevated-treatment recipe above).

## Surface fill — `IMSurfaceFill` (`SurfaceFill.swift`) and `IMTheme.Frosted`

`IMSurfaceFill` (`.solid` / `.frosted`; `Sendable, Hashable`) is how an elevated surface paints its shape. It is a parameter, not an environment value: `.imCard(fill:)` and the filled button styles (`IMPrimaryButtonStyle(elevation:fill:)`, `.imPrimary(elevation:fill:)`, and the secondary forms) take it, default `.solid`, and pass it to `imElevatedSurface`, so cards and filled buttons draw frosted identically. `SurfaceFill.swift` holds only the enum (no preview).

- `.solid` — the standard opaque `Surface.primary` surface with the dark-mode `selectionRing` hairline.
- `.frosted` — glass for surfaces over artwork or photos: pure Gaussian blur (no tint, no saturation boost) under a translucent fill, a light edge in both modes, and the shadow outside the shape only (recipe above). Size, radius, padding, and press feedback are unchanged; a `.flat` (nested) card still draws nothing whatever its fill.

`IMTheme.Frosted` (signature-locked, `Theme.swift`) holds the recipe and the colors content on the glass uses:

| Member | Value |
|---|---|
| `fill` | `Surface.primary`, translucent — white 0.6 light / black 0.5 dark (a dynamic `UIColor` over the resolved `systemBackground`). At 0.6 the light glass stays light enough over near-black art that `Text.primary`, `secondaryText`, and a dark accent on `highlight` hold 4.5:1, and a dark accent glyph on the fill 3:1. At 0.5 text can still hold 4.5:1 (with secondary text in `Text.primary`), but the Music scene's on-state accent glyph falls to 2.4:1 over the darkest cover |
| `edge` | white 0.6 light / white 0.15 dark (private `adaptiveWhite(dark:light:)`) |
| `highlight` | white 0.5 light / white 0.12 dark — a lifted row (the playing track) |
| `secondaryText` | `#2C2C2E` light / `#D1D1D6` dark — darker/lighter than `Text.secondary` so it holds contrast on the glass |
| `blurRadius` | 24 |

Primary text on frosted is the ordinary `Text.primary`. The snapshot renderer doesn't draw the blur, so `testFrostedCard` / `testFrostedButtons` show the fill and edge over the crisp gradient of `FrostedCardPreviewContent` (Card.swift) / `FrostedButtonsPreviewContent` (Buttons.swift).

## Surface style nesting — `IMSurfaceStyle` (`SurfaceStyle.swift`)

`IMSurfaceStyle` (`.elevated` / `.flat`; `Sendable, Hashable`), propagated via `EnvironmentValues.imSurfaceStyle` (declared with the `@Entry` macro, **default `.elevated`**). Both environment keys in the token layer (`imTokens`, `imSurfaceStyle`) use `@Entry` rather than hand-written `EnvironmentKey` conformances.

- `.elevated`: rounded fill + corner radius + two-layer drop shadow + dark-mode hairline — the floating-surface look on `Surface.page`.
- `.flat`: no fill, no corners, no shadow — the flush look `IMListRow` uses.

**Who reads it:** only `CardModifier` reads `\.imSurfaceStyle` within the library. Widgets (pickers, sliders, toggles, text inputs) do NOT participate — they are flat row primitives whose container supplies the surface. The nesting contract applies only to container surfaces: `.imCard()` overrides the value to `.flat` for its content slot so **nested card primitives demote themselves automatically**, preventing shadow-on-shadow and double-padding. Override per-subtree with `.imSurfaceStyle(_:)` for custom surface primitives that join the contract. Key + `.imSurfaceStyle(_:)` modifier are public.

This file also defines the static `EdgeInsets` presets. Each is defined *as* its `IMTokens.standard.*` counterpart — `.imRow = IMTokens.standard.rowInsets`, `.imBlock = .blockInsets`, `.imTitleBar = .titleBarInsets` — so the literal recipe lives in exactly one place (the `IMTokens` derived-insets extension) and the static and environment-aware forms can never drift. They are fixed public constants for call sites (e.g. `.imCard(padding: .imBlock)`); library primitives read the environment-aware forms (`.imRowPadding()`, `tokens.blockInsets`, `tokens.titleBarInsets`) so `.imTokens` spacing overrides flow through:
- `.imRow` = 22 vertical (`IMTheme.rowVerticalPadding`, fixed — the space a 64 pt row leaves around one headline line) / 16 horizontal (`spacing.lg`) — **the row recipe's insets**; no fixed or minimum row height. Every row-like primitive applies them through `.imRowPadding()` (`Layout.md`): `IMListRow`, the `.imRow` `LabeledContent` style, the `.imBar` progress row, `IMListCard`'s default padding, the text inputs, the picker-row widgets, the disclosure header, the filled buttons. There is no separate list-row inset — one recipe covers rows that are their own surface and rows inside a card.
- `.imBlock` = uniform 16 (prose/block cards).
- `.imTitleBar` = 10 vertical / 14 horizontal, **fixed** (not derived from spacing) — shared by the panel title bar `IMPanelTitleBar` + `IMToolbar`, tighter than the row recipe so a bar reads as chrome.

## Token group structure (under `IMTheme`)

Sub-enums for roles with multiple variants; flat statics for one-offs.

- `Surface` { `.primary`, `.page` }
- `Frosted` { `fill`, `edge`, `highlight`, `secondaryText`, `blurRadius` 24 } — the frosted surface (above).
- `ActionGrid` { `tileHeight` 76 } — the fixed height of every `IMActionGridButton`, public so a view placed around a grid row (a card sitting exactly where a menu's top row sits) reads the real metric (`Actions.md`).
- `Text` { `.primary` = `Color.primary`, `.secondary` = `Color.secondary` }
- `Icon` { `.muted` = `.secondary`, `.disabled` = `.secondary.opacity(0.5)` }
- `Shadow` { `.near`, `.far`, `.textNear`, `.textFar` }
- `Semantic` { `.info` = `.blue`, `.success` = `.green`, `.warning` = `.yellow`, `.destructive` = `.red` } — the static *defaults* that seed the overridable `IMTokens.Semantic` set. Status primitives (`IMTag`, `IMBanner`) don't read these statics directly; they resolve through the `IMSemantic` axis enum (below), which colors against the live `IMTokens.Semantic` so overrides flow through.
- `Spacing` (4pt grid) { xs 4, sm 8, md 12, lg 16, xl 24, xxl 32 }
- `Radius` { sm 8, md 12, lg 16 } — chips→sm, inputs→md, cards/panels→lg.
- `Press` { surfaceOpacity 0.85, ghostOpacity 0.6, glyphOpacity 0.5 } — per-affordance label dim while pressed (filled dims least, bare glyphs most).
- `Overlay` { blurRadius 20, scrimOpacity 0.4 } — shared modal backdrop recipe.
- `Typography` { `pageTitle` `.title.weight(.bold)`, `sectionHeader` `.callout.weight(.semibold)` (16 pt at the default size), `rowTitle` `.headline`, `body` `.body`, `caption` `.caption`, `code` `.system(.footnote, design: .monospaced)` } — every role a system text style, so all scale with Dynamic Type (see "Typography roles" below).
- `Motion` { `snapSpring` (resp 0.32, damp 0.86), `presentSpring` (0.35, 0.85), `modalSpring` (0.42, 0.86), `overlayFade` (easeInOut 0.18), `pressFade` (easeOut 0.12), `selectionFade` (easeInOut 0.15), `dismissThreshold` 60, `dismissThresholdCompact` 30 }.
- Flat one-offs: `selectionRing`, `separator`, `destructive`/`success`/`warning` (also exposed inside `Semantic`), `press`, `neutralFill` (= `Color.primary.opacity(0.08)`, same recipe as `press` but a resting fill, not a transient hit overlay), `hairlineWidth` (0.5), `selectionRingWidth` (= `hairlineWidth * 3` = 1.5), `rowVerticalPadding` (22 — the row recipe's top and bottom padding: the space a 64 pt row leaves around one line of `rowTitle` text, so a one-line text row is 64 pt and taller content makes a taller row). Plus the static func `controlForeground(enabled:role:semantic:)` (internal — the shared glyph-color cascade, above).

Note: `Semantic`, `Spacing`, `Radius`, `Typography`, `Motion` are mirrored as overridable structs inside `IMTokens`. The flat color one-offs (`Surface`, `Frosted`, `Shadow`, `selectionRing`, `separator`, `Text`, `Icon`, press recipe, `Overlay`, `hairlineWidth`, `rowVerticalPadding`, `ActionGrid.tileHeight`) are NOT in `IMTokens` — they're signature-locked.

## `IMSemantic` — the canonical status axis (`Semantic.swift`)

A public `enum IMSemantic: Sendable, Hashable` with exactly the four *charged* status roles — `.info`, `.success`, `.warning`, `.destructive` — that carries the one-and-only mapping from role to color and to SF Symbol:

- `func color(_ semantic: IMTokens.Semantic) -> Color` resolves each case against a *live* `IMTokens.Semantic` set (passed in, not read statically) so per-subtree `.imTokens` re-tints flow through.
- `var systemImage: String` maps each role to its filled glyph (`info.circle.fill`, `checkmark.circle.fill`, `exclamationmark.triangle.fill`, `xmark.octagon.fill`) — the leading glyph on an `IMBanner`.
- `var severityLabel: String?` (internal) is the severity VoiceOver speaks for that glyph: `nil` for `.info`, "Success", "Warning", "Error" — the banner glyph's accessibility label (`Feedback.md`).

`IMSemantic` is shared by the two status-bearing primitives so they can't drift: **`IMBanner.Style` is a `public typealias` of `IMSemantic`** (call sites keep spelling the bare `.info`/`.success`/… cases), and `IMTagTint` keeps its own case shape (it adds an uncharged `.neutral`) but delegates its four charged cases to `IMSemantic.color(_:)`. A primitive with an extra uncharged case keeps that case on its own type; only the charged cases route here.

## Control-foreground cascade — `IMTheme.controlForeground(...)`

Internal static helper `IMTheme.controlForeground(enabled: Bool, role: ButtonRole?, semantic: IMTokens.Semantic) -> Color` centralizes the label/glyph color precedence shared by the filled/ghost button styles, `IMToolbarButton`, and `IMActionGridButton`: **disabled → `Icon.disabled`; `.destructive` role → the overridable `semantic.destructive` token; otherwise `Text.primary`**. Written once so those sites can't diverge (`IMActionGridButton` resolves its extra `active` branch first, then delegates here). `IMIconButton` stays on its own bespoke cascade — disabled → `Icon.disabled`, inactive → `Icon.muted`, else `Text.primary` — because it needs the muted-when-inactive state `controlForeground` doesn't model.

## App-facing motion primitives (`Motion.swift`)

The `Motion` *token* group above (springs, `dismissThreshold`) is what package components animate *with*. `Sources/Foundations/Motion.swift` is separate: it holds the **only two motion calls an app is meant to write**, because apps never hand-roll `withAnimation`/`.transition` (the motion policy — see `Conventions.md`). Both are Reduce-Motion–aware, so the whole system slows and stills together.

- **`imInstantSwitch(_ changes: () -> Void)`** (`@MainActor` free function) — swap a scene's root content **instantly, tab-bar style**, with no slide or fade. Wraps `withTransaction(\.disablesAnimations, true, changes)`, so it suppresses the `.animation(_:value:)` slide baked into any scene-level value animation. Wrap the view flip plus any panel/selection resets that should land already-settled inside the closure; keep overlay *dismissals* (the menu that triggered the swap) outside so they still fade over the swapped view.
- **`.imCrossfade(value: some Hashable)`** (View modifier) — crossfade the receiver whenever `value` changes, for a root/phase swap that legitimately *wants* motion (a sign-in wizard step, a mode change). Re-identifies the content on each change (`.id(value)` + `.opacity`) and animates through the Reduce-Motion resolver below (instant, `nil`, under `\.accessibilityReduceMotion`). Prefer this to a hand-rolled `.transition`.

### Reduce-Motion resolvers — the single collapse point (`Motion.swift`)

`Motion.swift` also defines the **one place the Reduce-Motion collapse lives**, as two public methods on `IMTokens.Motion` that every animating primitive routes its spring through instead of each site re-deciding the fallback:

- **`resolved(_ full: Animation, reduceMotion: Bool) -> Animation`** — returns `full` when RM is off, and softens to the gentle `overlayFade` when RM is on. For sites that should still animate under RM, just gentler (Sheet/Alert/Banner/Toast present-settle springs, the drag-reject snap-back, Disclosure toggle, Carousel/CardStack/PageIndicator settle, the Tabs content crossfade, the `IMSearchField` Cancel spring, the `IMChipGroup` `selectionFade`).
- **`resolvedOrNil(_ full: Animation, reduceMotion: Bool) -> Animation?`** — returns `full` when RM is off, `nil` when RM is on, for sites that should animate to *nothing* under RM (the Tabs underline slide, the FAB layer fade, `imCrossfade`, the paused-backdrop substrate crossfade).

So a component passes its own full-motion spring and the resolver applies the system policy; the RM decision is not re-written per site. (`imInstantSwitch` and overlays that are already `overlayFade` + `.opacity` — actions/loading — read correctly under RM without a resolver.)

## Status-bar scroll edge — `.imStatusBarEdge()` (`ScrollEdge.swift`)

iOS 26 draws its soft scroll-edge effect (a blur and fade of scrolled content) only under a bar. A screen with no top bar — the usual iOSMtrls screen, whose `IMPageHeader` scrolls away with its content, in a hidden-bar `NavigationStack` or none — gets none, so content scrolled to the top runs under the clock. **`.imStatusBarEdge()`** (public, on the screen's scrolling root) gives it the system's own effect under the status bar: `scrollEdgeEffectStyle(.soft, for: .top)` plus a `safeAreaBar(edge: .top, spacing: 0)` holding the private `IMStatusBarEdgeModifier`'s one element, `Text(verbatim: " ")` in a zero-height `.frame(height: 0, alignment: .bottom)`, `.clipped()`, not hit-testable, and replaced for accessibility by a hidden `Color.clear` (`.accessibilityRepresentation { Color.clear.accessibilityHidden(true) }`).
- **VoiceOver and `axe`:** `.accessibilityHidden(true)` on the text alone leaves a StaticText labeled `" "` (x 198.7, y 41.7, 4.7 × 20.3 pt, no traits) that `axe describe-ui` lists at the top of every screen with the edge, though the in-process test finds nothing (`AccessibilityTests.testStatusBarEdgeAddsNoElement`). Variants tried on the Calendar scene: `.accessibilityElement(children: .ignore)` plus hidden, and hiding a wrapping `VStack` — the `" "` element stays; an `Image` in place of the text — `axe` lists an `Image` labeled `circle`; `.accessibilityRepresentation { Color.clear.accessibilityHidden(true) }` — `axe` lists no labeled element (only an unlabeled zero-height Group), and the scrolled edge is unchanged on the Calendar month view and Account Settings, light and dark. The representation ships. `axe` is not VoiceOver: the on-device VoiceOver check (the owner's device list) is the deciding test that nothing at the top of the screen is reachable.
- **The trigger is empirical iOS 26 behavior, not documented API — re-check it on each iOS release** (scroll Account's Settings under the clock on the simulator). If the system stops drawing it, the edge disappears and layout stays unchanged (`ScrollEdgeTests` guards the zero inset).
- **Why that element:** the system softens content only beneath a bar's elements. It skips a bar that draws nothing (`Color.clear`, `EmptyView`, verified on the iOS 26.5 simulator) and a zero-height shape; a bar with height pushes content down. The clipped blank text is an element that draws nothing and adds no inset (`ScrollEdgeTests` pins content at the 62 pt safe-area top with and without it).
- **Why `.bottom` alignment:** the text hangs above the bar's bottom edge, inside the status bar, so the effect ends at the safe-area line. Centered, the text reaches below it and the edge reaches the top of a page header resting there (`IMPageHeader` at 16 pt below the safe area dims slightly at rest).
- At rest nothing shows (Settings at rest is pixel-identical with and without it); the effect appears as content scrolls under the status bar and follows light and dark mode as the system does. The snapshot renderer doesn't draw it, so it is checked on the simulator.
- **A panel's title bar is such a bar:** `.imPanelChrome` hosts `IMPanelTitleBar` in `safeAreaBar(edge: .top, spacing: 0)` with a soft top scroll edge, so a panel's content softens under the bar and the status bar and the destination never adds `.imStatusBarEdge()`.
- **A screen with its own top bar doesn't use it:** host the bar in `safeAreaBar(edge: .top, spacing: 0)` over the scroll view (an `IMToolbar` there is an element), and the system softens content under the bar and the status bar together.
- `.imSheet(…, title:)` hosts its title in a top `safeAreaBar` the same way; under a bar the system's soft edge is only a light blur that a title in the middle of the bar doesn't escape, so the sheet backs its title with the card surface, fading over the bar's bottom padding (`Overlays.md`).
- Catalog: the Page Header page's Composition group, "On a bar-less screen" (an `OverlayDemoLauncher` screen).

## Typography roles — `IMTokens.Typography`

Six `Font` roles (`Sendable, Hashable`), each defaulting to its `IMTheme.Typography` static. Fonts are style tokens; **text colors are not** — they stay the locked `IMTheme.Text` colors, so an override re-fonts a site and leaves its color alone. Every library text site that renders one of these roles reads it from `@Environment(\.imTokens)` (string-label views like `IMListRowStringLabel`, `IMTimelineLabel`, `IMSliderDecorationView`, `IMActionGridButtonStringLabel` carry their own `tokens` read), so `.imTokens { $0.typography.<role> = … }` reaches each one:

| Role | Read by |
|---|---|
| `pageTitle` | `IMPageHeader` (via `imHeaderTreatment`) |
| `sectionHeader` | `IMSectionHeader` (via `imHeaderTreatment`), so also `IMFieldLabel`, `IMSection`'s header, and the catalog's page/group/sidebar headers |
| `rowTitle` | `IMListRowStringLabel` title + `IMListRow`'s hidden two-line height placeholder (so the row height tracks the role), `IMRowLabeledContentStyle` label, `imPickerRowLabel()` (stepper, toggle, color/menu/date pickers), `IMSlider` label, `IMCardDisclosureGroupStyle` header, `IMTimelineLabel` title, banner title, `IMBarProgressViewStyle` label |
| `body` | `IMRowLabeledContentStyle` value; filled (`.imPrimary` semibold / `.imSecondary` regular) and `.imGhost` (medium) labels as `body.weight(…)` |
| `caption` | list-row + timeline subtitles (and the row placeholder's second line), banner message, `IMCardButton` label, `IMActionGridButtonStringLabel` title, `IMTagStringLabel` glyph + text and `IMChipGroup` chip label (`caption.weight(.semibold)`), `IMSpinnerProgressViewStyle` label, `IMSliderDecorationView` text (`caption.monospacedDigit()`) |
| `code` | no library site; the catalog's `CodeBlock` reads it |

Sites that add emphasis apply it on top of the role (`caption.weight(.semibold)`), so an override keeps the emphasis. Deliberately **not** routed: text inputs (the UIKit-bridged fields take `UIFont.preferredFont(forTextStyle: .body)`, and `IMTextEditor`'s SwiftUI `.body` matches them); bar and dialog titles (`IMToolbar` title, the panel title bar, `IMAlert` title — not rows, stay `.headline`); `.subheadline`/`.footnote`/`.caption2`/`.title3` sites (no role); standalone glyph sizing (chevrons, swipe-action and selection-mark symbols, `.system(size:)` icons).

## Rule: bespoke per-component constants are deliberately NOT tokens

Tuned per-interaction values — `IMCardStack` fling geometry, `IMSkeleton`'s shimmer, FAB lift choreography — live as named `private` constants in their component files, never as tokens. The reason: a theme override (via `.imTokens`) must not be able to distort a carefully tuned interaction. When adding a value, ask whether a consumer should ever re-theme it; if not, keep it a private component constant, not a token.

## Page and section headers

### IMSectionHeader — `SectionHeader.swift`
The "labels vanish over `IMBackdropBlur`" fix. Generic over `Content`; string init renders `IMSectionHeaderStringLabel`.
- Legibility + layout come from the shared internal `imHeaderTreatment(_ role: KeyPath<IMTokens.Typography, Font>, foreground:)` (in `Sources/Internal/ContentHelpers.swift`, a private `IMHeaderTreatment` modifier that reads `@Environment(\.imTokens)`), the one recipe `IMPageHeader` and `IMSectionHeader` both apply to their slot: `.font(tokens.typography[keyPath: role])` + the header's `foreground` + `.imElevation(.text)` + leading `frame(maxWidth: .infinity)` + `.accessibilityAddTraits(.isHeader)` (both headers join VoiceOver's headings rotor; `IMFieldLabel` removes the trait from its section header — see `Inputs.md`). The `.imElevation(.text)` is a **two-layer (near+far) drop shadow** tuned tight/dark for glyph edges (see `Foundations/Elevation.swift`, the `.text` case). `IMSectionHeader` passes `\.sectionHeader` with `IMTheme.Text.secondary`.
- The look: **sentence case, semibold `.callout` (16 pt at the default text size, scales with Dynamic Type), muted `IMTheme.Text.secondary`** — applied by the generic body, so custom content gets it too. The string label renders the title as written (no uppercasing, no tracking) and keeps `.textCase(nil)` so a `Form`/`List` section header doesn't re-case it.

### IMPageHeader — `PageHeader.swift`
Large screen-title header, the page-title counterpart to `IMSectionHeader`. Generic over `Content`; the `where Content == Text` string init (`IMPageHeader("Library")`) renders the title **as-is — no uppercasing** (page titles are headings, not labels). Body applies the same shared `imHeaderTreatment` recipe as `IMSectionHeader` — here with `\.pageTitle` (`.title.weight(.bold)`) and `IMTheme.Text.primary` — so it gets leading alignment, the `.isHeader` trait, and the same `.imElevation(.text)` two-layer legibility shadow, surviving over a `IMBackdropBlur`. The demo's page title helper (`catalogCategoryHeader`) dogfoods it (catalog placement in `Demo.md`).

## See also
- `Conventions.md` — `IM`/`im` prefixing, visual-only primitives, style-protocol idioms, the enforcement doctrine and the motion policy that governs `Motion.swift`.
