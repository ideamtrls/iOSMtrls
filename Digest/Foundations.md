---
scope: Design tokens (IMTheme statics + overridable IMTokens, including the typography roles), the inverted-layering look (surfaces, two-layer elevation, hairlines, frosted fill, IMSurfaceStyle nesting), IMSemantic, the app-facing motion primitives and Reduce Motion resolvers, the status-bar scroll edge, and the IMPageHeader/IMSectionHeader headers
globs: [Sources/Foundations/ContentBackground.swift, Sources/Foundations/StatusBar.swift, Sources/Foundations/Elevation.swift, Sources/Foundations/Hairline.swift, Sources/Foundations/Motion.swift, Sources/Foundations/PageHeader.swift, Sources/Foundations/ScrollEdge.swift, Sources/Foundations/SectionHeader.swift, Sources/Foundations/Semantic.swift, Sources/Foundations/SurfaceFill.swift, Sources/Foundations/SurfaceStyle.swift, Sources/Foundations/Theme.swift, Sources/Foundations/Tokens.swift]
keywords: [TagInk, tag label ink, text-grade ink, imStatusBar, IMStatusBarStyle, imStatusBarTone, status bar style, lightContent, darkContent, IMStatusBarWindow, overlay window, IMContentBackground, imContentBackground, IMArtTone, IMTextStyle, IMArtInk, imArtSecondaryHolds, adaptive text color, surface, frost, art tone, imSectionTextForeground, IMSurfaceFill, surfaceFill, IMSurfaceLook, imSurfaceLook, look(on:reduceTransparency:), Reduce Transparency, accessibilityReduceTransparency, _accessibilityReduceTransparency, solid, frosted, tinted, the tint, embeddedFill, quietChipFill, quiet chip, segmentThumbFill, backdrop layer, surface layer, IMTheme.Frosted, frosted edge, frosted highlight, frosted secondaryText, frosted tint, Frosted.tint, blurRadius, FrostedShadow, OutsideOf, ElevatedSurfaceModifier, controlOutline, imControlSurface, imOnPrimarySurface, imSolidOutline, SolidOutlineModifier, solid outline, IMTheme.ActionGrid, tileHeight, severityLabel, imStatusBarEdge, ScrollEdge.swift, status bar, scroll edge effect, soft edge, safeAreaBar, scrollEdgeEffectStyle, bar-less screen, row recipe, rowVerticalPadding, rowInsets, blockInsets, titleBarInsets, imRow, imBlock, imTitleBar, IMSectionHeader, IMPageHeader, imHeaderTreatment, IMHeaderTreatment, Typography, IMTokens.Typography, IMTheme.Typography, typography roles, pageTitle, sectionHeader, rowTitle, body, caption, code, sentence case, isHeader, headings rotor, IMTheme, IMTokens, imTokens, Surface.primary, Surface.page, inverted layering, IMElevation, imElevation, Shadow.near, Shadow.far, adaptiveBlack, selectionRing, selectionRingWidth, hairlineWidth, imHairline, imElevatedSurface, shadow from shape, IMSurfaceStyle, imSurfaceStyle, imFlatRowSurface, CardModifier, separator, Spacing, Radius, Motion, imInstantSwitch, imCrossfade, Reduce Motion, resolved, resolvedOrNil, IMSemantic, controlForeground, "@Entry", signature tokens, two-tier tokens]
updated: 2026-11-14
---

# Foundations

Design tokens, the signature inverted-layering look, and the typographic headers for iOSMtrls.

## Where things live

Under `Sources/Foundations/` unless a path says otherwise.

- `IMTheme`, the signature tokens and the static defaults for every style token, plus `controlForeground`: `Theme.swift`
- `IMTokens` and its nested groups, `rowInsets`/`blockInsets`/`titleBarInsets`, `EnvironmentValues.imTokens`, `.imTokens(_:)`: `Tokens.swift`
- `IMElevation`, `.imElevation(_:)`: `Elevation.swift`
- `.imHairline`, internal `.imElevatedSurface` (the look resolved where it sits, or a fixed `look:`), internal `.imSolidOutline` (the `.imHairline` ring only while solid), private `ElevatedSurfaceModifier`, `SolidOutlineModifier` and `FrostedShadow`, internal `ElevatedSurfaceBackground`, `ElevatedSurfaceEdge` and `OutsideOf`: `Hairline.swift`
- `IMSurfaceFill`, internal `IMSurfaceLook`, `IMSurfaceFill.look(on:reduceTransparency:)`, `EnvironmentValues.imSurfaceLook`: `SurfaceFill.swift` (no preview)
- `IMSurfaceStyle`, `EnvironmentValues.imSurfaceStyle`, `.imSurfaceStyle(_:)`, internal `.imFlatRowSurface()` and `EnvironmentValues.imContainerFillsRows`, `EdgeInsets.imRow`/`.imBlock`/`.imTitleBar`: `SurfaceStyle.swift`
- What text sits on and the text styles that resolve from it — `IMContentBackground`, `IMArtTone`, `EnvironmentValues.imContentBackground`, `.imContentBackground(_:)`, `IMTextStyle`, internal `IMArtInk`: `ContentBackground.swift`
- `IMSemantic`: `Semantic.swift`
- `imInstantSwitch`, `.imCrossfade(value:)`, `IMTokens.Motion.resolved`/`resolvedOrNil`: `Motion.swift`
- `.imStatusBarEdge()`: `ScrollEdge.swift`
- `.imStatusBar(_:)`, `IMStatusBarStyle`, `.imStatusBarTone(_:)`, private `IMStatusBarModifier`, `IMStatusBarWindow`: `StatusBar.swift`
- `IMPageHeader`: `PageHeader.swift`. `IMSectionHeader`, `IMSectionHeaderStringLabel`: `SectionHeader.swift`. Their shared `imHeaderTreatment`: `Sources/Internal/ContentHelpers.swift`
- `.imRowPadding()`, which applies `rowInsets`: `Sources/Layout/Card.swift` (`Layout.md`)
- Tests: `Tests/iOSMtrlsTests/Unit/TokensTests.swift`, `TypographyTests.swift`, `ScrollEdgeTests.swift`, `ContentBackgroundTests.swift`, `SurfaceLookTests.swift`
- Catalog pages: `Demo/Sources/Catalog/Pages/Foundations/`. DocC articles: `Sources/iOSMtrls.docc/Theming.md`, `Motion.md`

## Two-tier token system (the central architecture)

Tokens split into two tiers with different override rules:

1. **Signature tokens — locked `IMTheme` statics** (`Theme.swift`). The aesthetic point of the library; NOT themable. Includes: `Surface` (inverted white/black), `Frosted` (the frosted-surface recipe and the tint), `Shadow` (two-layer recipe), `selectionRing`, `separator`, `hairlineWidth`, `Text`/`Icon` colors, the press recipe (`press`, `Press`, `neutralFill`), the quiet chip (`quietChipFill`, the unselected chip's fill in a solid app), the tag label inks (`TagInk`), the modal-`Overlay` treatment, `rowVerticalPadding`, and `ActionGrid.tileHeight`. `IMTheme` is a plain `enum` namespace (Apple's `UIFont.TextStyle` / `UIColor.systemBackground` pattern) — its members are `static let`s, nested enums, and the one `static func`, `controlForeground`.

