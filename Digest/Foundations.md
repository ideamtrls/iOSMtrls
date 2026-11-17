---
scope: Design tokens (locked IMTheme statics, overridable IMTokens incl. typography roles), the surface look (inverted layering, two-layer elevation, hairlines, the surface setting and its solid/frosted/tinted looks, IMSurfaceStyle nesting), the two blurs (IMBlur — frost and mist), what text sits on (IMContentBackground, IMTextStyle), IMSemantic, the motion primitives and Reduce Motion resolvers, the status bar and its scroll edge, and IMPageHeader/IMSectionHeader
globs: [Sources/Foundations/Blur.swift, Sources/Foundations/ContentBackground.swift, Sources/Foundations/StatusBar.swift, Sources/Foundations/Elevation.swift, Sources/Foundations/Hairline.swift, Sources/Foundations/Motion.swift, Sources/Foundations/PageHeader.swift, Sources/Foundations/ScrollEdge.swift, Sources/Foundations/SectionHeader.swift, Sources/Foundations/Semantic.swift, Sources/Foundations/SurfaceFill.swift, Sources/Foundations/SurfaceStyle.swift, Sources/Foundations/Theme.swift, Sources/Foundations/Tokens.swift]
keywords: [IMTheme, IMTokens, imTokens, signature tokens, two-tier tokens, Surface.primary, Surface.page, inverted layering, IMElevation, imElevation, IMTheme.Shadow, two-layer shadow, shadow from shape, selectionRing, selectionRingWidth, controlOutline, hairlineWidth, imHairline, imSolidOutline, imElevatedSurface, ElevatedSurfaceBackground, ElevatedSurfaceEdge, FrostedShadow, OutsideOf, imControlSurface, imOnPrimarySurface, IMSurfaceFill, surfaceFill, surface setting, IMSurfaceLook, imSurfaceLook, solid, frosted, tinted, the tint, backdrop layer, surface layer, Reduce Transparency, _accessibilityReduceTransparency, IMTheme.Frosted, embeddedFill, Frosted.tint, Frosted.secondaryText, IMBlur, frost, mist, blur radius, Gaussian blur, backdrop blur, quietChipFill, segmentThumbFill, neutralFill, press, TagInk, 4.5:1 contrast, IMSurfaceStyle, imSurfaceStyle, imFlatRowSurface, imContainerFillsRows, rowInsets, blockInsets, titleBarInsets, rowVerticalPadding, imRow, imBlock, imTitleBar, IMTheme.ActionGrid, tileHeight, IMContentBackground, imContentBackground, IMArtTone, IMTextStyle, IMArtInk, imArtSecondaryHolds, adaptive text color, typography roles, pageTitle, sectionHeader, rowTitle, Spacing, Radius, Motion, IMSemantic, severityLabel, controlForeground, imInstantSwitch, imCrossfade, Reduce Motion, resolvedOrNil, imStatusBar, IMStatusBarStyle, imStatusBarTone, status bar style, imStatusBarEdge, scroll edge effect, safeAreaBar, bar-less screen, IMPageHeader, IMSectionHeader, imHeaderTreatment, imSectionTextForeground, isHeader, sentence case]
updated: 2026-11-17
---

# Foundations

Design tokens, the signature surface look, what text sits on, the motion primitives, the status bar, and the typographic headers.

## Where things live

Under `Sources/Foundations/` unless a path says otherwise.

- `IMTheme` (the signature tokens and the static defaults of every style token), internal `IMTheme.controlForeground(enabled:role:)`, `quietChipFill`, `segmentThumbFill`, `TagInk`: `Theme.swift`
- `IMTokens` and its nested groups, the derived `rowInsets`/`blockInsets`/`titleBarInsets`, `EnvironmentValues.imTokens`, both `.imTokens(_:)` overloads (private `IMTokensTransformModifier`): `Tokens.swift`
- `IMElevation`, `.imElevation(_:)` (private `ElevationModifier`): `Elevation.swift`
- `.imHairline`, internal `.imElevatedSurface` (both forms), `.imSolidOutline`, `ElevatedSurfaceBackground`, `ElevatedSurfaceEdge`, `OutsideOf` and the `imControlSurface`/`imOnPrimarySurface` entries; private `ElevatedSurfaceModifier`, `SolidOutlineModifier`, `FrostedShadow`: `Hairline.swift`
- `IMSurfaceFill`, internal `IMSurfaceLook`, `IMSurfaceFill.look(on:reduceTransparency:)`, `EnvironmentValues.imSurfaceLook`: `SurfaceFill.swift` (no preview)
- `IMSurfaceStyle`, `.imSurfaceStyle(_:)`, internal `.imFlatRowSurface()` (private `FlatRowSurfaceModifier`) and `imContainerFillsRows`, `EdgeInsets.imRow`/`.imBlock`/`.imTitleBar`: `SurfaceStyle.swift`
- `IMContentBackground`, `IMArtTone`, `.imContentBackground(_:)`, internal `imArtSecondaryHolds`, `IMTextStyle`, internal `IMArtInk`: `ContentBackground.swift`
- `IMBlur`: `Blur.swift`
- `IMSemantic`: `Semantic.swift`
- `imInstantSwitch`, `.imCrossfade(value:)`, `IMTokens.Motion.resolved`/`resolvedOrNil`: `Motion.swift`
- `.imStatusBar(_:)`, `IMStatusBarStyle`, `.imStatusBarTone(_:)`, private `IMStatusBarModifier` and `IMStatusBarWindow`: `StatusBar.swift`. The tone they read, `IMArtTonePreferenceKey`: `Sources/DataDisplay/ArtBackdrop.swift`
- `.imStatusBarEdge()` (private `IMStatusBarEdgeModifier`): `ScrollEdge.swift`
- `IMPageHeader`: `PageHeader.swift`. `IMSectionHeader`, `IMSectionHeaderStringLabel`, `.imSectionTextForeground(_:)`, internal `IMTheme.sectionTextStyle(_:)`: `SectionHeader.swift`. Their shared `imHeaderTreatment`: `Sources/Internal/ContentHelpers.swift`
- `.imRowPadding()`, which applies `rowInsets`: `Sources/Layout/Card.swift` (`Layout.md`)
- Tests in `Tests/iOSMtrlsTests/Unit/`: `TokensTests`, `TypographyTests`, `SurfaceLookTests`, `SurfaceFillTests`, `SurfaceStateTests`, `ContentBackgroundTests`, `ArtWashTests` (contrast on frost), `ScrollEdgeTests`
- Catalog pages: `Demo/Sources/Catalog/Pages/Foundations/`. DocC articles: `Sources/iOSMtrls.docc/Theming.md`, `Motion.md`

