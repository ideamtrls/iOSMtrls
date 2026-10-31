---
scope: Static layout frames — Card, Section, Disclosure, and Divider; the always-present chrome a screen is composed from
globs:
  - Sources/Layout/**
keywords: [imCard, imRowPadding, imCardCornerRadius, NamedCoordinateSpace.imCard, containerShape, row recipe, row rhythm, rowVerticalPadding, RowPaddingModifier, RowPaddingTests, accessibility sizes, isAccessibilitySize, dynamicTypeSize, stacked trailing content, IMPickerRowStack, imElevatedSurface, IMSection, IMCardDisclosureGroupStyle, IMDivider, IMSurfaceStyle, imSurfaceStyle, elevated, flat, nested surfaces, hairline]
updated: 2026-10-31
---

# Layout

Static frames a screen lives *inside* — "I sit here." Always-present chrome composed inline into layouts: `Card.swift`, `Section.swift`, `Disclosure.swift`, `Divider.swift` in `Sources/Layout/`. Transient layers that appear when state says so are in `Overlays.md` and `Feedback.md`; panels and toolbars are in `Navigation.md`.

## `.imCard()` — the base surface treatment

`Card.swift`. The one-line modifier every other surface composes on: a continuous-corner `RoundedRectangle` **background fill** in `IMTheme.Surface.primary` (there is no content clip — full-bleed children can overflow the rounded corners), and the elevated treatment applied through the shared internal `.imElevatedSurface(shape, elevation:)` helper — the fill casting the two-layer drop shadow via `.imElevation(_:)` (default `.low`) from the shape, never from the content, plus a **dark-mode-only** hairline; the fused recipe (color, width, placement, dark-mode conditionality) lives in `Foundations.md`. Radius defaults to `tokens.radius.lg`. Pass `padding:` to inset content; omit if the caller already pads.

Key behavior — it honors and *demotes* `\.imSurfaceStyle`:
- `.elevated` (default at a screen root): draws fill + dark-mode hairline + shadow + applies `padding`.
- `.flat` (set when nested inside another card): draws **nothing** — no fill, no hairline, no shadow — and **skips `padding`** entirely. Content rides directly on the parent surface; the parent's interior padding is the only inset.
- **An elevated card tells its content its shape.** It sets the internal `EnvironmentValues.imCardCornerRadius` (`@Entry`, `nil` outside any card) on its content and names its padded bounds with the internal `NamedCoordinateSpace.imCard` (`"iOSMtrls.imCard"`, a computed static — `NamedCoordinateSpace` isn't `Sendable`). A child that paints to the card's edge reads both to round exactly the corners it shares with the card — today the `IMSwipeableRow` action tray (`Lists.md`). A `.flat` nested card sets neither, so its content measures against the outer card it actually sits on. Deliberately not `.containerShape(_:)`: on iOS 26 a container shape also turns every plain `.background(_:)` touching the card's edges into a rounded fill, which would reshape callers' content.
- The card always sets `.flat` on *its own content slot* (`content.environment(\.imSurfaceStyle, .flat)`), so any nested card primitive demotes in turn. This is what prevents double-padding and stacked shadows when surfaces sit inside surfaces. Widgets (pickers, sliders, toggles, text inputs) do NOT read `\.imSurfaceStyle` — they are flat by nature and never paint a fill.
- **Self-filled flat rows honor the same contract.** `IMListRow`, the `.imRow` `LabeledContent` style, the `.imBar` `ProgressView` style, and `IMSection`'s `.flat` block paint their full-bleed `Surface.primary` fill only under `.elevated` (standing on the page) and skip it under `.flat` (inside a card) — since the card never clips its content, a square row fill would otherwise cover its rounded corners (`IMListRow(title:).imCard()` keeps round corners). One internal helper owns it: `imFlatRowSurface()` (`Sources/Foundations/SurfaceStyle.swift`) — the conditional fill (`Color.clear` when flat, so identity is stable) plus a full-rect `contentShape`, so the whole row stays hit-testable for caller taps and `.plain` button labels in both modes. Selection rings and separators are unaffected.

`IMSection`, `IMAlert`'s card, `IMCardDisclosureGroupStyle`, `IMBanner`'s card, and several style conformances all build on `.imCard()`.

## `.imRowPadding()` — the one row recipe, public

`Card.swift`, beside `.imCard()`. **Every row-like thing in iOSMtrls uses this one recipe**: `frame(maxWidth: .infinity, alignment: .leading)` → `padding(tokens.rowInsets)` — `spacing.lg` (16) at the sides, `IMTheme.rowVerticalPadding` (22, fixed, not token-driven) above and below. **The rule: a row is its tallest content plus 22 above and below; no fixed or minimum height.** 22 is the space a 64 pt row leaves around one line of `typography.rowTitle` text, so a one-line text row is 64 pt; a `typography.caption` subtitle under the title (2 pt apart), a switch, a stepper, or a segmented control makes the row taller by its own height — controls get the same 22, they don't center inside a text-height row. Environment-aware (reads `\.imTokens`), draws no surface. The private `RowPaddingModifier` is the **one definition**; everything delegates to it: `IMListRow`, the `.imRow` `LabeledContent` style, the `.imBar` progress row, `IMListCard`'s default padding (`Lists.md`, `Feedback.md`), the text inputs via `imInputRow()` and the picker-row widgets via `imPickerRow()` (`Inputs.md`), the card disclosure header, and `IMFilledButtonBody` (`Actions.md`). `IMTextEditor` and `IMFieldLabel` are not rows but align to its side inset (`spacing.lg`). Canonical use: `Text("…").imRowPadding().imCard()` (bare card, no `padding:`), or `.imRowPadding().background(IMTheme.Surface.primary)` for a flat row; stack several with `IMDivider(inset: IMTheme.Spacing.lg)` between. Unlike `.imCard(padding:)`, it still applies inside a nested (flat) card — it is the row's own inset, not the card's. Prefer it over `.imCard(padding: .imRow)` (same insets, but skipped inside a nested card and no full-width frame). `RowPaddingTests` checks 22 above and below the text of a custom row (64 pt for one headline line), one- and two-line `IMListRow`s, an `.imRow` `LabeledContent`, a menu picker, and an `IMTextField` (hosted in an off-screen window — its UIKit bridge doesn't lay out under `ImageRenderer`); that stepper and toggle rows are taller than a text row; text at 16 pt; and that a `spacing.lg` override moves the sides but not the 22.

**At accessibility text sizes rows stack their trailing content under their text.** The trigger is `@Environment(\.dynamicTypeSize)` `.isAccessibilitySize` (AX1–AX5, the switch iOS uses); below it nothing changes. The row moves its trailing *content* under its text, aligned to the text column's leading edge — indented past a leading icon, not under it. Small fixed-size controls stay at the trailing edge (the chevron, a switch, a color swatch), and the leading slot keeps its place and its vertical centering. Text under text (a value string under a label) sits at the row's 2 pt title/subtitle spacing (`listRowTitleSubtitleSpacing`); a control, tag, pill, or arbitrary slot sits `spacing.sm` below. Exactly five rows apply it: `IMListRow`'s `trailing` slot (`spacing.sm`; an `EmptyView` trailing keeps the side-by-side layout) and the `.imRow` `LabeledContent` value (2 pt) — `Lists.md`; the `.imRow` `DatePicker` pills and the `IMStepper` control (`Inputs.md`) and the `IMMenuPicker` value + chevron (`Selection.md`), all `spacing.sm` through the internal `IMPickerRowStack`'s `.underLabel` placement. The `.imRow` toggle and `IMColorPicker` take `.trailing` and stay side by side; `IMSlider`, `IMListCard`, and `IMSwipeableRow` (which only wraps a row) have no switch. Each switch is an `if`/`else` whose side-by-side branch is the row's plain `HStack`, so below AX1 the row renders pixel-identically to a row with no switch, and the stacked row still gets 22 above and below its content. `AdaptiveLayoutSnapshotTests` pins all five at axXL, plus the toggle and color picker staying trailing.

## `IMSection` — header + card + footer bundle

`Section.swift`. Bundles the `VStack { IMSectionHeader; content; footer }` pattern into one call. Init: `IMSection(_ title, footer: String? = nil, style: .card, inset: true) { content }`. The content is stored as a **built view** (`public let content: Content`; the non-escaping `@ViewBuilder` runs in `init`).
- `IMSectionHeader(title)` on top, content block, optional footer in `.footnote` / `IMTheme.Text.secondary`.
- `style: .card` (default) wraps content in `.imCard(padding: tokens.blockInsets)`. `style: .flat` puts it on a full-bleed `IMTheme.Surface.primary` fill, no corners/elevation — matches `IMListRow` for prose/reading blocks, including the nesting contract (no fill inside a card, via `imFlatRowSurface()`).
- `inset: true` pads header/footer (and the card) by `tokens.spacing.lg` horizontally; `.flat` extends to screen edges. `inset: false` opts out for full-bleed hosts.

## Disclosure — `.imCard` on `DisclosureGroupStyle`

`Disclosure.swift`. Implemented as `IMCardDisclosureGroupStyle` (a conformance, not a wrapper view) because `DisclosureGroupStyle` is publicly conformable — the idiomatic extension point. Applied via `.disclosureGroupStyle(.imCard)`.
- Header is a card row: caller's label leading, `chevron.down` trailing that rotates `-90°` collapsed → `0°` expanded. Tapping anywhere on the row toggles `configuration.isExpanded`.
- Expanded content slides in **below the header inside the same `.imCard()`**: the `IMDivider()` and the content are **grouped in one `VStack`** carrying a single `.transition(.opacity.combined(with: .move(edge: .top)))`, so divider + body enter/leave as one motion. The header row has `.zIndex(1)` (content `.zIndex(0)`) so the collapsing content can't draw over the header as it slides up.
- Toggle animation is a bespoke `disclosureToggleSpring = .spring(response: 0.35, dampingFraction: 0.86)` (between `snapSpring` and `presentSpring`). Under Reduce Motion the toggle animation softens to `overlayFade` and the transition drops to `.opacity`.
- Header carries `.imRowPadding()`, so it sits at the same inset and height as the rows around it.

## IMDivider — `Divider.swift`
Themed hairline = `Rectangle().fill(IMTheme.separator)` at `IMTheme.hairlineWidth`. `inset:` is leading padding; **pass `IMTheme.Spacing.lg` (16) between rows of any kind** — list rows, labeled content, inputs, pickers, `.imRowPadding()` rows all put their text at that inset — the doc comment names the token. The preview stacks `.imRowPadding()` rows around an inset-16 divider.

## See also
- `Foundations.md` — `IMSurfaceStyle`, hairlines, elevation, the token recipes behind surfaces
- `Navigation.md` — panels and toolbars
- `Overlays.md` — sheets, alerts, and other presented surfaces built on `.imCard()`
- `Inputs.md` — flat row widgets that sit inside a card
- `Lists.md` — `IMListCard`, which composes `.imCard`