2. **Style tokens — overridable `IMTokens` struct** (`Tokens.swift`), flowing through the SwiftUI environment. `IMTokens` and every nested group are `Sendable, Equatable` (`Semantic`, `Spacing`, `Radius`, `Typography` and `surfaceFill`'s `IMSurfaceFill` are also `Hashable`; `Motion` and `IMTokens` itself stop at `Equatable` because SwiftUI's `Animation` is only `Equatable`), so SwiftUI can tell an unchanged token set from a changed one when an `.imTokens { }` transform re-runs and skip invalidating every token reader below it. Includes: `semantic` tints, `spacing` scale, `radius`, `typography` roles, `motion`, and `surfaceFill`, the app's surface setting (below). A consumer re-tunes them per app or per subtree; every primitive keeps the signature look because the signature tokens stay locked.

`IMTokens.standard` (the environment default) has every member equal to its matching `IMTheme` static, and `surfaceFill` `.solid` (the `init`'s default; it has no `IMTheme` counterpart) — apps that never touch `IMTokens` render the exact stock appearance, and the `IMTheme` statics are valid constants for direct use. Each `IMTokens` sub-struct's `init` defaults each field to the corresponding `IMTheme.*` static (e.g. `info: Color = IMTheme.Semantic.info`), which is what keeps `.standard` in lockstep with the statics.

### How components read tokens (the rule)

- **Overridable values** → `@Environment(\.imTokens) private var tokens`, then read `tokens.spacing.lg`, `tokens.radius.md`, `tokens.semantic.info`, `tokens.motion.snapSpring`, etc. This is what makes `.imTokens(_:)` re-tuning take effect.
- **Signature values** → read the `IMTheme` static directly: `IMTheme.Surface.primary`, `IMTheme.Surface.page`, `.imElevation(...)`, `IMTheme.selectionRing`, `IMTheme.hairlineWidth`. These do NOT route through the environment, so they can't be overridden — by design.

A single component mixes both: `IMFilledButtonBody` (`Buttons.swift`) reads `tokens.radius.md`, `tokens.typography.body`, and `tokens.motion.pressFade` from the environment and the static `IMTheme.press` wash, and takes its surface from `imElevatedSurface`, which paints the static `IMTheme.Surface.primary` or `IMTheme.Frosted` colors in the look the `surfaceFill` token resolves.

### Environment plumbing (`Tokens.swift`)

- `EnvironmentValues.imTokens` (declared with the `@Entry` macro, default `.standard`).
- `.imTokens(_ tokens: IMTokens)` — install a whole set.
- `.imTokens(_ transform: (inout IMTokens) -> Void)` — tweak individual fields starting from the inherited set (via `IMTokensTransformModifier`, which reads the inherited value, mutates a copy, re-installs). Example: `FeedView().imTokens { $0.spacing.lg = 20 }`.

`IMTokens.rowInsets`/`blockInsets`/`titleBarInsets` are `EdgeInsets` on the token set — the counterparts of the static `EdgeInsets.imRow`/`.imBlock`/`.imTitleBar` in `SurfaceStyle.swift`. `blockInsets` and the sides of `rowInsets` derive from the live `spacing.lg`; the top and bottom of `rowInsets` are the fixed `IMTheme.rowVerticalPadding`, and `titleBarInsets` is fixed (10 × 14), so no token override moves the bars.

## Inverted layering (the signature look) — exact values

The POV: floating surfaces (cards, pills, circles) are *lighter* than the page in light mode and *darker* than Apple's stock dark surfaces in dark mode. Shadows cast onto the substrate — which is why **the page substrate is tuned, not the cards**.

- `IMTheme.Surface.primary` = `Color(uiColor: .systemBackground)` — pure white (light) / pure black (dark). The floating surface itself. NOT a lifted variant of the page; it's inverted from typical Apple layering and sits on top of brighter content.
- `IMTheme.Surface.page` = adaptive: **light** = Apple `secondarySystemBackground` (RGB 242,242,247); **dark** = a custom off-black `UIColor(red: 20/255, green: 20/255, blue: 22/255)` (`#141416`). The dark page sits midway between pure black and Apple's lifted-gray dark tone (≈28,28,30): light enough that the pure-black `Surface.primary` cards stand out against it, dark enough that they still register as floating layers via their drop shadow.

## Two-layer shadow recipe & `.imElevation(_:)` (`Elevation.swift`)

Every elevation is TWO stacked `.shadow()` calls (near + far) so the cast feels physical, not "Photoshoppy": a tight near shadow close to the surface plus a softer, wider far shadow. Colors live in `IMTheme.Shadow`:

- `Shadow.near` and `Shadow.far` are **trait-adaptive dynamic colors** built by a single private `adaptiveBlack(dark:light:)` helper (a black `UIColor` whose alpha switches on `userInterfaceStyle`): light mode `0.10`/`0.08`; dark mode **`0.55`/`0.45`** — black shadows must register on the RGB(20,20,22) dark page where a 0.10 shadow is invisible.
- `Shadow.textNear` = `0.12`; `Shadow.textFar` = `0.10` (tighter/darker, for glyph legibility; these are NOT adaptive — text shadows are always light-weight).

`IMElevation` (a `Sendable, Hashable` enum) cases and their (radius, y) per layer:

| Level | near (r, y, color) | far (r, y, color) | Use |
|---|---|---|---|
| `.none` | (0, 0, `.clear`) | (0, 0, `.clear`) | Shadowless: surfaces that keep card fill/shape but must not cast (dense tile grids, horizontal card bands). Renders clear/zero rather than branching so view identity stays stable across elevation transitions |
| `.low` | (4, 2, `.near`) | (16, 10, `.far`) | Default: cards, filled buttons, toolbar chips, action grid buttons, the toast pill |
| `.medium` | (6, 4, `.near`) | (28, 18, `.far`) | `.imSheet`'s deeper lift — a bottom sheet sits higher off the page than a row card |
| `.text` | (3, 1, `.textNear`) | (10, 4, `.textFar`) | Glyph legibility over busy substrates / `IMBackdropBlur`: `IMPageHeader`, `IMSectionHeader`, `IMSelectionMark` |

Apply with `.imElevation(.low)` (via `ElevationModifier`). Most callers use this rather than hand-rolling `.shadow().shadow()`. `IMTheme.Shadow.*` are read directly only by `IMElevation`.

**Elevated treatment (full recipe):** fill + two-layer shadow + hairline, fused into one internal helper in two forms (`Hairline.swift`, both via `ElevatedSurfaceModifier`): `.imElevatedSurface<S: InsettableShape>(_ shape:, elevation: = .low)` draws the look the app's setting resolves where it sits (`\.imSurfaceLook`, below), and `.imElevatedSurface(_:elevation:look:)` draws the `look` it's given whatever the setting (the toast pill in a frosted app, frosted wherever the toast is attached, `Feedback.md`; the segmented control's track, `Selection.md`). The fixed form draws its `look` under Reduce Transparency too, so each caller passes a frosted or tinted look only once it knows the surface isn't solid, as both do after reading `\.imSurfaceLook` (solid under Reduce Transparency, below). Every elevated surface goes through the first form and none takes a fill parameter: `CardModifier` (Card.swift, so everything built on `.imCard()`), `IMFilledButtonBody` (Buttons.swift) and `IMToolbarButton` (Toolbar.swift, so the panel back chip too). Two surfaces with a recipe of their own draw its parts directly: the sheet card (`Overlays.md`) and frosted or tinted `IMTabs` (at `elevation: .none`, `Navigation.md`). None of them re-derives the order or carries a `colorScheme` read. **The modifier is one chain whatever the look**: it sets its content's `IMContentBackground` (below) from the look, draws the internal `ElevatedSurfaceBackground(shape:elevation:look:)` in one `.background` and the internal `ElevatedSurfaceEdge(shape:look:)` (which reads `colorScheme`, `imControlSurface` and `imOnPrimarySurface`) in one `.overlay`, each switching what it draws on the look. So the receiver keeps its identity, and its `@State` (a form's draft, a scroll position), when the look changes — Reduce Transparency turned on while the app runs, or a new setting — the pattern `FlatRowSurfaceModifier` and `SolidOutlineModifier` follow too (`SurfaceStateTests`). The three looks:

| Look | Content background | Background | Overlay |
|---|---|---|---|
| solid | `.surface` | `shape.fill(Surface.primary).imElevation(elevation)` | dark mode only: `controlOutline` when `imControlSurface && imOnPrimarySurface`, else `selectionRing`, `strokeBorder` at `hairlineWidth` |
| frosted | `.frosted` | a `ZStack` of `FrostedShadow`, `IMBackdropBlur(radius: Frosted.blurRadius)` clipped to `shape` (not hit-testable), and `shape.fill(Frosted.fill)` | `Frosted.edge` `strokeBorder` at `hairlineWidth`, both modes |
| tinted | `.frosted` | a `ZStack` of `FrostedShadow` and `shape.fill(Frosted.embeddedFill)` — no blur of its own | `Frosted.edge`, both modes |

**Solid's dark-mode ring.** Two internal `@Entry` flags (`Hairline.swift`) decide it: the filled button styles and `IMToolbarButton` set `imControlSurface` around their surface, and only a solid elevated `.imCard()` (`CardModifier`, on its content, when its look is `.solid`) sets `imOnPrimarySurface`; the modifier draws `controlOutline` (`systemGray2` dark, ~`rgba(99,99,102)`) only when both are true, so a black button still reads as raised inside a black card, while on the page or on frost (a sheet) it takes the same `selectionRing` as the cards around it and everything there reads even. Cards always keep `selectionRing`; `IMActionGridButton` tiles, the banner and the alert ring their card with it again through `.imSolidOutline` (below), only while solid. The solid hairline is CONDITIONAL on dark mode — it is NOT drawn in light mode, where the shadow alone separates the surface. Surfaces that always draw a hairline use `.imHairline` (below).

Whatever a caller puts in its own `.background` before the helper (the filled buttons' press wash) sits above the fill in every look.

**`FrostedShadow` — the shadow outside the shape only** (frosted and tinted). A translucent fill can't cast the shadow itself (a shadow follows its caster's alpha), and a shadow under the frost or the tint would show through the fill (and under frost, be sampled by the backdrop blur and darken it). So an opaque black copy of `shape`, inset 0.5 pt, casts `.imElevation(elevation)`, and a `.mask` of the internal `OutsideOf` shape — a rect 100 pt past the frame with `shape` cut out, filled even-odd — keeps only the part outside `shape`. The inset keeps the caster's anti-aliased edge wholly inside the cut-out, so no dark fringe rings the surface. The mask draws past its frame (the shadow below a card renders). The floating action button builds its frosted lift shadow from the same `OutsideOf` mask, since its shadow animates (`Actions.md`).

**Rule: a shadow is cast by a shape, never by content.** SwiftUI's `.shadow` on an uncomposited view shadows every element inside it individually — glyphs and nested buttons would cast smudges onto their own card, nested filled buttons would get their shadow doubled, and the blur passes would re-render whenever the content changes (a press fade, a slider drag, a disclosure toggle). So every package surface puts its shadow on an opaque background shape — `.background { shape.fill(IMTheme.Surface.primary).imElevation(...) }` — never on the content: `imElevatedSurface` (the sheet card's too, through `FrostedShadow`), the Toast pill, and the FAB (a raw `.shadow` from its private lift constants, on an opaque circle) all follow it. The public `.imElevation(_:)` modifier shadows whatever it is applied to; that is correct for `.text` on glyphs and for a bare shape, and wrong on a surface with content.