## Two-tier token system

1. **Signature tokens: locked `IMTheme` statics** (`Theme.swift`). They are the library's look and are not themable: `Surface`, `Frosted`, `Shadow`, `Text`, `Icon`, `selectionRing`, `selectionRingWidth`, `controlOutline`, `separator`, `hairlineWidth`, the press recipe (`press`, `Press`, `neutralFill`), `quietChipFill`, `segmentThumbFill`, `TagInk`, `Overlay`, `rowVerticalPadding` and `ActionGrid.tileHeight`. `IMTheme` is a plain `enum` namespace, after the `UIFont.TextStyle` / `UIColor.systemBackground` pattern. It holds `static let`s, nested enums, and two internal `static func`s: `controlForeground` and `sectionTextStyle`.
2. **Style tokens: the overridable `IMTokens` struct** (`Tokens.swift`), which flows through the environment. It holds `semantic`, `spacing`, `radius`, `typography` and `motion`, each mirroring the `IMTheme` group of the same name, plus `surfaceFill`, the app's surface setting, which has no `IMTheme` counterpart. `IMTokens` and every group are `Sendable, Equatable`. `Semantic`, `Spacing`, `Radius`, `Typography` and `IMSurfaceFill` are also `Hashable`. `Motion` and `IMTokens` stop at `Equatable` because SwiftUI's `Animation` is only `Equatable`. Being `Equatable` lets SwiftUI see that an `.imTokens { }` transform re-ran with an unchanged result, so it skips invalidating the token readers below.

`IMTokens.standard` is the environment default and equals `IMTokens()`: every member is its matching `IMTheme` static and `surfaceFill` is `.solid`. Each sub-struct `init` defaults each field to its `IMTheme.*` static (`info: Color = IMTheme.Semantic.info`), which keeps `.standard` in step with the statics (`TokensTests`). So an app that never touches `IMTokens` gets the stock look, and the statics are valid constants to use directly.

### How components read tokens
- **Overridable values:** declare `@Environment(\.imTokens) private var tokens` and read `tokens.spacing.lg`, `tokens.radius.md`, `tokens.semantic.info`, `tokens.motion.snapSpring` and so on. Reading through the environment is what lets `.imTokens(_:)` take effect.
- **Signature values:** read the `IMTheme` static directly (`IMTheme.Surface.primary`, `IMTheme.selectionRing`, `IMTheme.hairlineWidth`, `.imElevation(...)`). By design they never go through the environment, so nothing can override them.

One component can mix both. `IMFilledButtonBody` (`Buttons.swift`) reads `tokens.radius.md`, `tokens.typography.body` and `tokens.motion.pressFade` plus the static `IMTheme.press` wash. It takes its surface from `imElevatedSurface`, which paints the static `Surface.primary` or `Frosted` colors in the look that `surfaceFill` resolves to.

### Environment plumbing (`Tokens.swift`)
- `EnvironmentValues.imTokens` is declared with `@Entry`, default `.standard`.
- `.imTokens(_ tokens: IMTokens)` installs a whole set. `.imTokens(_ transform: @escaping (inout IMTokens) -> Void)` changes a copy of the inherited set (`IMTokensTransformModifier`), so nested transforms compose and the innermost one wins: `FeedView().imTokens { $0.spacing.lg = 20 }`.
- The token set derives three insets:
  - `rowInsets`: `spacing.lg` at the sides, the fixed `IMTheme.rowVerticalPadding` (22) at top and bottom.
  - `blockInsets`: `spacing.lg` on every side.
  - `titleBarInsets`: fixed at 10 vertical × 14 horizontal, so no token override moves a bar. It pads `IMPanelTitleBar`, `IMArtPanelTitleBar` and `IMToolbar`, and is tighter than a row so a bar reads as chrome.
- The static `EdgeInsets.imRow`/`.imBlock`/`.imTitleBar` are defined *as* `IMTokens.standard.rowInsets`/`.blockInsets`/`.titleBarInsets`, so each literal lives in one place. Call sites use the static forms (`.imCard(padding: .imBlock)`). Library primitives read the environment forms (`.imRowPadding()`, `tokens.blockInsets`, `tokens.titleBarInsets`), so spacing overrides reach them. The row recipe itself (a one-line row is 64 pt, with no minimum height) is documented in `Layout.md`.

## Token values (`IMTheme`)

Roles with several variants are sub-enums. One-off values are flat statics.

- `Surface` { `primary`, `page` }: see Inverted layering.
- `Frosted` { `fill`, `embeddedFill`, `edge`, `highlight`, `secondaryText`, `tint` }: see The surface setting.
- `Text` { `primary`, `secondary` }: these are `IMTextStyle` shape styles, not `Color`s (see What text sits on).
- `Icon` { `muted` = `Color.secondary`, `disabled` = `Color.secondary.opacity(0.5)` }
- `Shadow` { `near`, `far`, `textNear`, `textFar` }: see Elevation.
- `Semantic` { `info` `.blue`, `success` `.green`, `warning` `.yellow`, `destructive` `.red` }: the defaults that seed `IMTokens.Semantic`. The flat `IMTheme.destructive`/`success`/`warning` are the same colors. Status primitives don't read these statics; they resolve through `IMSemantic` against the live token set.
- `Spacing` (4 pt grid) { xs 4, sm 8, md 12, lg 16, xl 24, xxl 32 }
- `Radius` { sm 8, md 12, lg 16 }: chips use sm, inputs md, cards, panels and sheets lg.
- `Typography` { `pageTitle` `.title.weight(.bold)`, `sectionHeader` `.callout.weight(.semibold)` (16 pt at the default size), `rowTitle` `.headline`, `body` `.body`, `caption` `.caption`, `code` `.system(.footnote, design: .monospaced)` }: every role is a system text style, so every role scales with Dynamic Type.
- `Motion` { `snapSpring` spring(response 0.32, damping 0.86), `presentSpring` (0.35, 0.85), `modalSpring` (0.42, 0.86), `overlayFade` easeInOut 0.18, `pressFade` easeOut 0.12, `selectionFade` easeInOut 0.15, `dismissThreshold` 60, `dismissThresholdCompact` 30 }
- `Press` { `surfaceOpacity` 0.85, `ghostOpacity` 0.6, `glyphOpacity` 0.5 }: how far a label dims while pressed. Filled buttons dim least, bare glyphs most.
- `Overlay` { `scrimOpacity` 0.4 }: the dark-mode scrim of the shared modal backdrop (`Overlays.md`).
- `ActionGrid` { `tileHeight` 76 }: the fixed height of every `IMActionGridButton`. It is public so a view placed around a grid row can use the real value (`Actions.md`).
- Flat statics:
  - `selectionRing`, `controlOutline`, `separator` (`Color(uiColor: .separator)`): see Hairlines.
  - `hairlineWidth` 0.5 and `selectionRingWidth` 1.5 (`hairlineWidth * 3`).
  - `press` and `neutralFill`, both `Color.primary.opacity(0.08)`. `press` is a brief overlay while a press lasts. `neutralFill` is a resting fill: the neutral tag, a remote image's placeholder, the calendar's selected day, the solid segmented track.
  - internal `quietChipFill` and `segmentThumbFill` (see The quiet washes).
  - `rowVerticalPadding` 22.

