---
scope: Cross-cutting public-API, naming, init-order, concurrency, motion, hit-area & authoring conventions for every iOSMtrls component — read before adding or changing ANY public API
globs: [Package.swift, Sources/Actions/Buttons.swift, Sources/Feedback/EmptyState.swift, Sources/Foundations/Motion.swift, Sources/Internal/Dismissal.swift, Sources/Internal/HitArea.swift, Sources/Internal/HorizontalPanGesture.swift, Sources/Internal/ModalBackdrop.swift, Sources/Internal/PresentationContext.swift, Sources/Internal/TextFieldBridge.swift, Sources/Layout/Card.swift, Sources/Lists/ReorderableCardList.swift, Sources/Lists/SwipeableRow.swift, Sources/Navigation/PanelSwipeBack.swift, Sources/Overlays/Alert.swift, Sources/Overlays/BackdropBlur.swift, Sources/Overlays/Sheet.swift, Tests/iOSMtrlsTests/Unit/TrailingClosureSlotTests.swift]
keywords: [IMSystemColorPicker, UIColorPickerViewController, hit area, 44 pt, imMinimumHitArea, IMMinimumHitShape, contentShape, Large Content Viewer, accessibilityShowsLargeContentViewer, IM prefix, im prefix, public init ordering, systemImage, accessibilityLabel, autofocus, onSubmit, onCancel, ViewBuilder slot, string convenience init, StringLabel norm, IMSliderDecorationView, IMEmptyStateActionButton, caller-constructed label, IMTimelineLabel, generic parameter shadowing, EmptyView convenience, _disfavoredOverload, lone trailing closure, IMTextFieldAutofocus, ButtonStyle, ToggleStyle, DisclosureGroupStyle, DatePickerStyle, ProgressViewStyle, LabeledContentStyle, PickerStyle, IMGlyphPressStyle, wrapper view, shadowing SwiftUI, UIKit escape hatch, UIViewRepresentable, UIGestureRecognizerRepresentable, IMUITextFieldRepresentable, IMUITextFieldConfig, IMHorizontalPanGesture, IMReorderableCardList, IMBackdropBlur, IMModalBackdrop, Swift 6.2, StrictConcurrency, nonisolated init, Sendable, action payload, MainActor closure, IMSemantic, iOS 26, pre-release, naming conventions, visual-only, quiet defaults, control conventions, flat widgets, enforcement doctrine, IMOverlayActivePreferenceKey, IMDiscardGuardKey, motion policy, withAnimation, Reduce Motion, resolved, resolvedOrNil, imPresentationEdge, Preview, PreviewContent]
updated: 2026-11-14
---

# Conventions

The cross-cutting rules every public API in `Sources/` follows: naming, init shape, style mechanism, concurrency, motion, and hit areas. They hold across all of `Sources/`, so auditing this file means reading all of it; `globs` lists only the files that embody them, and component digest files layer on top.

## Where things live

- Package settings (language mode, platform, target path): `Package.swift`
- Hit-area mechanism: `Sources/Internal/HitArea.swift`, `.imMinimumHitArea()`, `IMMinimumHitShape`
- Reduce-Motion resolvers and app-facing motion primitives: `Sources/Foundations/Motion.swift`, `IMTokens.Motion.resolved(_:reduceMotion:)`, `resolvedOrNil(_:reduceMotion:)`, `imInstantSwitch`, `.imCrossfade(value:)`
- Edge transition that collapses under Reduce Motion: `Sources/Internal/Dismissal.swift`, `AnyTransition.imPresentationEdge(_:reduceMotion:fade:)`
- Overlay-to-FAB signal: `Sources/Internal/PresentationContext.swift`, `IMOverlayActivePreferenceKey` (public, despite the directory)
- Discard-guard signal: `Sources/Overlays/Sheet.swift`, `IMDiscardGuardKey`, `.imDiscardGuard(_:)`
- Modal scaffold: `Sources/Internal/ModalBackdrop.swift`, `IMModalBackdrop`, `IMModalDismissMode`
- Row recipe: `Sources/Layout/Card.swift`, `.imRowPadding()`
- Action payloads: `IMAlert.Action` in `Sources/Overlays/Alert.swift`, `IMSwipeAction` in `Sources/Lists/SwipeableRow.swift`, `IMEmptyStateAction` in `Sources/Feedback/EmptyState.swift`
- Glyph press style: `Sources/Actions/Buttons.swift`, `IMGlyphPressStyle`
- UIKit bridges: `Sources/Internal/TextFieldBridge.swift`, `Sources/Overlays/BackdropBlur.swift`, `Sources/Internal/HorizontalPanGesture.swift`, `Sources/Lists/ReorderableCardList.swift`, `Sources/Navigation/PanelSwipeBack.swift`
- Slot-overload tests: `Tests/iOSMtrlsTests/Unit/TrailingClosureSlotTests.swift`