## Selection ring (asymmetric adaptive) — `IMTheme.selectionRing`

`Color(uiColor:)` that is **asymmetrically** adaptive: **dark** = `systemGray4` (≈58,58,60, `#3A3A3C`, a dark gray bright enough to define pure-black `Surface.primary` against the dark page without glowing); **light** = `systemGray3` (≈199,199,204, soft on white). Symmetric opacity would look harsh in one direction. Selection should read as a quiet hint of state, not a border that fights the card. This is also the DEFAULT color of `.imHairline` and the timeline dot's default tint.

`IMTheme.selectionRingWidth` = `hairlineWidth * 3` (1.5pt) — the stroke width for a *selected* row/tile's ring (`IMListRow` in `selectionRing`, `IMActionGridButton` in the accent color) and for `IMSelectionMark`'s white ring, 3× the plain hairline so "chosen" reads clearly without becoming a heavy border. Distinct from `hairlineWidth` (0.5), which is the resting outline width.

## Hairlines — `IMTheme.hairlineWidth` + `.imHairline(_:)` (`Hairline.swift`)

- `IMTheme.hairlineWidth` = `0.5` (the shared "0.5pt outline" width).
- `IMTheme.separator` = `Color(uiColor: .separator)` (iOS system separator color).
- `.imHairline<S: InsettableShape>(_ shape:, color: = IMTheme.selectionRing, width: = IMTheme.hairlineWidth)` (public) overlays `shape.strokeBorder(color, lineWidth: width)` — `strokeBorder` is inside the bounds so it doesn't grow the surface. Default color is `selectionRing`; pass `color: IMTheme.separator` for divider-toned outlines (`IMAvatar`). Standardizes the outline idiom — `IMAvatar`, the FAB (in `Frosted.edge` when frosted), the color swatch, and, while solid, `IMChipGroup` and the toast's pill — so every hairline stays in lockstep. Its internal, conditional-dark counterpart is `.imElevatedSurface` (the elevated-treatment recipe above).
- `.imSolidOutline<S: InsettableShape>(_ shape:)` (internal) — `.imHairline(shape)` while the look read where it is attached (`\.imSurfaceLook`, outside the card it rings, so the card's own look) is `.solid`, nothing otherwise: a frosted or tinted card already outlines itself with `Frosted.edge`, and a `selectionRing` ring over it would double the edge. The private `SolidOutlineModifier` puts the ring in an overlay under an `if`, so the receiver keeps its identity whatever the look. `IMActionGridButton` tiles, the banner card and the alert card ring themselves with it (`SurfaceFillTests.testTheSolidOutlineDrawsOnlyOnSolid`: the ring's `selectionRing` pixel in a solid app, white in a frosted one; `testReduceTransparencyBringsTheSolidOutlineBack`: the `selectionRing` pixel again in a frosted app under Reduce Transparency, where the look is solid).

## Surface fill — `IMSurfaceFill` (`SurfaceFill.swift`) and `IMTheme.Frosted`

`IMSurfaceFill` (`.solid` / `.frosted`; `Sendable, Hashable`) is the app's surface setting: **`IMTokens.surfaceFill`**, a style token, default `.solid` (`IMTokens.standard`, `IMTokens()`, and the environment default), set for an app or any subtree with `.imTokens { $0.surfaceFill = .frosted }`. Each `.imTokens { }` transform starts from the inherited set, so the innermost setting wins either way round: a solid demonstration inside a frosted app, or the reverse. It is the only way to make a surface frosted: every elevated surface follows it through `imElevatedSurface` (above) — cards and everything built on them (`IMSection`, the card disclosure, `IMListCard`, `IMActionGridButton`, the spotlight's card), `IMTabs`, the filled button styles (so `IMFormActions`), and `IMToolbarButton` (so the panel back chip) — and none takes a fill parameter. The setting also reaches what draws its own wash: filter chips (`IMChipGroup`), tags, the floating action button and the segmented control (`IMSegmentedControl`).