### The two blurs: `IMBlur` (`Blur.swift`)

`IMBlur` (`Sendable, Hashable, CaseIterable`) names the library's two blurs of what sits behind: pure Gaussian blurs with no tint or saturation boost, in either appearance and after any switch between them, drawn by `IMBackdropBlur` (`Overlays.md`). `radius` is the Gaussian radius in points; measured on screen, the `CAFilter` `gaussianBlur` `inputRadius` it sets acts as the Gaussian sigma in points. It is locked like the `IMTheme` statics, with no `IMTokens` counterpart (`SurfaceFillTests.testFrostIsTwentyFourAndMistTwenty` pins both radii).
- `.frost`, 24: what frosted surfaces blur the screen behind them by. The frosted look of `imElevatedSurface` (`ElevatedSurfaceBackground`, so cards and everything on them, and the sheet card), the frosted flat rows (`imFlatRowSurface`), the reorderable row list's rows, the banner's scrim, the sheet's title backing and the panel's art bar strip (`Navigation.md`).
- `.mist`, 20, lighter: the screen behind the modal overlays (`IMModalBackdrop`: the actions overlay, the spotlight, alerts and the loading overlay), a stilled picture (`.imPausedBackdrop`), and `IMBackdropBlur`'s default.

The art backdrop's blurs (`imArtBackdrop`'s `blur:`) are separate, set by how much of the picture they keep (`DataDisplay.md`).

### Per-component constants are not tokens
Values tuned for one interaction live as named `private` constants in their component files and never become tokens: `IMCardStack`'s fling geometry, `IMSkeleton`'s shimmer, the FAB's lift. This keeps a `.imTokens` override from distorting a tuned interaction. Before adding a value, ask whether an app should ever re-theme it. If not, make it a private constant.

## Inverted layering

Floating surfaces (cards, pills, circles) are *lighter* than the page in light mode and *darker* than the stock dark surfaces in dark mode. Their shadows fall on the page, so **the page color is what gets tuned, not the cards**.

- `Surface.primary` = `Color(uiColor: .systemBackground)`: pure white in light mode, pure black in dark. It is the floating surface itself, not a lifted shade of the page.
- `Surface.page`: in light mode `secondarySystemBackground` (242,242,247). In dark mode `UIColor(red: 20/255, green: 20/255, blue: 22/255)` (`#141416`). That is darker than the system's lifted dark gray (≈28,28,30), but far enough above black that black `Surface.primary` cards stand out and their shadows still show.

## Elevation: `IMElevation` and `.imElevation(_:)` (`Elevation.swift`)

Every level is two stacked `.shadow()` calls: a tight near shadow and a soft, wide far shadow. Their colors live in `IMTheme.Shadow`:
- `near` and `far` are black with an alpha that follows the appearance (private `adaptiveBlack(dark:light:)`): 0.10 and 0.08 in light mode, **0.55 and 0.45** in dark mode, because a 0.10 shadow doesn't show on the dark page.
- `textNear` is black at 0.12 and `textFar` black at 0.10, the same in both modes.

`IMElevation` (`Sendable, Hashable`), with (radius, y, color) for each layer:

| Level | near | far | Use |
|---|---|---|---|
| `.none` | (0, 0, clear) | (0, 0, clear) | keeps the fill and shape but casts no shadow: dense tile grids, card bands, the flat chips, tags and tabs. It uses zero values rather than a branch, so view identity holds when the elevation changes |
| `.low` | (4, 2, `near`) | (16, 10, `far`) | the default: cards, filled buttons, toolbar chips, action-grid tiles, the toast pill, `IMArtCard` |
| `.medium` | (6, 4, `near`) | (28, 18, `far`) | the sheet card |
| `.text` | (3, 1, `textNear`) | (10, 4, `textFar`) | keeps glyphs legible over busy backgrounds and `IMBackdropBlur`: the headers (when not on art), `IMSelectionMark` |

Use `.imElevation(_:)` instead of writing `.shadow().shadow()` by hand. Only `IMElevation` reads `IMTheme.Shadow`.

**A shape casts the shadow, never the content.** `.shadow` on a view that isn't composited shadows every element inside it. Glyphs smudge their own card, nested buttons get a double shadow, and the blur passes re-render on every content change (a press fade, a slider drag). So every surface in the package casts its shadow from an opaque shape in its background: `.background { shape.fill(IMTheme.Surface.primary).imElevation(...) }`. This holds for `imElevatedSurface` (and `FrostedShadow` under frost), the solid toast pill, and the FAB, which applies a raw `.shadow` from its private lift constants to an opaque circle. `.imElevation` shadows whatever view it is applied to. That is right for `.text` on glyphs, for a bare shape, or for a picture (`IMArtCard`), and wrong for a surface that has content.

## The elevated surface: `.imElevatedSurface` (`Hairline.swift`)