## Project-wide facts (apply to EVERY task)

- `swift-tools-version: 6.2`, Swift 6 language mode (`.swiftLanguageMode(.v6)`), `.enableExperimentalFeature("StrictConcurrency")`. Min platform **iOS 26** (`.iOS(.v26)`), never lowered, with no `#available`/`@available` checks or older-release fallbacks. New public types that cross actor boundaries (enums used as config, `*.Item` payloads) carry `Sendable` — e.g. `IMIconButtonSize: Sendable`, `IMTagTint: Sendable`, `IMSemantic: Sendable`, `IMTokens: Sendable`; one generic over a caller's value conforms conditionally (`IMSegmentedControl.Option: Sendable where Value: Sendable`).
- **Public view and style initializers that assign `Sendable` stored properties directly are `nonisolated`, like SwiftUI's**: the `ButtonStyle`/`ToggleStyle`/etc. styles; leaf views like `IMAvatar`/`IMBadge`/`IMDivider`/`IMFieldLabel`/`IMTimelineLabel`; views whose binding has a concrete `Sendable` value (`IMColorPicker`, `IMTextEditor`); and the string conveniences that assign directly (`IMTag(_:)`, `IMSectionHeader(_:)`, `IMPageHeader(_:)`, `IMStepper(_:value:in:step:)`). An init that stores a closure or a generic value (`@ViewBuilder` content, `Binding<Value>`, `[Item]`) stays main-actor-isolated, because a `@MainActor` struct's non-`Sendable` stored properties can only be initialized on the main actor — so build those from `@MainActor` code (a nonisolated free `@ViewBuilder` helper that constructs one must itself be marked `@MainActor`). A convenience that delegates to such an init stays isolated too, even when its own arguments are all `Sendable`: `IMToolbar(title:)`, `IMListRow(title:)`, `IMSlider(value:in:)`, `IMEmptyState(_:systemImage:description:)`, `IMRemoteImage(url:)`, and the `where Label == Text` forms of `IMChipGroup` and `IMMenuPicker`.
- **Package is PRE-RELEASE.** Breaking parameter reorders are explicitly allowed — fix the param order to match the rules below rather than appending new params to preserve source compat.
- The one library target is named `iOSMtrls` with `path: "Sources"`, so the import is `iOSMtrls`. It has no dependencies; `swift-snapshot-testing` is test-only. Component files end with `#Preview` (light + dark) blocks over an internal `*PreviewContent` struct. Only these helper/token/scaffold files carry none: `Theme.swift`, `SurfaceStyle.swift`, `SurfaceFill.swift`, `Semantic.swift`, `Motion.swift`, `ScrollEdge.swift`, `FlowLayout.swift`, `Focus.swift`, `TextFieldBridge.swift`, `ContentBackground.swift`, `StatusBar.swift`, `PickerRow.swift`, `Dismissal.swift`, `ModalBackdrop.swift`, `IndexClamp.swift`, `HitArea.swift`, `PresentationContext.swift`, `HorizontalPanGesture.swift`, `PanelSwipeBack.swift`, `ContentHelpers.swift`, `ImagePipeline.swift`, `KeepsPlace.swift`.

## Action-payload Sendable stance (the canonical shape)