A screen has two layers. The **backdrop layer** — the page, the art backdrop, a photo — is what the screen stands on; the setting never changes it. The **surface layer** — cards, sheets, buttons, chips, fields — floats on it, and the setting decides how it fills, in one of three looks.

**The look** is the internal `IMSurfaceLook` (`.solid` / `.frosted` / `.tinted`; `Sendable, Hashable`), resolved by one pure function, `IMSurfaceFill.look(on: IMContentBackground, reduceTransparency: Bool)`, from the setting, what the piece sits on and Reduce Transparency. One internal computed environment accessor, `EnvironmentValues.imSurfaceLook` = `imTokens.surfaceFill.look(on: imContentBackground, reduceTransparency: accessibilityReduceTransparency)`, resolves it where it is read, under the innermost setting, the nearest surface's content background and the system's Reduce Transparency. `SurfaceLookTests` pins the table and the environment resolution.

| Setting | on `.surface` (the page, an opaque surface) | on `.art(_)` | on `.frosted` (frost) |
|---|---|---|---|
| `.solid` | solid | solid | solid |
| `.frosted` | frosted | frosted | tinted |
| either, under Reduce Transparency | solid | solid | solid |

**Reduce Transparency turns every frosted and tinted surface solid, sheets included.** Under `accessibilityReduceTransparency` the resolver returns `.solid` whatever the setting and the content background, so cards, buttons, tabs, rows, the floating action button and the sheet's card draw the opaque `Surface.primary`. The chip, tag and segmented-track washes (`quietChipFill`, `neutralFill`, a semantic tag's tint) are what solid means for them: light washes of the text color or the tag's tint with no blur, so they stay translucent. It is folded into `\.imSurfaceLook` itself, not applied inside `ElevatedSurfaceModifier`, so every reader follows it: every surface drawn through `imElevatedSurface`, the flat rows, the chips, tags, the floating action button, the segmented control, and the pieces that branch on the look directly — the banner's scrim, `.imSolidOutline` (so the ring comes back around the tiles, the banner and the alert) and the toast's pill (`Feedback.md`). The sheet card, frosted in either setting, reads `accessibilityReduceTransparency` itself and turns opaque (`Overlays.md`). What isn't a surface keeps its blur: the backdrop layer (the art backdrop), the overlays' own blurred screens (`IMModalBackdrop` under the alert, the actions overlay and the spotlight) and the panel's art bar strip (`Navigation.md`). Tests set it through the underscored, writable `\._accessibilityReduceTransparency` (the public key is read-only): `SurfaceLookTests` (the table and the environment), `SurfaceFillTests` (a frosted app's card on frost opaque `Surface.primary`; the solid outline), `BannerTests` (the scrim's opaque top), `ToastTests` (the pill opaque, attached on the page or on frost), `SegmentedControlTests` (the solid track and thumb) and `SheetTests` (the card and the title's backing opaque, the content on `.surface`).

- **Solid** — the standard opaque `Surface.primary` surface with the dark-mode `selectionRing` hairline.
- **Frosted** — frost for a surface on the backdrop layer: pure Gaussian blur (no tint, no saturation boost) under a translucent fill, a light edge in both modes, and the shadow outside the shape only (recipe above). Size, radius, padding, and press feedback are unchanged; a `.flat` (nested) card still draws nothing whatever the setting.
- **Tinted** — a piece sitting on frost (a field, row, button or chip in a frosted card or on a sheet): the tint, `Frosted.embeddedFill`, drawn with no blur of its own over the frost, plus the `Frosted.edge` hairline and the piece's elevation shadow outside the shape only, so a tinted button or card reads raised as its solid form does. It reads as the solid surface made frosty, standing out from the frost without breaking it. A tinted surface tells its content it sits on frost (`.frosted`), so text on it takes the frosted colors and a piece nested in it tints in turn (`SurfaceFillTests.testWhatSitsOnASurfaceTakesTheNextLook`).
- **Flat rows** (the self-filled rows behind the internal `imFlatRowSurface()`, `Layout.md`) take the same three looks with **no edge and no shadow**, since a full-bleed rectangle has no shape to outline and sits flush against its neighbors: `Surface.primary` when solid, `IMBackdropBlur(radius: Frosted.blurRadius)` under `Frosted.fill` when frosted, and `Frosted.embeddedFill` when tinted (a row on a sheet). `IMReorderableRowList`'s list form fills its rows the same way (`Lists.md`).

`IMTheme.Frosted` (signature-locked, `Theme.swift`) holds the recipe and the colors content on frost uses:

| Member | Value |
|---|---|
| `fill` | `Surface.primary`, translucent — white 0.6 light / black 0.5 dark (a dynamic `UIColor` over the resolved `systemBackground`). At 0.6 the light frost stays light enough over near-black art that `Text.primary`, `secondaryText`, and `tint` on the fill and on `highlight` hold 4.5:1 |
| `edge` | white 0.6 light / white 0.15 dark (private `adaptiveWhite(dark:light:)`) |
| `highlight` | white 0.5 light / white 0.12 dark — a lifted row (the playing track) |
| `secondaryText` | `#2C2C2E` light / `#D1D1D6` dark — darker/lighter than the system secondary label so it holds contrast on the frost; `Text.secondary` resolves to it on `.frosted` |
| `tint` | `#004A99` light / `#6CB0FF` dark — links, on states and tinted glyphs on the frost, where the stock accent fails 4.5:1 (3.06:1 on the light fill over a black cover). Measured over art at the default washes (0.7) under the fill and the highlight, the worst cases are 6.58:1 on the light fill over a black cover and 4.59:1 on the dark highlight over a white one (`ArtWashTests.testFrostedTintHoldsOnFrostOverArt`). The library's accent glyphs and labels resolve to it on `.frosted` (the tint role below); apps use it for their own tinted text there |
| `embeddedFill` | **the tint**: `Surface.primary`, translucent — white 0.6 light / black 0.5 dark, its own dynamic `UIColor` over the resolved `systemBackground` (so retuning it never moves `fill`), drawn with no blur of its own, with the `edge` hairline. Laid over `fill` over art at the default washes (0.7), `secondaryText` holds at worst 12.2:1 (dark, white cover) and `tint` at worst 7.76:1 (light, black cover) (`ArtWashTests.testTextHoldsOnTheTintOverArt`) |
| `blurRadius` | 24 |

The quiet chip, the segmented control's thumb and the tag label inks sit beside `neutralFill` as internal `IMTheme` statics:

| Member | Value |
|---|---|
| `quietChipFill` | `Color.primary.opacity(0.16)`, twice `neutralFill` — the resting fill of an unselected chip in a solid app. It composites to `#D6D6D6` on a white card, `#CBCBCF` on the light page and `#3A3A3B` on the dark page, so the chip reads as a filled pill and stays clearly quieter than a selected chip's accent |
| `segmentThumbFill` | `Surface.primary` (white) in light mode, `systemGray2` (~`rgb(99,99,102)`) in dark mode, opaque in both — the chosen segment of `IMSegmentedControl` in a solid app, a flat pill (no shadow) on its `neutralFill` track. The dark gray is close to the gray iOS gives a chosen segment in dark mode (measured `rgb(101,101,107)`), where a black pill would sink into the dark track |
| `TagInk` { `info`, `success`, `warning`, `destructive` }, `color(_ role: IMSemantic)` | the label inks of `IMTag`'s charged tones, used while the role keeps its stock color (`DataDisplay.md`): info `#0059A5` light / `#28A2FF` dark, success `#1C682F` / the system green, warning `#725B00` / the system yellow, destructive `#A62528` / `#FF696B` — a darker shade of the system hue in light mode; in dark mode the system color where it holds, lifted toward white where it doesn't. Each holds 4.5:1 over its tone's wash on the solid card, the page, frost on the backdrop and the tint, in both modes. The worst cases are frost over art at the default washes: info 4.76, success 4.77, warning 4.79, destructive 4.78:1 over a black cover in light mode; 4.78, 5.58, 6.72, 4.77:1 over a white cover in dark (`TagTests.testEveryChargedTonesLabelHoldsItsContrast`). `destructive` is also the stock red of a destructive label on frost (below) |

`embeddedFill`, `quietChipFill`, `segmentThumbFill` and the `TagInk` colors live only in `Theme.swift`, and tests compare against the constants rather than literals, so retuning any of them is a one-line change.

Primary text on frosted is the ordinary `Text.primary`.

## Surface style nesting — `IMSurfaceStyle` (`SurfaceStyle.swift`)

`IMSurfaceStyle` (`.elevated` / `.flat`; `Sendable, Hashable`), propagated via `EnvironmentValues.imSurfaceStyle` (declared with the `@Entry` macro, **default `.elevated`**).

- `.elevated`: rounded fill + corner radius + two-layer drop shadow + dark-mode hairline — the floating-surface look on `Surface.page`.
- `.flat`: no fill, no corners, no shadow, no hairline — the surface defers to its parent.

**Who reads it:** two readers in the library. `CardModifier` is one; the other is the internal `.imFlatRowSurface()` (private `FlatRowSurfaceModifier`) behind the self-filled flat rows, whose contract is in `Layout.md`: under `.elevated` a row paints its own full-bleed surface in the look the setting gives it where it sits (solid, frosted, or the tint, never with an edge or a shadow), under `.flat` nothing — nor in a container that fills its rows itself (the internal `imContainerFillsRows`, set by `IMReorderableRowList`'s scrolling form). Widgets (pickers, sliders, toggles, text inputs) do NOT read it — they never paint a fill, and their container supplies the surface. `.imCard()` overrides the value to `.flat` for its content slot so **nested card primitives demote themselves automatically**, preventing shadow-on-shadow and double-padding. Override per-subtree with `.imSurfaceStyle(_:)` for custom surface primitives that join the contract. Key + `.imSurfaceStyle(_:)` modifier are public.

This file also defines the static `EdgeInsets` presets. Each is defined *as* its `IMTokens.standard.*` counterpart — `.imRow = IMTokens.standard.rowInsets`, `.imBlock = .blockInsets`, `.imTitleBar = .titleBarInsets` — so the literal recipe lives in exactly one place (the `IMTokens` derived-insets extension) and the static and environment-aware forms can never drift. They are fixed public constants for call sites (e.g. `.imCard(padding: .imBlock)`); library primitives read the environment-aware forms (`.imRowPadding()`, `tokens.blockInsets`, `tokens.titleBarInsets`) so `.imTokens` spacing overrides flow through:
- `.imRow` = 22 vertical (`IMTheme.rowVerticalPadding`, fixed — the space a 64 pt row leaves around one line of `rowTitle` text, so a one-line text row is 64 pt and taller content makes a taller row) / 16 horizontal (`spacing.lg`) — **the row recipe's insets**; no fixed or minimum row height. Every row-like primitive applies them through `.imRowPadding()`; `Layout.md` holds the recipe and its consumers. One recipe covers rows that are their own surface and rows inside a card.
- `.imBlock` = uniform 16 (prose/block cards).
- `.imTitleBar` = 10 vertical / 14 horizontal, **fixed** (not derived from spacing) — shared by the panel title bars `IMPanelTitleBar` and `IMArtPanelTitleBar` + `IMToolbar`, tighter than the row recipe so a bar reads as chrome.

## What text sits on — `IMContentBackground` and `IMTextStyle` (`ContentBackground.swift`)

`IMContentBackground` (`Sendable, Hashable`): `.surface` (the page, or an opaque surface in the mode's colors), `.frosted` (frosted), `.art(IMArtTone)`. `IMArtTone` is `.light` / `.dark` (light art carries dark text), with `init(_ colorScheme:)` for the tone that follows a mode. It travels down in the public `EnvironmentValues.imContentBackground` (`@Entry`, default `.surface`), which `.imContentBackground(_:)` sets for an app's own surface. A second, internal entry, `imArtSecondaryHolds` (default `true`), says whether the nearest art's washes hold its secondary text at 4.5:1.

**Who sets it.** `ElevatedSurfaceModifier` (`Hairline.swift`) on its content: `.surface` for the solid look, `.frosted` for the frosted and tinted looks — so every elevated card (`.imCard` and everything built on it), filled button, toolbar chip, action-grid tile and the segmented control's frosted or tinted track tells its label what it sits on. Frosted or tinted `IMTabs` and every sheet's card draw in their own single chain, not through the modifier, and set it themselves: the tabs the same value the modifier would, the sheet's card `.frosted` in either setting, so a sheet's content sits on frost (`.frosted`) and takes the next look from the setting: solid in a solid app, tinted in a frosted one. Under Reduce Transparency the sheet's card is opaque and sets `.surface` (`Overlays.md`). A nested `.flat` card draws nothing and sets nothing, so its content keeps the outer card's value. `imFlatRowSurface()` sets it while it paints (`.elevated`) the way the elevated surfaces do: `.surface` on the solid fill, `.frosted` on frost or the tint; inside a card it passes the inherited value on. `IMReorderableRowList`'s scrolling form sets it the same way on each row's content, from the look of the row background it draws (`Lists.md`). The other opaque fills set `.surface`: solid `IMTabs`, and the segmented control's solid thumb for its chosen label. Two overlays set it for what they hold, which stands on their own blurred screen, the backdrop layer, wherever they're attached: `IMSpotlightLayout` sets `.art` in the mode's tone (its washed blur) and `.imActionsOverlay` sets `.surface` on its content, so their cards and tiles are frosted in a frosted app, never tinted, even attached on frost (`Overlays.md`). Outside every surface it is `.surface`, the page.

**`IMTextStyle`** (public `ShapeStyle`, internal `Role` `.primary`/`.secondary`/`.destructive`) is what `IMTheme.Text.primary` and `.secondary` are; `resolve(in:)` reads `imContentBackground`, `imArtSecondaryHolds` and `imTokens`:

| Sits on | primary | secondary |
|---|---|---|
| `.surface` | `Color.primary` | `Color.secondary` (the system's secondary label, unchanged) |
| `.frosted` | `Color.primary` | `Frosted.secondaryText` |
| `.art(.light)` | black | `#2C2C2E`, or black when `imArtSecondaryHolds` is false |
| `.art(.dark)` | white | `#D1D1D6`, or white when it is false |

The destructive role takes `imTokens.semantic.destructive` on `.surface`. On `.frosted` an app's own token is used as given, but the stock red (`IMTheme.Semantic.destructive`) gives way to `IMTheme.TagInk.destructive` (`#A62528` light / `#FF696B` dark), which holds 4.5:1 on the frosted fill and on the tint over it, over art at the default washes: at worst 5.51:1 (light, the fill over a black cover, where the stock red is 2.73:1) and 5.39:1 (dark, the fill over a white cover) (`ArtWashTests.testDestructiveHoldsOnFrostOverArt`). On art it takes a red in the system red's hue that holds 4.5:1 there: `#7A1C17` on light art, `#FFB5B0` on dark (`IMArtInk.destructive`). The tint role (internal `IMTextStyle.tint`) takes `Color.accentColor` on `.surface` and art and `Frosted.tint` on `.frosted`; the library's accent-tinted text and glyphs draw in it — `IMIconButton`'s on state, an active `IMActionGridButton`'s label, an open date pill.

On art the colors are fixed per tone (internal `IMArtInk`), so they read whatever the mode. Every library site that draws text in `Text.primary`/`.secondary` — row values, footers, captions, headers, button labels — follows the surface with no parameter, so apps don't pass `Frosted.secondaryText` by hand. A site that needs a `Color` (a badge tint it resolves, a shadow) uses `Color.primary`; a ternary that mixes a style with a `Color` boxes both in `AnyShapeStyle`. `ContentBackgroundTests` pins the table (rendered pixels in both modes) and which surfaces set what.

## Token group structure (under `IMTheme`)

Sub-enums for roles with multiple variants; flat statics for one-offs.

- `Surface` { `.primary`, `.page` }
- `Frosted` { `fill`, `embeddedFill`, `edge`, `highlight`, `secondaryText`, `tint`, `blurRadius` } — the frosted surface and the tint (values above).
- internal `TagInk` { `info`, `success`, `warning`, `destructive` } — the tag label inks, also the stock red of a destructive label on frost (values above).
- `ActionGrid` { `tileHeight` 76 } — the fixed height of every `IMActionGridButton`, public so a view placed around a grid row (a card sitting exactly where a menu's top row sits) reads the real metric (`Actions.md`).
- `Text` { `.primary`, `.secondary` } — `IMTextStyle` shape styles that resolve from what they sit on (`IMContentBackground`, below); not `Color`s.
- `Icon` { `.muted` = `.secondary`, `.disabled` = `.secondary.opacity(0.5)` }
- `Shadow` { `.near`, `.far`, `.textNear`, `.textFar` }
- `Semantic` { `.info` = `.blue`, `.success` = `.green`, `.warning` = `.yellow`, `.destructive` = `.red` } — the static *defaults* that seed the overridable `IMTokens.Semantic` set. Status primitives (`IMTag`, `IMBanner`) don't read these statics directly; they resolve through the `IMSemantic` axis enum (below), which colors against the live `IMTokens.Semantic` so overrides flow through.
- `Spacing` (4pt grid) { xs 4, sm 8, md 12, lg 16, xl 24, xxl 32 }
- `Radius` { sm 8, md 12, lg 16 } — chips→sm, inputs→md, cards/panels→lg.
- `Press` { surfaceOpacity 0.85, ghostOpacity 0.6, glyphOpacity 0.5 } — per-affordance label dim while pressed (filled dims least, bare glyphs most).
- `Overlay` { blurRadius 20, scrimOpacity 0.4 } — shared modal backdrop recipe.
- `Typography` { `pageTitle` `.title.weight(.bold)`, `sectionHeader` `.callout.weight(.semibold)` (16 pt at the default size), `rowTitle` `.headline`, `body` `.body`, `caption` `.caption`, `code` `.system(.footnote, design: .monospaced)` } — every role a system text style, so all scale with Dynamic Type (see "Typography roles" below).
- `Motion` { `snapSpring` (resp 0.32, damp 0.86), `presentSpring` (0.35, 0.85), `modalSpring` (0.42, 0.86), `overlayFade` (easeInOut 0.18), `pressFade` (easeOut 0.12), `selectionFade` (easeInOut 0.15), `dismissThreshold` 60, `dismissThresholdCompact` 30 }.
- Flat one-offs: `selectionRing`, `controlOutline`, `separator`, `destructive`/`success`/`warning` (also exposed inside `Semantic`), `press`, `neutralFill` (= `Color.primary.opacity(0.08)`, same recipe as `press` but a resting fill, not a transient hit overlay), internal `quietChipFill` (= `Color.primary.opacity(0.16)`, the quiet chip, above), internal `segmentThumbFill` (white light / `systemGray2` dark, the segmented control's solid thumb, above), `hairlineWidth` (0.5), `selectionRingWidth` (1.5), `rowVerticalPadding` (22, the `.imRow` top and bottom padding above). Plus the static func `controlForeground(enabled:role:)` (internal — the shared glyph-color cascade, below).

Note: `Semantic`, `Spacing`, `Radius`, `Typography`, `Motion` are mirrored as overridable structs inside `IMTokens`; `IMTokens.surfaceFill` is a style token with no `IMTheme` static. Everything else (`Surface`, `Frosted`, `Shadow`, `selectionRing`, `selectionRingWidth`, `separator`, `Text`, `Icon`, press recipe, `Overlay`, `hairlineWidth`, `rowVerticalPadding`, `ActionGrid.tileHeight`) is NOT in `IMTokens` — signature-locked.

## `IMSemantic` — the canonical status axis (`Semantic.swift`)

A public `enum IMSemantic: Sendable, Hashable` with exactly the four *charged* status roles — `.info`, `.success`, `.warning`, `.destructive` — that carries the one-and-only mapping from role to color and to SF Symbol:

- `func color(_ semantic: IMTokens.Semantic) -> Color` resolves each case against a *live* `IMTokens.Semantic` set (passed in, not read statically) so per-subtree `.imTokens` re-tints flow through.
- `var systemImage: String` maps each role to its filled glyph (`info.circle.fill`, `checkmark.circle.fill`, `exclamationmark.triangle.fill`, `xmark.octagon.fill`) — the leading glyph on an `IMBanner`.
- `var severityLabel: String?` (internal) is the severity VoiceOver speaks for that glyph: `nil` for `.info`, "Success", "Warning", "Error" — the banner glyph's accessibility label (`Feedback.md`).

`IMSemantic` is shared by the two status-bearing primitives so they can't drift: **`IMBanner.Style` is a `public typealias` of `IMSemantic`** (call sites spell the bare `.info`/`.success`/… cases), and `IMTagTint` keeps its own case shape (it adds an uncharged `.neutral`) but delegates its four charged cases to `IMSemantic.color(_:)`. A primitive with an extra uncharged case keeps that case on its own type; only the charged cases route here.

## Control-foreground cascade — `IMTheme.controlForeground(...)`

Internal static helper `IMTheme.controlForeground(enabled: Bool, role: ButtonRole?) -> AnyShapeStyle` centralizes the label/glyph color precedence shared by the filled/ghost button styles, `IMToolbarButton`, `IMActionGridButton`, and the `IMDatePickerPill` of `.imRow` date pickers: **disabled → `Icon.disabled`; `.destructive` role → the overridable `semantic.destructive` token (an `IMTextStyle` that reads `\.imTokens` where it is drawn, with the reds that hold on frost and on art, above); otherwise `Text.primary`** — both resolving from what the control sits on. Written once so those sites can't diverge (`IMActionGridButton` resolves its extra `active` branch and the pill its presented branch first, each to the tint role, the accent or `Frosted.tint` on frost, then delegate here). `IMIconButton` has its own cascade (`Actions.md`), because it needs the muted-when-inactive state `controlForeground` doesn't model.

## App-facing motion primitives (`Motion.swift`)

The `Motion` *token* group above (springs, `dismissThreshold`) is what package components animate *with*. `Sources/Foundations/Motion.swift` is separate: it holds the **only two motion calls an app is meant to write**, because apps never hand-roll `withAnimation`/`.transition` (the motion policy — see `Conventions.md`). Both are Reduce-Motion–aware, so the whole system slows and stills together.

- **`imInstantSwitch(_ changes: () -> Void)`** (`@MainActor` free function) — swap a scene's root content **instantly, tab-bar style**, with no slide or fade. Wraps `withTransaction(\.disablesAnimations, true, changes)`, so it suppresses the `.animation(_:value:)` slide baked into any scene-level value animation. Wrap the view flip plus any panel/selection resets that should land already-settled inside the closure; keep overlay *dismissals* (the menu that triggered the swap) outside so they still fade over the swapped view.
- **`.imCrossfade(value: some Hashable)`** (View modifier) — crossfade the receiver whenever `value` changes, for a root/phase swap that legitimately *wants* motion (a sign-in wizard step, a mode change). Re-identifies the content on each change (`.id(value)` + `.opacity`) and animates through the Reduce-Motion resolver below (instant, `nil`, under `\.accessibilityReduceMotion`). Prefer this to a hand-rolled `.transition`.

### Reduce-Motion resolvers — the single collapse point (`Motion.swift`)

`Motion.swift` also defines the **one place the Reduce-Motion collapse lives**, as two public methods on `IMTokens.Motion` that every animating primitive routes its spring through instead of each site re-deciding the fallback:

- **`resolved(_ full: Animation, reduceMotion: Bool) -> Animation`** — returns `full` when RM is off, and softens to the gentle `overlayFade` when RM is on. For sites that should still animate under RM, just gentler (Sheet/Alert/Banner/Toast present-settle springs, the drag-reject snap-back, Disclosure toggle, Carousel/CardStack/PageIndicator settle, the swipeable row's snap, the Tabs content crossfade, the `IMSearchField` Cancel spring, the `IMChipGroup` `selectionFade`).
- **`resolvedOrNil(_ full: Animation, reduceMotion: Bool) -> Animation?`** — returns `full` when RM is off, `nil` when RM is on, for sites that should animate to *nothing* under RM (the Tabs underline slide, the segmented control's thumb slide, the FAB lift and layer fade, `imCrossfade`, the paused-backdrop and `imArtBackdrop` substrate crossfades, the art panel bar's strip fade).

So a component passes its own full-motion spring and the resolver applies the system policy; the RM decision is not re-written per site. (`imInstantSwitch` and overlays that are already `overlayFade` + `.opacity` — actions/loading — read correctly under RM without a resolver.)

## Status bar — `.imStatusBar(_:)` and `.imStatusBarTone(_:)` (`StatusBar.swift`)

SwiftUI has no status-bar style modifier, and iOS 26 resolves `.default` from what lies behind the bar, not always again after a switch of appearance. The library owns the icons: **`.imStatusBar(_ style: IMStatusBarStyle = .automatic)`**, attached once at a scene root. `IMStatusBarStyle` (`Sendable, Hashable`) mirrors UIKit's names: `.automatic`, `.lightContent`, `.darkContent`. `.automatic` follows the tone under the bar: the private `IMStatusBarModifier` reads the art tone reported up the tree (`IMArtTonePreferenceKey`, `DataDisplay.md`) with `onPreferenceChange` into `@State`, else `\.colorScheme`, through the internal `IMStatusBarStyle.resolved(reportedTone:colorScheme:)` (light icons over dark). The art backdrop and art rows report their tone (the mode's, or their `tone:`), and **`.imStatusBarTone(_ tone: IMArtTone)`** lets content the library doesn't wash (a sharp photo under the bar) declare one; a hidden `.imKeepsPlace` root reports nothing (`Navigation.md`). A tone reported from a pushed navigation destination reaches a modifier on the scene root outside the `NavigationStack` (checked on the simulator: an Album page given `tone: .dark` in light mode turns the icons light).

**Mechanism (a UIKit bridge, `Conventions.md`).** The modifier's `.background` holds the private zero-size `IMStatusBarWindow` (`UIViewRepresentable`, untouchable, hidden from VoiceOver). Its `Anchor` view, on `didMoveToWindow` with a window scene, shows a second `UIWindow` on that scene — `isUserInteractionEnabled = false`, `accessibilityElementsHidden`, a clear root `StyleController` whose `preferredStatusBarStyle` is the resolved style — and hides it when the anchor leaves its window. UIKit takes the status bar from the topmost window, so the latest `.imStatusBar` shown wins (a scene presented over a root that has its own). `updateUIView` passes each new style; the controller calls `setNeedsStatusBarAppearanceUpdate()` on a change, so the icons follow a switch of appearance in both directions (checked on the simulator: light → dark → light). The topmost-window rule is observed UIKit behavior, not documented API: re-check it on each iOS release. The resolution and the reporting are unit-tested (`ContentBackgroundTests`); the window needs a real window scene, so the icons themselves are checked on the simulator.

## Status-bar scroll edge — `.imStatusBarEdge()` (`ScrollEdge.swift`)

iOS 26 draws its soft scroll-edge effect (a blur and fade of scrolled content) only under a bar. A screen with no top bar — the usual iOSMtrls screen, whose `IMPageHeader` scrolls away with its content, in a hidden-bar `NavigationStack` or none — gets none, so content scrolled to the top runs under the clock. **`.imStatusBarEdge()`** (public, on the screen's scrolling root) gives it the system's own effect under the status bar: `scrollEdgeEffectStyle(.soft, for: .top)` plus a `safeAreaBar(edge: .top, spacing: 0)` holding the private `IMStatusBarEdgeModifier`'s one element, `Text(verbatim: " ")` in a zero-height `.frame(height: 0, alignment: .bottom)`, `.clipped()`, not hit-testable, and replaced for accessibility by a hidden `Color.clear` (`.accessibilityRepresentation { Color.clear.accessibilityHidden(true) }`).
- **VoiceOver and `axe`:** the element takes the empty representation because the alternatives leave something for `axe describe-ui` to list at the top of every screen with the edge. `.accessibilityHidden(true)` on the text, with or without `.accessibilityElement(children: .ignore)`, and hiding a wrapping `VStack` all leave a StaticText labeled `" "` (x 198.7, y 41.7, 4.7 × 20.3 pt, no traits), though the in-process test finds nothing (`AccessibilityTests.testStatusBarEdgeAddsNoElement`). An `Image` in place of the text shows up as an `Image` labeled `circle`. With `.accessibilityRepresentation { Color.clear.accessibilityHidden(true) }`, `axe` lists no labeled element (only an unlabeled zero-height Group), and the scrolled edge is unchanged on the Calendar month view and Account Settings, light and dark. `axe` is not VoiceOver: an on-device VoiceOver check is the deciding test that nothing at the top of the screen is reachable.
- **The trigger is empirical iOS 26 behavior, not documented API — re-check it on each iOS release** (scroll Account's Settings under the clock on the simulator). If the system stops drawing it, the edge disappears and layout stays unchanged (`ScrollEdgeTests` guards the zero inset).
- **Why that element:** the system softens content only beneath a bar's elements. It skips a bar that draws nothing (`Color.clear`, `EmptyView`, verified on the iOS 26.5 simulator) and a zero-height shape; a bar with height pushes content down. The clipped blank text is an element that draws nothing and adds no inset (`ScrollEdgeTests` pins content at the 62 pt safe-area top with and without it).
- **Why `.bottom` alignment:** the text hangs above the bar's bottom edge, inside the status bar, so the effect ends at the safe-area line. Centered, the text reaches below it and the edge reaches the top of a page header resting there (`IMPageHeader` at 16 pt below the safe area dims slightly at rest).
- At rest nothing shows (Settings at rest is pixel-identical with and without it); the effect appears as content scrolls under the status bar and follows light and dark mode as the system does. No test renders it, so it is checked on the simulator.
- **A panel's title bar is such a bar:** `.imPanelChrome` and `.imArtPanelChrome` host their bar in a top `safeAreaBar`, so a panel destination never adds `.imStatusBarEdge()` (`Navigation.md`).
- **A screen with its own top bar doesn't use it:** host the bar in `safeAreaBar(edge: .top, spacing: 0)` over the scroll view (an `IMToolbar` there is an element), and the system softens content under the bar and the status bar together.
- `.imSheet(…, title:)` hosts its title in a top `safeAreaBar` the same way, and backs it with the card's frost because the system's soft edge alone doesn't keep content out of the title (`Overlays.md`).
- Catalog: the Page Header page's Loaded demo, the top of a reading-list screen on a `.fill` band, its header carrying a trailing count over flat rows.

## Typography roles — `IMTokens.Typography`

Six `Font` roles (`Sendable, Hashable`), each defaulting to its `IMTheme.Typography` static. Fonts are style tokens; **text colors are not** — they stay the locked `IMTheme.Text` colors, so an override re-fonts a site and leaves its color alone. Every library text site that renders one of these roles reads it from `@Environment(\.imTokens)` (string-label views like `IMListRowStringLabel`, `IMTimelineLabel`, `IMSliderDecorationView`, `IMActionGridButtonStringLabel` carry their own `tokens` read), so `.imTokens { $0.typography.<role> = … }` reaches each one:

| Role | Read by |
|---|---|
| `pageTitle` | `IMPageHeader` (via `imHeaderTreatment`) |
| `sectionHeader` | `IMSectionHeader` (via `imHeaderTreatment`), so also `IMFieldLabel`, `IMSection`'s header, and the catalog's page/group/sidebar headers |
| `rowTitle` | `IMListRowStringLabel` title, `IMRowLabeledContentStyle` label, `imPickerRowLabel()` (stepper, toggle, color/menu/date pickers), `IMSlider` label, `IMCardDisclosureGroupStyle` header, `IMTimelineLabel` title, banner title, `IMBarProgressViewStyle` label, the sheet title (`IMSheetTitleBar`) |
| `body` | `IMRowLabeledContentStyle` value; filled (`.imPrimary` semibold / `.imSecondary` regular) and `.imGhost` (medium) labels as `body.weight(…)`; the `IMDatePickerPill` text (`body.monospacedDigit()` on the time pill) |
| `caption` | list-row + timeline subtitles, banner message, `IMCardButton` label, `IMActionGridButtonStringLabel` title, `IMTagStringLabel` glyph + text, `IMChipGroup` chip label and `IMSegmentedControl` segment label (`caption.weight(.semibold)`), `IMSpinnerProgressViewStyle` label, `IMSliderDecorationView` text (`caption.monospacedDigit()`) |
| `code` | no library site |

Sites that add emphasis apply it on top of the role (`caption.weight(.semibold)`), so an override keeps the emphasis. Deliberately **not** routed: text inputs (the UIKit-bridged fields take `UIFont.preferredFont(forTextStyle: .body)`, and `IMTextEditor`'s SwiftUI `.body` matches them); bar and dialog titles (`IMToolbar` title, `IMPanelTitleBar`, `IMAlert` title — not rows, stay `.headline`, unlike the sheet title above); `.subheadline`/`.footnote`/`.caption2`/`.title3` sites (no role); standalone glyph sizing (chevrons, swipe-action and selection-mark symbols, `.system(size:)` icons).

## Rule: bespoke per-component constants are deliberately NOT tokens

Tuned per-interaction values — `IMCardStack` fling geometry, `IMSkeleton`'s shimmer, FAB lift choreography — live as named `private` constants in their component files, never as tokens. The reason: a theme override (via `.imTokens`) must not be able to distort a carefully tuned interaction. When adding a value, ask whether a consumer should ever re-theme it; if not, keep it a private component constant, not a token.

## Page and section headers

### IMSectionHeader — `SectionHeader.swift`
The "labels vanish over `IMBackdropBlur`" fix. Generic over `Content`; string init renders `IMSectionHeaderStringLabel`.
- Legibility + layout come from the shared internal `imHeaderTreatment(_ role: KeyPath<IMTokens.Typography, Font>, foreground:)` (in `Sources/Internal/ContentHelpers.swift`, a private `IMHeaderTreatment` modifier that reads `@Environment(\.imTokens)`), the one recipe `IMPageHeader` and `IMSectionHeader` both apply to their slot: `.font(tokens.typography[keyPath: role])` + the header's `foreground` (an `AnyShapeStyle`) + a legibility shadow — `.imElevation(.text)`, or on art (`IMContentBackground.art`) the art-text shadows in the art's tone (the private `IMHeaderLegibility`, through `imArtTextShadow(_:)`, `DataDisplay.md`) — + leading `frame(maxWidth: .infinity)` + `.accessibilityAddTraits(.isHeader)` (both headers join VoiceOver's headings rotor; `IMFieldLabel` removes the trait from its section header — see `Inputs.md`). `IMSectionHeader` passes `\.sectionHeader` with `IMTheme.Text.secondary`.
- The look: **sentence case, semibold `.callout` (16 pt at the default text size, scales with Dynamic Type), muted `IMTheme.Text.secondary`** — applied by the generic body, so custom content gets it too. `.imSectionTextForeground(_:)` (any `ShapeStyle`; the public `\.imSectionTextForeground` environment value, an `AnyShapeStyle?`, `nil` by default) replaces that style for the section headers and `IMSection` footers inside a view; the internal `IMTheme.sectionTextStyle(_:)` picks the override or `Text.secondary`. Shop passes `IMTheme.Text.primary` for headers on its sharp beans. The string label renders the title as written (no uppercasing, no tracking) and keeps `.textCase(nil)` so a `Form`/`List` section header doesn't re-case it.

### IMPageHeader — `PageHeader.swift`
Large screen-title header, the page-title counterpart to `IMSectionHeader`. Generic over `Content`; the `where Content == Text` string init (`IMPageHeader("Library")`) renders the title **as-is — no uppercasing** (page titles are headings, not labels). Body applies the same shared `imHeaderTreatment` recipe as `IMSectionHeader` — here with `\.pageTitle` (`.title.weight(.bold)`) and `IMTheme.Text.primary` — so it gets leading alignment, the `.isHeader` trait, and the same `.imElevation(.text)` two-layer legibility shadow, surviving over a `IMBackdropBlur`. Demo scene screens title themselves with it; catalog component pages use `.navigationTitle` instead.

## See also
- `Conventions.md` — `IM`/`im` prefixing, visual-only primitives, style-protocol idioms, the enforcement doctrine and the motion policy that governs `Motion.swift`.