The fill, the two-layer shadow and the hairline are fused into one internal helper (through `ElevatedSurfaceModifier`). No surface re-derives the order or reads `colorScheme` itself.
- `.imElevatedSurface(_ shape:, elevation: = .low)` draws the look resolved where it sits (`\.imSurfaceLook`). Callers: `CardModifier` (and so everything built on `.imCard()`), `IMFilledButtonBody`, `IMToolbarButton` (and so the panel's back chip), and, at `elevation: .none` when the look isn't solid, the chip (`ChipSurface`) and the tag (`TagSurface`). None of them takes a fill parameter.
- `.imElevatedSurface(_:elevation:look:)` draws the `look` it is given, even under Reduce Transparency. A caller passes a frosted or tinted look only after reading `\.imSurfaceLook` itself. Callers: the toast pill (frosted wherever it is attached, `Feedback.md`) and the segmented control's track (`Selection.md`).
- Surfaces with a recipe of their own draw the internal parts `ElevatedSurfaceBackground(shape:elevation:look:)` and `ElevatedSurfaceEdge(shape:look:)` directly: the sheet card (at `.medium`, `Overlays.md`) and frosted or tinted `IMTabs` (at `.none`, `Navigation.md`).

The modifier is one chain whatever the look. It sets its content's `IMContentBackground` from the look. It puts `ElevatedSurfaceBackground` in one `.background` and `ElevatedSurfaceEdge` (which reads `colorScheme`, `imControlSurface` and `imOnPrimarySurface`) in one `.overlay`, and each switches what it draws by look. So the receiver keeps its identity and its `@State` (a form's draft, a scroll position) when the look changes, whether Reduce Transparency is toggled or the setting changes. `FlatRowSurfaceModifier`, `SolidOutlineModifier` and the tabs follow the same pattern (`SurfaceStateTests`). Anything a caller puts in its own `.background` before the helper, such as the filled buttons' press wash, sits above the fill in every look.

| Look | Content background | Background | Overlay |
|---|---|---|---|
| solid | `.surface` | `shape.fill(Surface.primary).imElevation(elevation)` | dark mode only, a `strokeBorder` at `hairlineWidth`: `controlOutline` when both `imControlSurface` and `imOnPrimarySurface` are set, otherwise `selectionRing` |
| frosted | `.frosted` | a `ZStack` of `FrostedShadow`, then `IMBackdropBlur(.frost)` clipped to `shape` (not hit-testable), then `shape.fill(Frosted.fill)` | `Frosted.edge` at `hairlineWidth`, in both modes |
| tinted | `.frosted` | a `ZStack` of `FrostedShadow`, then `shape.fill(Frosted.embeddedFill)`, with no blur of its own | `Frosted.edge`, in both modes |

**The solid look's dark-mode ring.** Light mode draws no hairline; the shadow alone separates the surface. In dark mode two internal `@Entry` flags pick the ring's color. The filled button styles and `IMToolbarButton` set `imControlSurface` around their surface, and a solid elevated `.imCard()` sets `imOnPrimarySurface` on its content. Only when both are set does the ring use `controlOutline` (`systemGray2` in dark mode, about 99,99,102; `systemGray3` in light). This keeps a black button reading as raised inside a black card. On the page or on frost, a control takes the same `selectionRing` as the cards around it, and cards always use `selectionRing`.

**`FrostedShadow`: the shadow falls outside the shape only** (frosted and tinted looks). A translucent fill can't cast a shadow, because a shadow follows its caster's alpha. A shadow drawn under the fill would also show through it, and under frost the blur would pick it up and darken. So an opaque black copy of `shape`, inset 0.5 pt, casts `.imElevation(elevation)` under a `.mask` of `OutsideOf`. `OutsideOf` is a rect that extends 100 pt past the frame (beyond `.medium`'s far shadow) with `shape` cut out, filled even-odd. The inset keeps the caster's anti-aliased edge inside the cut-out, so no dark fringe rings the surface.

## Hairlines and the selection ring

- `IMTheme.hairlineWidth` = 0.5, the one outline width.
- `IMTheme.selectionRing` differs by mode on purpose. Dark mode uses `systemGray4` (≈58,58,60, `#3A3A3C`), bright enough to outline a black card on the dark page without glowing. Light mode uses `systemGray3` (≈199,199,204), soft on white. One opacity in both modes would look harsh in one of them. It is the default color of `.imHairline` and the timeline dot's default tint.
- `IMTheme.selectionRingWidth` = 1.5: the ring of a *selected* row or tile (`IMListRow` in `selectionRing`, `IMActionGridButton` in the accent) and `IMSelectionMark`'s white ring.
- `.imHairline(_ shape:, color: = selectionRing, width: = hairlineWidth)` (public) overlays `shape.strokeBorder(color, lineWidth: width)`. `strokeBorder` draws inside the bounds, so the surface doesn't grow. Pass `color: IMTheme.separator` for a divider-toned outline (`IMAvatar`). Used by `IMAvatar`, the color swatch, the FAB, the sheet card under Reduce Transparency, and, only while solid, `IMChipGroup` and the toast pill.
- `.imSolidOutline(_ shape:)` (internal) draws `.imHairline(shape)` while the look read where it is attached is `.solid`, and nothing otherwise. It is attached outside the card, so the look it reads is the card's own. A frosted or tinted card already outlines itself with `Frosted.edge`, so a second ring would double the edge. The private `SolidOutlineModifier` keeps the ring in an overlay under an `if`, so the receiver keeps its identity. It rings `IMActionGridButton` tiles, the banner card and the alert card (`SurfaceFillTests.testTheSolidOutlineDrawsOnlyOnSolid`, `testReduceTransparencyBringsTheSolidOutlineBack`).

## The surface setting: `IMSurfaceFill` (`SurfaceFill.swift`)

`IMSurfaceFill` (`.solid` / `.frosted`; `Sendable, Hashable`) is the app's surface setting, **`IMTokens.surfaceFill`**, default `.solid`. Set it for the app or for a subtree with `.imTokens { $0.surfaceFill = .frosted }`. The innermost setting wins, so a solid demo can sit inside a frosted app, or the reverse. It is the only way to frost a surface; nothing takes a fill parameter. It reaches every elevated surface through `imElevatedSurface` or its parts: cards and everything built on them (`IMSection`, the card disclosure, `IMListCard`, `IMActionGridButton`, the spotlight's card), `IMTabs`, the filled button styles (and so `IMFormActions`) and `IMToolbarButton`. It also reaches the pieces that draw their own wash: `IMChipGroup`, tags, `IMSegmentedControl` and the flat rows. The FAB is solid in either setting, like the remote's tiles it opens (`Actions.md`).

A screen has two layers:
- The **backdrop layer** is what the screen stands on: the page, the art backdrop, a photo, a sheet's background. The setting never changes it.
- The **surface layer** is what floats on it: cards, buttons, chips, fields. The setting decides how these fill.

**The look.** The internal `IMSurfaceLook` (`.solid` / `.frosted` / `.tinted`; `Sendable, Hashable`) comes from one pure function, `IMSurfaceFill.look(on: IMContentBackground, reduceTransparency: Bool)`. Code reads it through the internal computed `EnvironmentValues.imSurfaceLook`, which is `imTokens.surfaceFill.look(on: imContentBackground, reduceTransparency: accessibilityReduceTransparency)`, so the look is resolved where it is read (`SurfaceLookTests`):

