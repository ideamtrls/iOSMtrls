---
scope: Cross-cutting public-API, naming & authoring conventions for every iOSMtrls component — read before adding or changing ANY public API
globs:
  - Sources/**
keywords: [hit area, 44 pt, imMinimumHitArea, IMMinimumHitShape, contentShape, Large Content Viewer, accessibilityShowsLargeContentViewer, IM prefix, im prefix, public init ordering, systemImage, accessibilityLabel, autofocus, onSubmit, onCancel, onBack, ViewBuilder slot, string convenience init, StringLabel norm, caller-constructed label, IMTimelineLabel, EmptyView convenience, _disfavoredOverload, lone trailing closure, IMTextFieldAutofocus, ButtonStyle, ToggleStyle, DisclosureGroupStyle, DatePickerStyle, ProgressViewStyle, LabeledContentStyle, PickerStyle, IMGlyphPressStyle, wrapper view, shadowing SwiftUI, UIKit escape hatch, UIViewRepresentable, IMUITextFieldRepresentable, IMUITextFieldConfig, BackdropBlur, IMModalBackdrop, Swift 6.2, StrictConcurrency, Sendable, action payload, MainActor closure, IMSemantic, iOS 26, pre-release, naming conventions, visual-only, quiet defaults, enforcement doctrine, IMDiscardGuardKey, motion policy, withAnimation, Reduce Motion, resolved, resolvedOrNil]
updated: 2026-11-02
---

# Conventions

The cross-cutting rules every public API in `Sources/**` must follow — naming, init shape, style mechanism. This file is an intentional overlay over all source; component-specific memory files layer on top.

## Project-wide facts (apply to EVERY task)

- Swift tools/language mode **6.2**, `.swiftLanguageMode(.v6)`, `.enableExperimentalFeature("StrictConcurrency")`. Min platform **iOS 26** (`.iOS(.v26)`). Verified in `Package.swift`. New public types that cross actor boundaries (enums used as config, `*.Item` payloads) carry `Sendable` — e.g. `IMIconButtonSize: Sendable`, `IMTagTint: Sendable`, `IMSemantic: Sendable`, `IMTokens: Sendable`.
- **Public view and style initializers are `nonisolated`, like SwiftUI's, wherever every stored property they assign is `Sendable`** (the `ButtonStyle`/`ToggleStyle`/etc. styles, leaf views like `IMAvatar`/`IMBadge`/`IMDivider`, and `where Label == Text` / `*StringLabel` string conveniences such as `IMTag(_:)`); an init that stores a closure or a generic value (`@ViewBuilder` content, `Binding<Value>`, `[Item]`) stays main-actor-isolated, because a `@MainActor` struct's non-`Sendable` stored properties can only be initialized on the main actor — so build those from `@MainActor` code (a nonisolated free `@ViewBuilder` helper that constructs one must itself be marked `@MainActor`).
- **Package is PRE-RELEASE.** Breaking parameter reorders are explicitly allowed — fix the param order to match the rules below rather than appending new params to preserve source compat. (`IMIconButton` places `accessibilityLabel` after its config, per this rule.)
- `Package.swift` sets `path: "Sources"`, so the import is `iOSMtrls`. Component files end with `#Preview` (light + dark) blocks; only non-component helper/token/scaffold files carry none (`Theme.swift`, `SurfaceStyle.swift`, `SurfaceFill.swift`, `Semantic.swift`, `Motion.swift`, `ScrollEdge.swift`, `FlowLayout.swift`, `Focus.swift`, `TextFieldBridge.swift`, `PickerRow.swift`, `Dismissal.swift`, `ModalBackdrop.swift`, `IndexClamp.swift`, `HitArea.swift`, `PresentationContext.swift`, `HorizontalPanGesture.swift`).

## Action-payload Sendable stance (the canonical shape)

An action-payload type — a value struct that carries a closure run from a tap — is a `Sendable` struct whose closure is **`@MainActor`-isolated**: the payload crosses actor boundaries as data, and because the handler only ever fires from the component's own button/gesture (already on the main actor) the closure can touch view state directly with no hop. The three that follow this exactly: **`IMAlert.Action`**, **`IMSwipeAction`**, **`IMEmptyStateAction`** (spelled `IMEmptyState.Action` via a nested typealias) — each `public struct … : Sendable` with a stored `action: @MainActor () -> Void` (the closure is named `action` on all three, mirroring `Button(_:action:)`) (or `@MainActor @escaping` in its init). This is the default stance for any new tap-run payload; do not mark such a struct non-`Sendable`. (Plain view-primitive `action: () -> Void` params that never leave the main actor and aren't stored on a `Sendable` payload stay unannotated — the stance is specifically for the stored-closure payload structs.)

## The IM / im prefix rule

**Everything iOSMtrls exposes carries a IM/im mark.** No bare public symbol.

- Public **types** get uppercase `IM`: `IMTheme`, `IMTokens`, `IMCardButton`, `IMIconButton`, `IMTag`, `IMSegmentedControl`, `IMTextField`, `IMElevation`, etc. This includes supporting public types: enums (`IMIconButtonSize`, `IMTagTint`), nested types stay un-re-prefixed when already inside a `IM` type (`IMSegmentedControl.Option`, `IMBadge.Content`), and helper label views (`IMCardButtonStringLabel`, `IMTagStringLabel`). A supporting enum for a *generic* type sits top-level with the full prefix (`IMTagTint`) — Swift can't name a nested type of a generic without spelling the type arguments — with a nested `typealias` (`IMTag.Tint`) restoring the short spelling.
- Public **extensions on SwiftUI types** use lowercase `.im`: view modifiers (`.imCard()`, `.imBanner(item:)`, `.imSheet(...)`, `.imElevation(_:)`, `.imHairline(...)`, `.imTokens(_:)`, `.imSurfaceStyle(_:)`) and style accessors (`.imPrimary`, `.imSecondary`, `.imGhost`, `.imCard` on `DisclosureGroupStyle`, `.imRow` on `ToggleStyle`/`DatePickerStyle`/`LabeledContentStyle`, `.imSpinner`, `.imBar`). Environment keys too: `EnvironmentValues.imTokens`. (Internal helpers like `imInputRow()` follow the same `im` casing but are not public API.)
- **Filenames stay concept-only**, no prefix: `IconButton.swift` holds `IMIconButton`, `Tag.swift` holds `IMTag`, `Tokens.swift` holds `IMTokens`. The type is prefixed; the file is not.
- Why: avoids future collision with SwiftUI namespace additions, and lights up "this came from iOSMtrls" at every call site.

## Public-init parameter ordering (5 rules)

Every `public init` follows this order. Verified against `IMIconButton`, `IMCardButton`, `IMTag`, `IMSegmentedControl`, `IMTextField`.

1. **Primary content/value first, in visual order.** `systemImage:` before the label/text (icon renders left of string). Picker string label before the `selection:` binding (mirrors `Picker`). Text inputs put the `text:` binding *first*, then `placeholder:`, both ahead of config — consistent across `IMTextField`, `IMSearchField`, `IMSecureField`, `IMTextEditor`. `IMTag` convenience leads with the unlabeled `_ text: String`.
2. **Configuration next** — sizes, ranges, roles, bools, tints. Required before optional-with-default where possible (`IMTag` convenience: `systemImage` optional, then `tint` defaulted; `IMSegmentedControl`: required `selection` + `options`).
3. **`accessibilityLabel` is the LAST non-closure param.** It is metadata, not content. `IMIconButton` and `IMCardButton` both place it after all config, immediately before the action.
4. **Closures last.** Callbacks (`action`, `onSubmit`, `onCancel`, `onBack`) after config; `@ViewBuilder` slots after the callbacks so the main builder is the trailing closure. A lone `action:` on a button goes last so it is the trailing closure when there's no builder. `IMCardButton`'s designated init: `accessibilityLabel, action:, @ViewBuilder label:` — action before the builder.
5. **Naming.** `systemImage` for SF Symbols (never `icon`/`glyph`); `label` for string labels; `autofocus` (not `autoFocus`/`shouldAutofocus`); callbacks `onX` (`onSubmit`, `onCancel`, `onBack`).

`IMIconButton`'s designated init shows the order the five rules produce:
```swift
public init(
    systemImage: String,                          // content first (rule 1)
    size: IMIconButtonSize = .medium,             // config (rule 2)
    active: Bool = true,
    badge: IMBadge.Content? = nil,
    badgeTint: Color = IMTheme.Text.primary,
    accessibilityLabel: String,                   // last non-closure (rule 3)
    action: @escaping () -> Void                  // closure last (rule 4)
)
```

## Content slots with string conveniences (the Button/Label pattern)

Components that render a string or SF Symbol are **generic over a `Label: View`**. The designated `public init` takes `@ViewBuilder` content; the string form is a **constrained-extension convenience** (`extension IMTag where Label == IMTagStringLabel`). The component's fixed visual treatment (font, color, shape) is applied in the generic `body` over whatever the slot produces — custom content stays on-system.

- `IMTag<Label>`: designated `init(tint:@ViewBuilder label:)`; convenience `init(_ text:systemImage:tint:)` on `where Label == IMTagStringLabel`. The fixed capsule + tint fill + foreground apply to the slot.
- `IMCardButton<Label>`: designated `init(accessibilityLabel:action:@ViewBuilder label:)`; convenience `init(systemImage:label:accessibilityLabel:action:)` on `where Label == IMCardButtonStringLabel`. Fixed caption-font / muted-foreground / press-dim apply in the body.
- A named public `*StringLabel` type exists only when the string layout is composite (icon + text: `IMTagStringLabel`, `IMCardButtonStringLabel`, `IMActionGridButtonStringLabel`, `IMSectionHeaderStringLabel`, `IMListRowStringLabel`) — it lets the convenience's constraint name the label without leaking the generic argument into call sites. When the string form is a bare `Text`, the constraint names `Text` directly (`IMPageHeader where Content == Text`, `IMChipGroup where Label == Text`, `IMMenuPicker where Label == Text`). Slot generic-parameter names vary (`Label`, `Content`).
- **`*StringLabel` visibility norm: public type, internal members, NO public init.** The struct is `public` *only* so the constrained-extension convenience can name it in its `where` clause; its stored properties and its init are **internal** and the only public member is `body` (the `View` requirement). Callers therefore can't construct one directly — the string convenience is the sole path — so the helper type is a naming device, not an API surface. (The deliberate exceptions are caller-constructed values, not constraint-naming shims, so they carry a public init and `public` stored props: `IMRemoteImageFallback`, and `IMTimelineLabel` — the timeline's standard title/subtitle label, which the `IMTimelineRow(title:subtitle:…)` convenience names in its constraint and custom entry content builds directly, e.g. inside a `Button`.)
- Applies to: `IMTag`, `IMSectionHeader`, `IMPageHeader`, `IMCardButton`, `IMActionGridButton`, tab labels, chip labels, `IMListRow` titles, `IMToolbar` titles, slider decorations.

## EmptyView convenience inits for optional slots

Where a generic `@ViewBuilder` slot is optional (`.imPanelChrome`'s trailing accessory, `IMListRow.trailing`, `IMEmptyState`'s `actions` — `where Actions == EmptyView`), provide a second init/overload that defaults it — so callers don't type `trailing: { EmptyView() }`.

**A lone unlabeled trailing closure means the trailing slot.** When a type has both a leading-only and a trailing-only `EmptyView` convenience with otherwise identical shapes (`IMListRow(title:…)`, `IMToolbar(title:)` / `IMToolbar()`), a single trailing closure would match both and fail as ambiguous. Mark the **leading-only** form `@_disfavoredOverload`, so the unlabeled closure lands in **trailing** — the accessory edge, like `LabeledContent` — and the leading slot is always spelled `leading:` (the disfavored form still wins when it is the only match). Pin each call shape with a type-assertion test (`TrailingClosureSlotTests`).

## Visual-only primitives + quiet defaults

- **Visual only.** Interaction (taps, swipes, selection) is the caller's job — keeps primitives composable with `List`/`Form`. `IMListRow` is non-tappable; `IMSegmentedControl` only writes a binding. Don't bake tap handling into a surface primitive.
- **Quiet defaults.** Anything attention-grabbing is opt-in or state-driven: the text fields' `autofocus` defaults `.off` (`IMTextFieldAutofocus`, shared by `IMTextField`/`IMSecureField`/`IMSearchField`; `IMTextEditor`'s is a `Bool` defaulting `false`); banners/sheets/overlays appear only when a binding flips. No surprise keyboards. A primitive sits still until the user acts.
- **Screen-level presentation.** `.imBanner(item:)`, `.imSheet(...)`, `.imToast(item:)`, `.imAlert(item:)`, `.imLoadingOverlay(...)`, `.imActionsOverlay(...)` overlay whatever view they attach to — document "attach to your scene-root view" on every such API.

## Enforcement doctrine — make the opinions hard to violate

The package doesn't just *state* its rules, it *enforces* them: a design rule lives at the **highest rung of this ladder it can reach** (weakest → strongest), so a caller falls into the correct behavior instead of having to remember it.

1. **Prose** — a `///` doc comment (weakest; documentation, not enforcement).
2. **Quiet defaults** — the safe value is the default (`autofocus: .off`, overlays present only on a binding flip).
3. **Conveniences & containers** — a purpose-built type *encodes* a rule so call sites can't drift: `IMFormActions` (the paired form-commit row), `IMCardActionRow` (the card action-row arrangement + 2pt inset), `IMActionGrid` (the bottom-anchored menu layout), `IMFieldLabel` (micro-label aligned to the row recipe's side inset, so it sits over an input's first character), `.imRowPadding()` (the one row recipe every row-like primitive applies). Using the container is easier than re-deriving the rule.
4. **Type-level — invalid states don't compile.** `IMActionGridRow` takes *exactly* two, three, or four positional tiles via distinct constrained inits (no one-tile init, no variadic/array path), so a menu row with the wrong tile count is a compile error, not a runtime look-wrong. Constrained string-convenience inits (`where Label == Text`) are the same idea.
5. **Runtime coordination via preference (child → parent).** State that must stay coherent across independently-attached modifiers flows through the view tree rather than caller bookkeeping — and it flows UP where attach order must not matter: `IMOverlayActivePreferenceKey` (`PresentationContext.swift`) is reported by every overlay presentation modifier (sheet, banner, toast, alert, actions overlay, loading overlay — each ORs into the subtree's value via `transformPreference` so stacked reports compose) and consumed by the `.imFloatingActions` hub, which fades its FAB out of the overlay's way no matter where in the scene the overlay was attached. No scene hand-tracks "is an overlay up." The second signal is `IMDiscardGuardKey` (internal, `Sheet.swift`): `.imDiscardGuard(_:)` inside a sheet's content ORs its `hasChanges` in the same way, and the sheet presenter reads it on its card's content and resets it there, so the sheet asks "Discard Changes?" before a gesture closes it and the signal never reaches an enclosing sheet (`Overlays.md`). No caller wires its draft state to the sheet's dismissal.
6. **Withholding primitives (strongest).** Where the package must own the choreography, the raw view is `internal`/`private` and the **modifier is the only public entry**: the shared internal `IMModalBackdrop` scaffold that every modal overlay renders under its content, the alert/sheet/toast/banner/loading card views, and `IMPanelTitleBar` are all non-public — you present through `.imActionsOverlay` / `.imAlert` / `.imPanelChrome` etc., which keeps present/dismiss motion and the overlay-preference report inside the package. (`.imActionsOverlay` has no raw view of its own at all — its modifier composes `IMModalBackdrop` directly.) `IMFloatingActionButton` is public but visual-only; the `.imFloatingActions` hub owns its coordination.

## Motion policy — apps never hand-roll animation

Motion is package-owned the way spacing and color are. **Apps do not call `withAnimation` / `.animation` / `.transition` / `withTransaction` for structural view changes.** Motion exists at exactly two levels:

1. **Native containers first.** A navigation push (`.imPanel` is a styled native push), a `.sheet`, a `Picker` — so the transition, the interactive finger-tracking, and Reduce Motion all come free from the system and the package writes zero animation code.
2. **Package-owned motion second.** Every package component that animates owns the decision and is Reduce-Motion–aware.

The **only** app-facing motion primitives are `imInstantSwitch { }` (instant tab-bar-style root swap — wraps `withTransaction(\.disablesAnimations, true)`) and `.imCrossfade(value:)` (Reduce-Motion–aware keyed crossfade), both in `Sources/Foundations/Motion.swift` (see `Foundations.md`). If an app needs motion the package doesn't cover, **that is a package gap to fill**, not a reason to hand-roll.

All package motion honors `\.accessibilityReduceMotion`: `.move(edge:)` presentation transitions collapse to `.opacity`, springs soften to a gentle ease (or to no animation), shimmer renders static — while **drag tracking stays 1:1** (direct manipulation is exempt per Apple guidance). The spring-soften step is itself enforced structurally: the collapse lives in **one place**, the two resolvers `IMTokens.Motion.resolved(_:reduceMotion:)` (soften to `overlayFade`) and `resolvedOrNil(_:reduceMotion:)` (drop to `nil`), and every animating primitive routes its full-motion spring through one of them rather than re-writing `reduceMotion ? … : …` at each site. Adding a resolver is the enforcement rung for RM: a new animating primitive can't quietly forget the collapse if it reaches for `resolved`/`resolvedOrNil` instead of a bare spring (see `Foundations.md`). The demo-side check is a one-line grep over `Demo/Sources` for `withAnimation` / `.animation(` / `.transition(` / `withTransaction(`, excluding the sanctioned `TimelineView(.animation…)` schedule — documented in `Build.md`; the repo intentionally carries no script tooling.

## Style mechanism: idiomatic protocols vs wrapper views

Pick the mechanism by whether SwiftUI's `*Style` protocol is **publicly conformable**:

- **Conform to the SwiftUI `*Style` protocol** where it's public: `ButtonStyle` (`IMPrimaryButtonStyle`/`imPrimary`, `imSecondary`, `imGhost`), `ToggleStyle` (`.imRow`), `DisclosureGroupStyle` (`.imCard`), `DatePickerStyle` (`.imRow`), `ProgressViewStyle` (`.imSpinner`/`.imBar`), `LabeledContentStyle` (`.imRow`). Expose a static accessor on a constrained protocol extension following Apple's `.bordered` pattern — `extension ButtonStyle where Self == IMPrimaryButtonStyle { public static var imPrimary: ... }`.
- **Build a wrapper `View`** where the `*Style` protocol is NOT publicly conformable: `PickerStyle` can't be conformed, so `IMSegmentedControl` and `IMMenuPicker` are plain generic-over-`Hashable` `View`s (`IMSegmentedControl` wraps `Picker` with `.segmented` style; `IMMenuPicker` wraps a system `Menu`).
- The internal press-feedback `ButtonStyle` `IMGlyphPressStyle` (in `Buttons.swift`) stays non-public so callers reach for the concrete primitive, not a loose style. It is the single glyph press-dim shared by `IMIconButton` and `IMCardButton` (one style, both bare-glyph buttons).

## Hit areas — every tappable control takes taps across at least 44 × 44 pt

Apple's HIG minimum is a package rule. Where a control **draws** smaller than 44 pt on either axis, its hit area extends invisibly to 44 × 44 pt, centered on it, **without moving a pixel or changing layout**. The one mechanism is the internal **`.imMinimumHitArea()`** (`Sources/Internal/HitArea.swift`): `contentShape(.interaction, IMMinimumHitShape())`, a `Shape` whose path is the view's bounds grown on each axis shorter than 44 pt (axes already ≥ 44 keep the bounds). It goes on a button's label in place of `.contentShape(Rectangle())`. A SwiftUI `Button` (plain, custom, or automatic style) hit-tests that path past its own frame; the accessibility frame of a plain/custom-style button follows it too (44 × 44 in `axe describe-ui`).
- Applied to: `IMIconButton` (`.small` draws 32 pt), `IMCardButton` (icon-only "•••" draws ~13 × 3 pt; counts ~16 pt tall), `IMToolbarButton` (`.regular` 36 pt, also the panel back chip), the ghost button style (~38 pt tall), `IMInputClearButton`, `IMSecureField`'s eye button, `IMSearchField`'s Cancel, the card disclosure header (its row padding sits outside the button), `IMChipGroup` chips (~28 pt tall; the extension reaches into the gap between rows), the `.imRow` date picker's pills (36 pt capsules, 4 pt apart side by side; `Inputs.md`), and `IMTabs` cells (44 pt as drawn; the shape keeps them there under a smaller `spacing.md`).
- **A `Menu` ignores a content shape past its frame** — its label takes taps only within its laid-out bounds — so `IMMenuPicker` moves its row padding (`imPickerRow()`) *inside* the menu label and the whole padded row (≥ 44 pt) opens the menu; layout and pixels are unchanged.
- Not applied: native controls keep the system's hit areas (`Toggle` switch, `Slider`, `Stepper`, `ColorPicker` swatch, segmented control); controls already ≥ 44 × 44 (filled buttons, action-grid tiles, the FAB, calendar day cells, swipe-tray actions, alert/empty-state buttons, banner/toast/backdrop taps, whole-row field focus).
- Overlapping extensions are fine as long as each glyph's center stays inside its own control: hit testing gives the overlap to the later sibling. Verified in the Demo with `axe tap`: the Social post card's "•••" opens the post menu from 16 pt below its glyph, and share/••• centers each reach their own button.

## Large Content Viewer — controls that don't grow with text size

A control whose content stays a fixed size at large text shows the **Large Content Viewer** on long press at accessibility sizes: `.accessibilityShowsLargeContentViewer { Label(accessibilityLabel, systemImage: systemImage) }` where the visible content is icon-only. Carried by `IMIconButton` and `IMToolbarButton` (fixed point-size glyphs) and `IMCardButton` (Dynamic Type capped at `.xxxLarge`, `Actions.md`): its string convenience shows `Label(count ?? accessibilityLabel, systemImage:)`, a custom label the parameterless `.accessibilityShowsLargeContentViewer()`.

## Mirroring stock SwiftUI names is OK

Components that stand in for stock controls reuse the SwiftUI concept name behind the prefix — `IMTextField`, `IMTextEditor`, `IMSecureField`, `IMSlider`, `IMStepper`, `IMDivider` — in concept-named files (`TextField.swift`, `Slider.swift`, …). No bare `TextField`/`Slider` public symbols or typealiases exist, so nothing actually collides with SwiftUI and `iOSMtrls.` qualification is never required at call sites. Types with no SwiftUI counterpart (`IMTag`) only carry the prefix.

## UIKit escape hatches

Drop to UIKit only where SwiftUI lacks a public override. Two cases: `IMBackdropBlur` (real `UIVisualEffectView` for un-neutered blur) and the text-input bridge (`UIViewRepresentable` over `UITextField` to pin the caret at position 0 — SwiftUI's `TextField` parks it at the end with no override). Default to SwiftUI; fall through only when the platform forces it. There is **one** internal representable, `IMUITextFieldRepresentable`, backing all three UIKit-bridged fields (`IMTextField`, `IMSecureField`, `IMSearchField`); per-field behavior is data, not a subclass — an `IMUITextFieldConfig` value carries the knobs (`keyboard`, `autocapitalization`, `autocorrection`, `returnKey`, `isSecure`, `textContentType`, `resignOnReturn`). So the secure field's re-pin-on-toggle, the search field's focus tracking + resign-on-return, and the plain field's keep-the-keyboard-up-on-return all live as config on the one bridge, not as duplicated representables (both `IMUITextFieldRepresentable` and `IMUITextFieldConfig` in `TextFieldBridge.swift`, internal).

## See also

- `Foundations.md` — the `IMTheme`/`IMTokens` token layer these conventions reference.