An action-payload type — a value struct that carries a closure run from a tap — is a `Sendable` struct whose closure is **`@MainActor`-isolated**: the payload crosses actor boundaries as data, and because the handler only ever fires from the component's own button/gesture (already on the main actor) the closure can touch view state directly with no hop. The three that follow this exactly: **`IMAlert.Action`**, **`IMSwipeAction`**, **`IMEmptyStateAction`** (spelled `IMEmptyState.Action` via a nested typealias) — each `public struct … : Sendable` with a stored `action: @MainActor () -> Void` (the closure is named `action` on all three, mirroring `Button(_:action:)`) (or `@MainActor @escaping` in its init). This is the default stance for any new tap-run payload; do not mark such a struct non-`Sendable`. (Plain view-primitive `action: () -> Void` params that never leave the main actor and aren't stored on a `Sendable` payload stay unannotated — the stance is specifically for the stored-closure payload structs.)

## The IM / im prefix rule

**Everything iOSMtrls exposes carries a IM/im mark.** No bare public symbol.

- Public **types** get uppercase `IM`: `IMTheme`, `IMTokens`, `IMCardButton`, `IMIconButton`, `IMTag`, `IMSegmentedControl`, `IMTextField`, `IMElevation`, etc. This includes supporting public types: enums (`IMIconButtonSize`, `IMTagTint`), nested types stay un-re-prefixed when already inside a `IM` type (`IMSegmentedControl.Option`, `IMBadge.Content`), and helper label views (`IMCardButtonStringLabel`, `IMTagStringLabel`). A supporting type for a *generic* type sits top-level with the full prefix — Swift can't name a nested type of a generic without spelling the type arguments — with a nested `typealias` restoring the short spelling: `IMTagTint`/`IMTag.Tint`, `IMSliderDecoration`/`IMSlider.Decoration`, `IMCardStackSwipeDirection`/`IMCardStack.SwipeDirection`, `IMEmptyStateAction`/`IMEmptyState.Action`, `IMActionGridMetrics`/`IMActionGrid.Metrics`. `IMSection.Style` is the one enum nested in a generic: call sites only ever spell `.card`/`.flat`/`.rows`.
- Public **extensions on SwiftUI types** use lowercase `.im`: view modifiers (`.imCard()`, `.imBanner(item:)`, `.imSheet(...)`, `.imElevation(_:)`, `.imHairline(...)`, `.imTokens(_:)`, `.imSurfaceStyle(_:)`), style accessors (`.imPrimary`, `.imSecondary`, `.imGhost`, `.imCard` on `DisclosureGroupStyle`, `.imRow` on `ToggleStyle`/`DatePickerStyle`/`LabeledContentStyle`, `.imSpinner`, `.imBar`), and `EdgeInsets` constants (`.imRow`, `.imBlock`, `.imTitleBar`). Environment keys too: `EnvironmentValues.imTokens`, `imSurfaceStyle`. (Internal helpers like `imInputRow()` follow the same `im` casing but are not public API.)
- **Filenames stay concept-only**, no prefix: `IconButton.swift` holds `IMIconButton`, `Tag.swift` holds `IMTag`, `Tokens.swift` holds `IMTokens`. The type is prefixed; the file is not.
- Why: avoids future collision with SwiftUI namespace additions, and lights up "this came from iOSMtrls" at every call site.

## Public-init parameter ordering (5 rules)

Every `public init` follows this order.

1. **Primary content/value first, in visual order.** `systemImage:` before the label/text (icon renders left of string). Picker string label before the `selection:` binding (mirrors `Picker`). Text inputs put the `text:` binding *first*, then `placeholder:`, both ahead of config — consistent across `IMTextField`, `IMSearchField`, `IMSecureField`, `IMTextEditor`. Inits shaped like SwiftUI's `Label(_:systemImage:)` lead with the title instead: `IMTag(_:systemImage:tint:)`, `IMEmptyState(_:systemImage:description:)`, `IMSwipeAction(_:systemImage:role:tint:action:)`, `IMEmptyState.Action(title:systemImage:action:)`.
2. **Configuration next** — sizes, ranges, roles, bools, tints. Required before optional-with-default where possible (`IMTag` convenience: `systemImage` optional, then `tint` defaulted; `IMSegmentedControl`: required `selection` + `options`).
3. **`accessibilityLabel` is the LAST non-closure param.** It is metadata, not content. `IMIconButton` and `IMCardButton` both place it after all config, immediately before the action.
4. **Closures last.** Callbacks (`action`, `onSubmit`, `onCancel`, `onSwipe`) after config; `@ViewBuilder` slots after the callbacks so the main builder is the trailing closure. A lone `action:` on a button goes last so it is the trailing closure when there's no builder. `IMCardButton`'s designated init: `accessibilityLabel, action:, @ViewBuilder label:` — action before the builder. `IMTab`'s custom-label init is the one reversal, `id:content:label:`, the `NavigationLink { } label: { }` shape.
5. **Naming.** `systemImage` for SF Symbols (never `icon`/`glyph`, apart from the `IMSliderDecoration.icon(_)` case); `label` for a control's or option's string (`IMCardButton`, `IMAlert.Action`, `IMTab`, `IMSegmentedControl.Option`), `title` for the heading of a row, tile, section, toolbar, or alert (`IMListRow`, `IMActionGridButton`, `IMSection`, `IMToolbar`, `IMAlert.Item`); `autofocus` (not `autoFocus`/`shouldAutofocus`); callbacks `onX` (`onSubmit`, `onCancel`, `onSwipe`, `onTap`, `onLongPress`; `IMSlider`'s `onEditingChanged` keeps `SwiftUI.Slider`'s name).