| Setting | on `.surface` (the page, an opaque surface) | on `.art(_)` | on `.frosted` |
|---|---|---|---|
| `.solid` | solid | solid | solid |
| `.frosted` | frosted | frosted | tinted |
| either, under Reduce Transparency | solid | solid | solid |

- **Solid:** opaque `Surface.primary` with the dark-mode ring.
- **Frosted:** for a surface on the backdrop layer. A pure Gaussian blur (no tint, no saturation boost) under `Frosted.fill`, the `Frosted.edge` hairline in both modes, and the shadow outside the shape only. Size, radius, padding and press feedback don't change, and a `.flat` nested card still draws nothing.
- **Tinted:** for a piece sitting on frost (a field, row, button or chip in a frosted card or on a sheet). It draws `Frosted.embeddedFill` with no blur of its own, the `Frosted.edge` hairline, and its elevation shadow outside the shape, so it reads as raised the way its solid form does. It looks like the solid surface made frosty. It tells its content that it sits on `.frosted`, so text takes the frosted colors and anything nested in it is tinted too (`SurfaceFillTests.testWhatSitsOnASurfaceTakesTheNextLook`).
- **Flat rows** (`imFlatRowSurface()`; the row contract is in `Layout.md`) take the same three looks with **no edge and no shadow**. A full-bleed rectangle has no shape to outline and sits flush against its neighbors. Solid draws `Surface.primary`, frosted draws `IMBackdropBlur(.frost)` under `Frosted.fill`, tinted draws `Frosted.embeddedFill`. `IMReorderableRowList`'s list form fills its rows the same way (`Lists.md`).

**Reduce Transparency makes every surface solid, sheets included.** It is folded into `\.imSurfaceLook` rather than into `ElevatedSurfaceModifier`, so every reader follows it:
- the surfaces drawn through `imElevatedSurface`, the flat rows, chips, tags and the segmented control;
- the pieces that branch on the look directly: the banner's scrim, `.imSolidOutline` and the toast pill.

For the chip, tag and segmented-track washes (`quietChipFill`, `neutralFill`, a tag's tint), the solid look is a light wash with no blur, so they stay translucent. The sheet card, frosted in either setting, reads `accessibilityReduceTransparency` itself (`Overlays.md`). Anything that isn't a surface keeps its blur: the backdrop layer (the art backdrop), the overlays' blurred screens (`IMModalBackdrop` under the alert, the actions overlay and the spotlight), and the panel's art bar strip.

Tests set Reduce Transparency through the underscored, writable `\._accessibilityReduceTransparency`, because the public key is read-only (which tests cover it: `Testing.md`).

### `IMTheme.Frosted`: the frosted recipe and the colors on frost

Contrast figures are measured over art at the default washes (0.7).

| Member | Value |
|---|---|
| `fill` | `systemBackground` at alpha 0.6 (light) / 0.5 (dark), a dynamic `UIColor`. At 0.6 the light frost stays light enough over near-black art that `Text.primary`, `secondaryText` and `tint` hold 4.5:1 on it and on `highlight` |
| `embeddedFill` | **the tint**. Same recipe as `fill` (0.6 / 0.5) but a separate color, so retuning it never moves `fill`. Drawn without blur, outlined with `edge`. Laid over `fill` over art, `secondaryText` holds at least 12.2:1 (worst case dark, white cover) and `tint` at least 7.76:1 (worst case light, black cover) (`ArtWashTests.testTextHoldsOnTheTintOverArt`) |
| `edge` | white at 0.6 (light) / 0.15 (dark), from private `adaptiveWhite` |
| `highlight` | white at 0.5 (light) / 0.12 (dark): a lifted row, such as the playing track |
| `secondaryText` | `#2C2C2E` (light) / `#D1D1D6` (dark): what `Text.secondary` resolves to on `.frosted` |
| `tint` | `#004A99` (light) / `#6CB0FF` (dark): links, on states and tinted glyphs on frost, where the stock accent fails contrast. Worst cases: 6.58:1 on the light fill over a black cover, 4.59:1 on the dark highlight over a white cover (`ArtWashTests.testFrostedTintHoldsOnFrostOverArt`). The library's tint role resolves to it on `.frosted`; apps use it for their own tinted text there |

### The quiet washes and the tag inks (internal `IMTheme` statics)

| Member | Value |
|---|---|
| `quietChipFill` | `Color.primary.opacity(0.16)`, twice `neutralFill`: the resting fill of an unselected chip in a solid app. It composites to `#D6D6D6` on a white card, `#CBCBCF` on the light page and `#3A3A3B` on the dark page, so the chip reads as a filled pill but stays clearly quieter than a selected chip's accent |
| `segmentThumbFill` | opaque `Surface.primary` (white) in light mode, `systemGray2` (about 99,99,102) in dark: the chosen segment of `IMSegmentedControl` in a solid app, a flat pill on its `neutralFill` track. The dark gray is close to the gray iOS gives a chosen segment in dark mode (measured 101,101,107); a black pill would sink into the dark track |
| `TagInk` { `info`, `success`, `warning`, `destructive` }, `color(_: IMSemantic)` | the label inks for `IMTag`'s charged tones, used while the role keeps its stock color (`DataDisplay.md`). Light / dark: info `#0059A5` / `#28A2FF`, success `#1C682F` / system green, warning `#725B00` / system yellow, destructive `#A62528` / `#FF696B`. In light mode each is a darker shade of the system hue. In dark mode it is the system color where that holds contrast, lifted toward white where it doesn't. Each holds 4.5:1 over its tone's wash on the solid card, the page, frost and the tint, in both modes. Worst cases are on frost over art: in light mode over a black cover, info 4.76, success 4.77, warning 4.79, destructive 4.78; in dark mode over a white cover, 4.78, 5.58, 6.72, 4.77 (`TagTests.testEveryChargedTonesLabelHoldsItsContrast`). `destructive` is also the red a destructive label gets on frost when the token is stock |

`embeddedFill`, `quietChipFill`, `segmentThumbFill` and the `TagInk` colors are defined only in `Theme.swift`, and tests compare against the constants rather than literals. Retuning one is a one-line change.

## Surface style nesting: `IMSurfaceStyle` (`SurfaceStyle.swift`)

`IMSurfaceStyle` (`.elevated` / `.flat`; `Sendable, Hashable`) travels in the public `EnvironmentValues.imSurfaceStyle` (`@Entry`, default `.elevated`) and is set with `.imSurfaceStyle(_:)`.
- `.elevated`: the surface draws its look (fill, radius, shadow, edge).
- `.flat`: the surface draws nothing and defers to its parent.

`.imCard()` sets `.flat` on its content slot, so card primitives nested inside it demote themselves. That prevents stacked shadows and double padding. The library has two readers:
- `CardModifier`.
- The internal `.imFlatRowSurface()` (private `FlatRowSurfaceModifier`) behind the self-filled flat rows. Under `.elevated`, the row paints its own full-bleed surface in its look and sets its content's `IMContentBackground` (`.surface` when solid, `.frosted` otherwise). Under `.flat`, or inside a container that fills its rows itself (the internal `imContainerFillsRows`, set by `IMReorderableRowList`'s scrolling form), it paints nothing and passes the inherited content background through. It keeps a full-rect `contentShape` either way.

Widgets (pickers, sliders, toggles, text inputs) never read it; their container supplies the surface. Use `.imSurfaceStyle(_:)` to flatten or re-lift a container primitive, or to bring a custom container into the same nesting contract.

## What text sits on: `IMContentBackground` and `IMTextStyle` (`ContentBackground.swift`)

`IMContentBackground` (`Sendable, Hashable`) has three cases: `.surface` (the page, or an opaque surface in the mode's colors), `.frosted`, and `.art(IMArtTone)`. `IMArtTone` is `.light` / `.dark`, where light art carries dark text, and `init(_ colorScheme:)` gives the mode's tone. The value travels in the public `EnvironmentValues.imContentBackground` (`@Entry`, default `.surface`). An app sets it for its own surface with `.imContentBackground(_:)`. The internal `imArtSecondaryHolds` (default `true`) says whether the nearest art's washes keep its secondary text at 4.5:1.

**Who sets it.** Outside every surface it is `.surface`, meaning the page.
- `ElevatedSurfaceModifier` sets it on its content: `.surface` when solid, `.frosted` when frosted or tinted. That covers every elevated card, filled button, toolbar chip, action-grid tile, the toast pill and the segmented track. A nested `.flat` card sets nothing.
- Surfaces that draw their own chain set it themselves:
  - `IMTabs`: `.surface` when solid, `.frosted` otherwise.
  - The sheet card: `.frosted` in either setting, so a sheet's content takes the next look (solid in a solid app, tinted in a frosted one), and `.surface` under Reduce Transparency (`Overlays.md`).
  - `imFlatRowSurface()`, while it paints.
  - `IMReorderableRowList`'s scrolling form, for each row (`Lists.md`).
  - The segmented control's solid thumb: `.surface`, for its chosen label.
- Art: the art backdrop and art rows set `.art(tone)` (their `tone:` or the mode's) together with `imArtSecondaryHolds`. The art panel bar sets `.art(tone)` (`DataDisplay.md`, `Navigation.md`).
- Two overlays stand their content on their own blurred screen, which is part of the backdrop layer wherever they are attached. `IMSpotlightLayout` sets `.art` in the mode's tone, so its card frosts in a frosted app and never tints; its tile row sets `surfaceFill = .solid`, so its tiles are solid in either setting, like the remote's. `.imActionsOverlay` sets `.surface` and `surfaceFill = .solid`, so the remote's tiles are solid in either setting (`Overlays.md`).

**`IMTextStyle`** is a public `ShapeStyle`. Its internal `Role` is `.primary`, `.secondary`, `.destructive` or `.tint`, with internal statics `IMTextStyle.destructive` and `.tint`. `IMTheme.Text.primary` and `.secondary` are `IMTextStyle` values. `resolve(in:)` reads `imContentBackground`, `imArtSecondaryHolds` and `imTokens`:

| Sits on | primary | secondary | destructive | tint |
|---|---|---|---|---|
| `.surface` | `Color.primary` | `Color.secondary` | `tokens.semantic.destructive` | `Color.accentColor` |
| `.frosted` | `Color.primary` | `Frosted.secondaryText` | `TagInk.destructive` if the token is the stock red, otherwise the app's token | `Frosted.tint` |
| `.art(.light)` | black | `#2C2C2E` (black when `imArtSecondaryHolds` is false) | `#7A1C17` | `Color.accentColor` |
| `.art(.dark)` | white | `#D1D1D6` (white when it is false) | `#FFB5B0` | `Color.accentColor` |

- On frost, the destructive `TagInk` red holds at least 5.51:1 in light mode (the fill over a black cover, where the stock red fails) and 5.39:1 in dark mode (over a white cover), both on the fill and on the tint over it (`ArtWashTests.testDestructiveHoldsOnFrostOverArt`).
- The colors on art are fixed per tone (internal `IMArtInk`), so they read in either mode. The art reds are the system red's hue, adjusted to hold 4.5:1 over the default washes.
- The library's accent-tinted text and glyphs use the tint role: `IMIconButton`'s on state, an active `IMActionGridButton`'s label, an open date pill.

Every library text site drawn in `Text.primary`/`.secondary` (row values, footers, captions, headers, button labels) follows the surface with no parameter, so apps never pass `Frosted.secondaryText` by hand. A site that needs a `Color` (a badge tint it resolves, a shadow) uses `Color.primary`. A ternary that mixes a style and a `Color` wraps both in `AnyShapeStyle`. `ContentBackgroundTests` pins the table (rendered pixels in both modes) and which surfaces set which value.

## `IMSemantic` (`Semantic.swift`)

A public `enum IMSemantic: Sendable, Hashable` with exactly the four *charged* status roles: `.info`, `.success`, `.warning`, `.destructive`. It holds the one mapping from role to color and to glyph:
- `color(_ semantic: IMTokens.Semantic) -> Color` resolves against the live token set passed in, so a subtree's re-tints reach it.
- `systemImage`: `info.circle.fill`, `checkmark.circle.fill`, `exclamationmark.triangle.fill`, `xmark.octagon.fill`. This is `IMBanner`'s leading glyph.
- internal `severityLabel: String?`: `nil` for `.info`, then "Success", "Warning", "Error". This is what VoiceOver reads for the banner glyph (`Feedback.md`).

`IMBanner.Style` is a `public typealias` of `IMSemantic`. `IMTagTint` keeps its own cases because it adds the uncharged `.neutral`, and it resolves the four charged cases through `IMSemantic`. A primitive with an extra uncharged case keeps that case on its own type.

## Control foreground: `IMTheme.controlForeground(enabled:role:)`

An internal `static func` returning `AnyShapeStyle`. It sets the label and glyph color order shared by the filled and ghost button styles, `IMToolbarButton`, `IMActionGridButton` and the `.imRow` date picker's `IMDatePickerPill`:
1. Disabled: `Icon.disabled`.
2. `.destructive` role: `IMTextStyle.destructive`, which is the `semantic.destructive` token with the reds that hold on frost and on art.
3. Otherwise: `Text.primary`.

`IMActionGridButton` checks its `active` state first and the pill its presented state, each resolving to the tint role, and then both call this function. `IMIconButton` keeps its own cascade because it needs a muted state when inactive (`Actions.md`). `TokensTests.testControlForegroundPrecedence` pins the order.

## Motion (`Motion.swift`)

The `Motion` token group is what components animate *with*. `Motion.swift` holds the **only two motion calls an app writes**, because apps never write `withAnimation` or `.transition` by hand (the motion policy, `Conventions.md`). It also holds the Reduce Motion resolvers.

- **`imInstantSwitch(_ changes: () -> Void)`** (a `@MainActor` free function) swaps a scene's root instantly, the way a tab bar does. It runs `withTransaction(\.disablesAnimations, true, changes)`, which suppresses `.imPanel`'s slide and any scene-level `.animation(_:value:)`. Put the view change and any resets that should land already settled inside the closure. Keep overlay dismissals (the menu that triggered the switch) outside, so they still fade out over the new view.
- **`.imCrossfade(value: some Hashable)`** crossfades a root or phase swap that should move, such as a wizard step or a mode change. It uses `.id(value)` with `.transition(.opacity)` in a `ZStack`, animated with `tokens.motion.overlayFade` through `resolvedOrNil`, so the swap is instant under Reduce Motion.

**Reduce Motion resolvers.** These public methods on `IMTokens.Motion` are the one place the Reduce Motion fallback is decided. A component passes its full-motion animation and never decides the fallback itself (`TokensTests`).
- `resolved(_ full:, reduceMotion:) -> Animation` returns `full`, or `overlayFade` under Reduce Motion. Used where motion should stay but get gentler: the sheet, alert, banner and toast present springs; the drag-dismiss snap-back; the disclosure toggle; the carousel, card stack and page indicator settles; the swipeable row's snap; the reorderable row list's move; the tabs' content swap; `IMSearchField`'s Cancel; `IMChipGroup`'s `selectionFade`.
- `resolvedOrNil(_ full:, reduceMotion:) -> Animation?` returns `full`, or `nil` under Reduce Motion. Used where motion should stop entirely: the tabs underline, the segmented thumb, the FAB lift and layer fade, `imCrossfade`, the paused-backdrop and `imArtBackdrop` crossfades, and the art panel bar's strip fade.

`imInstantSwitch` needs no resolver, and neither do overlays that already use `overlayFade` with `.opacity` (actions, loading).

## Status bar: `.imStatusBar(_:)` and `.imStatusBarTone(_:)` (`StatusBar.swift`)

SwiftUI has no modifier for the status-bar style. iOS 26 resolves `.default` from what lies behind the bar and doesn't always resolve it again after the appearance switches. So the library sets the icons itself with **`.imStatusBar(_ style: IMStatusBarStyle = .automatic)`**, attached once at a scene root. The demo attaches it in `DemoApp` and `CatalogRoot`.

`IMStatusBarStyle` (`Sendable, Hashable`) uses UIKit's names: `.automatic`, `.lightContent`, `.darkContent`. `.automatic` follows the tone under the bar. The private `IMStatusBarModifier` reads the tone reported up the tree (`IMArtTonePreferenceKey`) with `onPreferenceChange` into `@State`, falling back to `\.colorScheme`, and resolves through the internal `IMStatusBarStyle.resolved(reportedTone:colorScheme:)` (light icons over dark).

The art backdrop and art rows report their tone. **`.imStatusBarTone(_ tone: IMArtTone)`** declares a tone for content the library doesn't wash, such as a sharp photo under the bar. A hidden `.imKeepsPlace` root reports nothing (`Navigation.md`). A tone reported from a pushed navigation destination reaches a modifier on the scene root outside the `NavigationStack` (verified on the simulator).

**How it works** (a UIKit bridge, see `Conventions.md`):
- The modifier's `.background` holds the private zero-size `IMStatusBarWindow`, a `UIViewRepresentable` that takes no touches and is hidden from VoiceOver.
- Its `Anchor` view, on `didMoveToWindow` into a window scene, shows a second `UIWindow` on that scene. The window takes no user interaction, sets `accessibilityElementsHidden`, and has a clear root `StyleController` whose `preferredStatusBarStyle` is the resolved style. The window hides when the anchor leaves its window.
- UIKit takes the status bar from the topmost window, so the most recently shown `.imStatusBar` wins (for example, a scene presented over a root that has its own). This is observed UIKit behavior, not documented API, so re-check it on each iOS release.
- `updateUIView` passes each new style to the anchor. When the style changes, the anchor updates the controller and calls `setNeedsStatusBarAppearanceUpdate()`, so the icons follow an appearance switch in both directions.
- `ContentBackgroundTests` covers the resolution and the reporting. The window needs a real window scene, so the icons themselves are checked on the simulator.

## Status-bar scroll edge: `.imStatusBarEdge()` (`ScrollEdge.swift`)

iOS 26 draws its soft scroll-edge effect only under a bar. A screen with no top bar, which is the usual iOSMtrls screen since its `IMPageHeader` scrolls with the content, gets no effect, and content runs under the clock. **`.imStatusBarEdge()`** (public, attached to the screen's scrolling root) gives that screen the system's own effect. It applies `scrollEdgeEffectStyle(.soft, for: .top)` and adds a `safeAreaBar(edge: .top, spacing: 0)` holding one element: `Text(verbatim: " ")` in `.frame(height: 0, alignment: .bottom)`, `.clipped()`, not hit-testable, with `.accessibilityRepresentation { Color.clear.accessibilityHidden(true) }`. The demo's bar-less scene screens attach it, for example Account's Settings, Calendar's month view, Shop's home and the Social feed.
- **Why that element:** the system softens content only beneath a bar's elements. It skips a bar that draws nothing (`Color.clear`, `EmptyView`; observed on the iOS 26.5 simulator) and a zero-height shape, and a bar with any height pushes the content down. Clipped blank text draws nothing and adds no inset (`ScrollEdgeTests` pins content at the safe-area top with and without the modifier).
- **Why `.bottom` alignment:** the text hangs inside the status bar, so the effect ends at the safe-area line. Centered, the text would reach below that line and dim a page header resting 16 pt under the safe area.
- **Why the accessibility representation:** with `.accessibilityHidden(true)` on the text (with or without `.accessibilityElement(children: .ignore)`, or on a wrapping stack), `axe describe-ui` still lists a StaticText `" "` at the top of every screen. An `Image` in place of the text shows up as `circle`. The empty representation leaves only an unlabeled zero-height Group and gives the same edge. The in-process `AccessibilityTests.testStatusBarEdgeAddsNoElement` can't tell these apart. `axe` is not VoiceOver either, so a VoiceOver check on a device is the deciding test.
- **This relies on observed behavior, not documented API. Re-check it on each iOS release** by scrolling Account's Settings under the clock on the simulator. If the system stops drawing the effect, the edge disappears and the layout is unchanged. At rest nothing shows (Settings is pixel-identical with and without it), and no test renders the effect.
- **Screens with their own top bar don't use it.** Host the bar in `safeAreaBar(edge: .top, spacing: 0)` over the scroll view (an `IMToolbar` there counts as an element), and the system softens content under the bar and the status bar together. `.imPanelChrome` and `.imArtPanelChrome` host their title bar this way, so a panel destination never adds the modifier (`Navigation.md`). `.imSheet(…, title:)` hosts its title the same way and backs it with the card's frost (`Overlays.md`).

## Typography roles: `IMTokens.Typography`

Six `Font` roles (`Sendable, Hashable`), each defaulting to its `IMTheme.Typography` static. Fonts are style tokens but text **colors are not**: colors stay the locked `IMTheme.Text`, so an override changes a site's font and leaves its color alone. Every library site that renders a role reads it from `@Environment(\.imTokens)`. The string labels (`IMListRowStringLabel`, `IMTimelineLabel`, `IMSliderDecorationView`, `IMActionGridButtonStringLabel`) do their own read. So `.imTokens { $0.typography.<role> = … }` reaches each site (`TypographyTests`):

| Role | Read by |
|---|---|
| `pageTitle` | `IMPageHeader` (through `imHeaderTreatment`) |
| `sectionHeader` | `IMSectionHeader` (through `imHeaderTreatment`), and through it `IMFieldLabel`, `IMSection`'s header, the spotlight's title and the catalog sidebar's headers |
| `rowTitle` | the `IMListRowStringLabel` title, the `IMRowLabeledContentStyle` label, `imPickerRowLabel()` (stepper, toggle, color, menu and date pickers), `IMPickerOptions` option rows, the `IMSlider` label, the `IMCardDisclosureGroupStyle` header, the `IMTimelineLabel` title, the banner title, the `IMBarProgressViewStyle` label, the sheet title (`IMSheetTitleBar`) |
| `body` | the `IMRowLabeledContentStyle` value; the filled (`.imPrimary` semibold, `.imSecondary` regular) and `.imGhost` (medium) labels as `body.weight(…)`; the `IMDatePickerPill` text (`body.monospacedDigit()` on the time pill) |
| `caption` | list-row and timeline subtitles, the banner message, the `IMCardButton` label, the `IMActionGridButtonStringLabel` title, `IMTagStringLabel`, the `IMChipGroup` chip and `IMSegmentedControl` segment labels (`caption.weight(.semibold)`), the `IMSpinnerProgressViewStyle` label, the `IMSliderDecorationView` text (`caption.monospacedDigit()`) |
| `code` | no library site |

Sites that add emphasis apply it on top of the role (`caption.weight(.semibold)`), so an override keeps the emphasis. These sites are deliberately **not** routed through a role:
- Text inputs. The UIKit-bridged fields use `UIFont.preferredFont(forTextStyle: .body)`, and `IMTextEditor`'s SwiftUI `.body` matches them.
- Bar and dialog titles: the `IMToolbar` title, `IMPanelTitleBar` and the `IMAlert` title stay `.headline`. They aren't rows, unlike the sheet title.
- `.subheadline`, `.footnote`, `.caption2` and `.title3` sites, which have no role.
- Glyph sizing: chevrons, swipe-action and selection-mark symbols, `.system(size:)` icons.

## Page and section headers

Both headers apply the shared internal `imHeaderTreatment(_ role: KeyPath<IMTokens.Typography, Font>, foreground: AnyShapeStyle)` (`Sources/Internal/ContentHelpers.swift`; private `IMHeaderTreatment`, which reads `\.imTokens`). The treatment applies, in order:
- `.font(tokens.typography[keyPath: role])` and the given foreground;
- a legibility shadow: `.imElevation(.text)`, or on `.art` the art-text shadows in the art's tone (private `IMHeaderLegibility`, through `imArtTextShadow(_:)`, `DataDisplay.md`);
- a leading `frame(maxWidth: .infinity)`;
- `.accessibilityAddTraits(.isHeader)`, so both headers appear in VoiceOver's headings rotor. `IMFieldLabel` removes the trait (`Inputs.md`).

Both headers are generic over `Content` and apply the treatment in the generic body, so custom content gets it too.

- **`IMSectionHeader`** (`SectionHeader.swift`) is the group label, kept legible over `IMBackdropBlur`. It uses `\.sectionHeader` (semibold `.callout`, 16 pt at the default size) in `Text.secondary`, in **sentence case**.
  - The `nonisolated` string init builds `IMSectionHeaderStringLabel`, which shows the title exactly as written (no uppercasing, no letter spacing) and sets `.textCase(nil)` so a `Form` or `List` section header doesn't re-case it.
  - `.imSectionTextForeground(_:)` takes any `ShapeStyle` and stores it in the public `\.imSectionTextForeground` (an `AnyShapeStyle?`, `nil` by default). It restyles the section headers and `IMSection` footers in a subtree; pass `IMTheme.Text.primary` where they sit directly on a sharp picture. The internal `IMTheme.sectionTextStyle(_:)` picks the override or falls back to `Text.secondary`.
- **`IMPageHeader`** (`PageHeader.swift`) is the large screen title. It uses `\.pageTitle` (`.title.weight(.bold)`) in `Text.primary`.
  - The `nonisolated` `where Content == Text` string init (`IMPageHeader("Library")`) shows the title as written, because page titles are headings, not labels.
  - The demo's scene screens title themselves with it, while catalog component pages use `.navigationTitle`. The catalog Page Header page's Loaded demo shows the top of a reading-list screen on a `.fill` band: the header with a trailing count, over flat rows.

## See also
- `Conventions.md`: `IM`/`im` prefixing, style-protocol idioms, UIKit bridges, and the motion policy behind `Motion.swift`.