`IMIconButton`'s designated init shows the order the five rules produce:
```swift
public init(
    systemImage: String,                          // content first (rule 1)
    size: IMIconButtonSize = .medium,             // config (rule 2)
    active: Bool = true,
    isOn: Bool? = nil,
    badge: IMBadge.Content? = nil,
    badgeTint: Color = .primary,
    accessibilityLabel: String,                   // last non-closure (rule 3)
    action: @escaping () -> Void                  // closure last (rule 4)
)
```

## Content slots with string conveniences (the Button/Label pattern)

Components with a customizable content slot are **generic over a `Label: View`**. The designated `public init` takes `@ViewBuilder` content; the string form is a **constrained-extension convenience** (`extension IMTag where Label == IMTagStringLabel`). The component's fixed visual treatment (font, color, shape) is applied in the generic `body` over whatever the slot produces — custom content stays on-system.

- `IMTag<Label>`: designated `init(tint:@ViewBuilder label:)`; convenience `init(_ text:systemImage:tint:)` on `where Label == IMTagStringLabel`. The fixed capsule + tint fill + foreground apply to the slot.
- `IMCardButton<Label>`: designated `init(active:activeTint:accessibilityLabel:action:@ViewBuilder label:)`; convenience `init(systemImage:label:active:activeTint:accessibilityLabel:action:)` on `where Label == IMCardButtonStringLabel`. Fixed caption-font / muted-foreground / press-dim apply in the body.
- A named public `*StringLabel` type exists only when the string form is more than a bare `Text` (icon + text: `IMTagStringLabel`, `IMCardButtonStringLabel`, `IMActionGridButtonStringLabel`; title + subtitle: `IMListRowStringLabel`; `Text` + `.textCase(nil)`: `IMSectionHeaderStringLabel`) — it lets the convenience's constraint name the label without leaking the generic argument into call sites. When the string form is a bare `Text`, the constraint names `Text` directly (`IMPageHeader where Content == Text`, `IMChipGroup where Label == Text`, `IMMenuPicker where Label == Text`, `IMStepper where Label == Text`, `IMToolbar where Center == Text`). Slot generic-parameter names vary (`Label`, `Content`, `Center`).
- **`*StringLabel` visibility norm: public type, internal members, NO public init.** The struct is `public` *only* so the constrained-extension convenience can name it in its `where` clause; its stored properties and its init are **internal** and the only public member is `body` (the `View` requirement). Callers therefore can't construct one directly — the string convenience is the sole path — so the helper type is a naming device, not an API surface. `IMSliderDecorationView` and `IMEmptyStateActionButton` are the same shape under other names. (The deliberate exceptions are caller-constructed values, not constraint-naming shims, so they carry a public init: `IMRemoteImageFallback` and `IMTimelineLabel`, with `public` stored props — the latter the timeline's standard title/subtitle label, which the `IMTimelineRow(title:subtitle:…)` convenience names in its constraint and custom entry content builds directly, e.g. inside a `Button` — and `IMTimelineDot`, whose tint stays private.)
- Applies to: `IMTag`, `IMSectionHeader`, `IMPageHeader`, `IMCardButton`, `IMActionGridButton`, `IMStepper`, `IMMenuPicker`, chip labels, `IMListRow` titles, `IMToolbar` titles, slider decorations. `IMTab` offers the same two forms through generic inits instead of a type parameter, boxing its label and content in `AnyView`, because a builder's tabs are heterogeneous.
- Controls with fixed content take plain values and stay non-generic: `IMIconButton`, `IMToolbarButton`, `IMFloatingActionButton` (glyph), `IMColorPicker`, `IMFieldLabel`, `IMSegmentedControl`'s options (string).
- A slot's generic name shadows the SwiftUI type inside that type: `IMMenuPicker` writes `SwiftUI.Label` for its checkmark, and a `ViewModifier` nested in a type generic over `Content` writes `body(content: Self.Content)` (`IMCarousel`, `IMCardStack`).

## EmptyView convenience inits for optional slots

Where a generic `@ViewBuilder` slot is optional (`.imPanelChrome`'s trailing accessory, `IMListRow.trailing`, `IMEmptyState`'s `actions` — `where Actions == EmptyView`), provide a second init/overload that defaults it — so callers don't type `trailing: { EmptyView() }`.

**A lone unlabeled trailing closure means the trailing slot.** When a type has both a leading-only and a trailing-only `EmptyView` convenience with otherwise identical shapes (`IMListRow(title:…)`, `IMToolbar(title:)` / `IMToolbar()`, `IMSlider(value:in:)`), a single trailing closure would match both and fail as ambiguous. Mark the **leading-only** form `@_disfavoredOverload`, so the unlabeled closure lands in **trailing** — the accessory edge, like `LabeledContent` — and the leading slot is always spelled `leading:` (the disfavored form still wins when it is the only match). Pin each call shape with a type-assertion test (`TrailingClosureSlotTests`, which covers `IMListRow`, `IMToolbar`, `IMSlider`, and `IMReorderableRowList`'s lone content closure). `IMListRow`'s custom-`content` pair carries no disfavored form, so an unlabeled first closure there is ambiguous: spell the slot's label.

## Visual-only primitives + quiet defaults

- **Visual only.** Interaction (taps, swipes, selection) is the caller's job — keeps primitives composable with `List`/`Form`. `IMListRow` is non-tappable; `IMSegmentedControl` only writes a binding. Don't bake tap handling into a surface primitive. The exceptions are primitives whose whole job is the interaction: `IMSwipeableRow`, `IMCarousel`, and `IMCardStack` own their drags, `IMChipGroup` its tap-to-toggle.
- **Quiet defaults.** Anything attention-grabbing is opt-in or state-driven: the text fields' `autofocus` defaults `.off` (`IMTextFieldAutofocus`, shared by `IMTextField`/`IMSecureField`/`IMSearchField`; `IMTextEditor`'s is a `Bool` defaulting `false`); banners/sheets/overlays appear only when a binding flips. A primitive sits still until the user acts.
- **Screen-level presentation.** `.imBanner(item:)`, `.imSheet(...)`, `.imToast(item:)`, `.imAlert(item:)`, `.imLoadingOverlay(...)`, `.imActionsOverlay(...)`, `.imSpotlight(item:)` overlay whatever view they attach to — document "attach to your scene-root view" on every such API.

## Control conventions (Actions, Inputs, Selection)

- Pull tokens from `@Environment(\.imTokens)`; surface fill `IMTheme.Surface.primary`, page `Surface.page`, text `IMTheme.Text.primary/.secondary` (shape styles that resolve from what the text sits on — `Foundations.md`; never pass a surface-specific text color by hand), icon `IMTheme.Icon.muted/.disabled`, destructive `tokens.semantic.destructive` (overridable, defaults to `IMTheme.destructive`). Rows pad with the row recipe (`.imRowPadding()`, `Layout.md`).
- Controls are **widgets with one flat rendering** — the container supplies the surface. Text inputs and picker/slider/stepper rows do NOT read `\.imSurfaceStyle` and never draw a surface fill, shadow, or shaped contentShape on their own. Place them inside `.imCard()` for the elevated treatment, or on `.background(IMTheme.Surface.primary)` for the flat strip the catalog shows edge to edge. `.imSurfaceStyle(_:)` is only for card surfaces, not for widget rows.

## Enforcement doctrine — make the opinions hard to violate

The package doesn't just *state* its rules, it *enforces* them: a design rule lives at the **highest rung of this ladder it can reach** (weakest → strongest), so a caller falls into the correct behavior instead of having to remember it.

1. **Prose** — a `///` doc comment (weakest; documentation, not enforcement).
2. **Quiet defaults** — the safe value is the default (`autofocus: .off`, overlays present only on a binding flip).
3. **Conveniences & containers** — a purpose-built type *encodes* a rule so call sites can't drift: `IMFormActions` (the paired form-commit row), `IMCardActionRow` (the card action row's `spacing.xl` `HStack` + 2pt top inset; callers still place the leading and trailing clusters around a `Spacer()`), `IMActionGrid` (the bottom-anchored menu layout), `IMFieldLabel` (micro-label aligned to the row recipe's side inset, so it sits over an input's first character), `.imRowPadding()` (the one row recipe every row-like primitive applies). Using the container is easier than re-deriving the rule.
4. **Type-level — invalid states don't compile.** `IMActionGridRow` takes *exactly* two, three, or four positional tiles via distinct constrained inits (no one-tile init, no variadic/array path), so a menu row with the wrong tile count is a compile error, not a runtime look-wrong. Constrained string-convenience inits (`where Label == Text`) are the same idea, as are the one-value enums that make a meaningless combination unwritable: `IMSliderDecoration` (a side is an icon or text, never both), `IMTextFieldAutofocus` (no "caret at start without focus").
5. **Runtime coordination via preference (child → parent).** State that must stay coherent across independently-attached modifiers flows through the view tree rather than caller bookkeeping — and it flows UP where attach order must not matter: every overlay modifier reports `IMOverlayActivePreferenceKey` and the `.imFloatingActions` hub fades its FAB out of the way, so no scene hand-tracks "is an overlay up"; `.imDiscardGuard(_:)` reports `IMDiscardGuardKey` to its sheet, so no caller wires its draft state to the sheet's dismissal (both mechanisms in `Overlays.md`). `.imTimelineFirstLine(_:)` has the same shape: a private key its row reads and resets, so the declaration stops at the nearest row.
6. **Withholding primitives (strongest).** Where the package must own the choreography, the raw view is `internal`/`private` and the **modifier is the only public entry**: the shared internal `IMModalBackdrop` scaffold that the alert, loading, and actions overlays render under their content (the sheet doesn't blur and uses its own catcher), the alert/toast/banner card views, the sheet's card, `IMSpotlightLayout` (the spotlight's layout, shared with the picker spotlight), and `IMPanelTitleBar` are all non-public — you present through `.imActionsOverlay` / `.imAlert` / `.imSpotlight` / `.imPickerSpotlight` / `.imPanelChrome` etc., which keeps present/dismiss motion and the overlay-preference report inside the package. (`.imActionsOverlay` and `.imLoadingOverlay` have no raw view of their own at all — each modifier composes `IMModalBackdrop` directly.) `IMFloatingActionButton` is public but only draws and drags; the `.imFloatingActions` hub owns its coordination.

## Motion policy — apps never hand-roll animation

Motion is package-owned the way spacing and color are. **Apps do not call `withAnimation` / `.animation` / `.transition` / `withTransaction` for structural view changes.** Motion exists at exactly two levels:

1. **Native containers first.** A navigation push (`.imPanel` is a styled native push), a `.sheet`, a `Picker` — so the transition, the interactive finger-tracking, and Reduce Motion all come free from the system and the package writes zero animation code.
2. **Package-owned motion second.** Every package component that animates owns the decision and is Reduce-Motion–aware.

The **only** app-facing motion primitives are `imInstantSwitch { }` (instant tab-bar-style root swap — wraps `withTransaction(\.disablesAnimations, true)`) and `.imCrossfade(value:)` (Reduce-Motion–aware keyed crossfade), both in `Sources/Foundations/Motion.swift` (see `Foundations.md`). The `crossfading:` forms of `.imPausedBackdrop` and `.imArtBackdrop` own their substrate dissolve the same way. If an app needs motion the package doesn't cover, **that is a package gap to fill**, not a reason to hand-roll.

All package motion honors `\.accessibilityReduceMotion`: `.move(edge:)` presentation transitions collapse to `.opacity`, springs soften to a gentle ease (or to no animation), shimmer renders static — while **drag tracking stays 1:1** (direct manipulation is exempt per Apple guidance). The spring-soften step is enforced structurally: a new animating primitive routes its full-motion spring through the resolvers `IMTokens.Motion.resolved` / `resolvedOrNil`, the one place the collapse lives (`Foundations.md`), rather than re-writing `reduceMotion ? … : …` at its site. `overlayFade` and `pressFade` are already gentle eases and go unresolved. The demo-side check is the motion-policy grep in `Build.md`.

## Style mechanism: idiomatic protocols vs wrapper views

Pick the mechanism by whether SwiftUI's `*Style` protocol is **publicly conformable**:

- **Conform to the SwiftUI `*Style` protocol** where it's public: `ButtonStyle` (`IMPrimaryButtonStyle`/`imPrimary`, `imSecondary`, `imGhost`), `ToggleStyle` (`.imRow`), `DisclosureGroupStyle` (`.imCard`), `DatePickerStyle` (`.imRow`), `ProgressViewStyle` (`.imSpinner`/`.imBar`), `LabeledContentStyle` (`.imRow`). Expose a static accessor on a constrained protocol extension following Apple's `.bordered` pattern — `extension ButtonStyle where Self == IMPrimaryButtonStyle { public static var imPrimary: ... }`.
- **Build a wrapper `View`** where the `*Style` protocol is NOT publicly conformable: `PickerStyle` can't be conformed, so `IMSegmentedControl` and `IMMenuPicker` are plain generic-over-`Hashable` `View`s (`IMSegmentedControl` wraps `Picker` with `.segmented` style; `IMMenuPicker` is a row button that opens its options in the spotlight, `Overlays.md`). `IMColorPicker` is a wrapper for the same reason (no conformable `ColorPickerStyle`), its row opening Apple's picker in the spotlight; `IMSlider` and `IMStepper` wrap the stock controls the same way.
- The internal press-feedback `ButtonStyle` `IMGlyphPressStyle` (in `Buttons.swift`) stays non-public so callers reach for the concrete primitive, not a loose style. It is the single glyph press-dim shared by `IMIconButton` and `IMCardButton` (one style, both bare-glyph buttons).

## Hit areas — every tappable control takes taps across at least 44 × 44 pt

Apple's HIG minimum is a package rule. Where a control **draws** smaller than 44 pt on either axis, its hit area extends invisibly to 44 × 44 pt, centered on it, **without moving a pixel or changing layout**. The one mechanism is the internal **`.imMinimumHitArea()`** (`Sources/Internal/HitArea.swift`): `contentShape(.interaction, IMMinimumHitShape())`, a `Shape` whose path is the view's bounds grown on each axis shorter than 44 pt (axes already ≥ 44 keep the bounds). It goes on a button's label in place of `.contentShape(Rectangle())`. A SwiftUI `Button` (plain, custom, or automatic style) hit-tests that path past its own frame; the accessibility frame of a plain/custom-style button follows it too (44 × 44 in `axe describe-ui`).
- Applied to: `IMIconButton` (`.small` draws 32 pt), `IMCardButton` (icon-only "•••" draws ~13 × 3 pt; counts ~16 pt tall), `IMToolbarButton` (`.regular` 36 pt, also the panel back chip), the ghost button style (~38 pt tall), `IMInputClearButton`, `IMSecureField`'s eye button, `IMSearchField`'s Cancel, the card disclosure header (its row padding sits outside the button), `IMChipGroup` chips (~28 pt tall; the extension reaches into the gap between rows), the `.imRow` date picker's pills (36 pt capsules, 4 pt apart side by side; `Inputs.md`), and `IMTabs` cells (44 pt as drawn; the shape keeps them there under a smaller `spacing.md`).
- **Picker rows are the button.** `IMMenuPicker` and `IMColorPicker` carry their row padding (`imPickerRow()`) *inside* their button's label with `contentShape(Rectangle())`, so the whole padded row (≥ 44 pt) opens the spotlight; the swatch itself needs no extension.
- Not applied: native controls keep the system's hit areas (`Toggle` switch, `Slider`, `Stepper`, segmented control); controls already ≥ 44 × 44 (`IMReorderableRowList`'s page-form grip, a 44 pt strip the row's height, `Lists.md`; filled buttons, action-grid tiles, the FAB, calendar day cells, swipe-tray actions, alert/empty-state buttons, banner/backdrop taps, whole-row field focus). The toast's tap-to-dismiss is the one tappable surface under the minimum: its pill's constants come to about 40 pt tall at the default text size (`.subheadline` plus 10 pt above and below), with no extension.
- Overlapping extensions are fine as long as each glyph's center stays inside its own control: hit testing gives the overlap to the later sibling. Verified in the Demo with `axe tap`: the Social post card's "•••" opens the post menu from 16 pt below its glyph.

## Large Content Viewer — controls that don't grow with text size

A control whose content stays a fixed size at large text shows the **Large Content Viewer** on long press at accessibility sizes: `.accessibilityShowsLargeContentViewer { Label(accessibilityLabel, systemImage: systemImage) }` where the visible content is icon-only. Carried by `IMIconButton` and `IMToolbarButton` (fixed point-size glyphs; `IMIconButton`'s fixed-size text form shows its `Text(label)`) and `IMCardButton` (Dynamic Type capped at `.xxxLarge`, `Actions.md`): its string convenience shows `Label(label ?? accessibilityLabel, systemImage:)`, a custom label the parameterless `.accessibilityShowsLargeContentViewer()`. Two controls with fixed or capped content carry no viewer, because the viewer opens on a long press and both already use one: `IMFloatingActionButton` (fixed `plus` glyph; a hold lifts it) and `IMCalendar`'s day cells (capped at `.xxLarge`; a hold is `onLongPress` when set).

## Mirroring stock SwiftUI names is OK

Components that stand in for stock controls reuse the SwiftUI concept name behind the prefix — `IMTextField`, `IMTextEditor`, `IMSecureField`, `IMSlider`, `IMStepper`, `IMDivider` — in concept-named files (`TextField.swift`, `Slider.swift`, …). No bare `TextField`/`Slider` public symbols or typealiases exist, so nothing actually collides with SwiftUI and `iOSMtrls.` qualification is never required at call sites. Types with no SwiftUI counterpart (`IMTag`) only carry the prefix.

## UIKit escape hatches

Drop to UIKit only where SwiftUI lacks a public override. Seven bridges:

- `IMBackdropBlur`: a real `UIVisualEffectView` with its filter stack swapped for a single Gaussian `CAFilter`, for blur with no vibrancy tint.
- The text-input bridge: `UIViewRepresentable` over `UITextField` to pin the caret at position 0 — SwiftUI's `TextField` parks it at the end with no override.
- `IMHorizontalPanGesture` (internal): `UIGestureRecognizerRepresentable` over `UIPanGestureRecognizer`, behind `IMCarousel`, `IMCardStack`, and `IMSwipeableRow`, because a `DragGesture` inside a vertical `ScrollView` claims the touch, so a vertical swipe starting on it would never scroll.
- `IMReorderableCardList` (public): `UIViewRepresentable` over `UICollectionView`, so cards reorder without shifting sideways the way `List` rows do in edit mode.
- `IMSystemColorPicker` (private, behind `IMColorPicker`): `UIViewControllerRepresentable` over `UIColorPickerViewController`, embedded on the spotlight's card — SwiftUI's `ColorPicker` only opens Apple's picker in its own sheet.
- `IMPanelSwipeBack` (internal, behind both panel chromes): a `UIViewControllerRepresentable` whose controller stands in as the navigation controller's pop gestures' delegate while a panel is the top of its stack, because the chromes hide the navigation bar, which turns the system's swipe back away, and SwiftUI can't hide the bar and keep the swipe (`Navigation.md`).
- `IMStatusBarWindow` (private, behind `.imStatusBar`): a `UIViewRepresentable` anchor that shows a clear, untouchable second window whose controller answers the status bar style, because SwiftUI has no status-bar style modifier and UIKit takes the style from the topmost window (`Foundations.md`).

The text bridge is **one** internal representable, `IMUITextFieldRepresentable`, backing all three UIKit-bridged fields (`IMTextField`, `IMSecureField`, `IMSearchField`); per-field behavior is data on an internal `IMUITextFieldConfig`, not a duplicated representable (`Inputs.md`).

## See also

- `Foundations.md` — the `IMTheme`/`IMTokens` token layer these conventions reference.
