---
scope: Static layout frames — Card, Section, Disclosure, and Divider; the always-present chrome a screen is composed from
globs:
  - Sources/Layout/**
keywords: [imCard, imRowPadding, row rhythm, RowPaddingModifier, imElevatedSurface, IMSection, IMCardDisclosureGroupStyle, IMDivider, IMSurfaceStyle, imSurfaceStyle, elevated, flat, nested surfaces, hairline]
updated: 2026-10-31
---

# Layout

Static frames a screen lives *inside* — "I sit here." Always-present chrome composed inline into layouts: `Card.swift`, `Section.swift`, `Disclosure.swift`, `Divider.swift` in `Sources/Layout/`. Transient layers that appear when state says so are in `Overlays.md` and `Feedback.md`; panels and toolbars are in `Navigation.md`.

## `.imCard()` — the base surface treatment

`Card.swift`. The one-line modifier every other surface composes on: a continuous-corner `RoundedRectangle` **background fill** in `IMTheme.Surface.primary` (there is no content clip — full-bleed children can overflow the rounded corners), and the elevated treatment applied through the shared internal `.imElevatedSurface(shape, elevation:)` helper — the fill casting the two-layer drop shadow via `.imElevation(_:)` (default `.low`) from the shape, never from the content, plus a **dark-mode-only** hairline; the fused recipe (color, width, placement, dark-mode conditionality) lives in `Foundations.md`. Radius defaults to `tokens.radius.lg`. Pass `padding:` to inset content; omit if the caller already pads.

Key behavior — it honors and *demotes* `\.imSurfaceStyle`:
- `.elevated` (default at a screen root): draws fill + dark-mode hairline + shadow + applies `padding`.
- `.flat` (set when nested inside another card): draws **nothing** — no fill, no hairline, no shadow — and **skips `padding`** entirely. Content rides directly on the parent surface; the parent's interior padding is the only inset.
- The card always sets `.flat` on *its own content slot* (`content.environment(\.imSurfaceStyle, .flat)`), so any nested card primitive demotes in turn. This is what prevents double-padding and stacked shadows when surfaces sit inside surfaces. Widgets (pickers, sliders, toggles, text inputs) do NOT read `\.imSurfaceStyle` — they are flat by nature and never paint a fill.
- **Self-filled flat rows honor the same contract.** `IMListRow`, the `.imRow` `LabeledContent` style, the `.imBar` `ProgressView` style, and `IMSection`'s `.flat` block paint their full-bleed `Surface.primary` fill only under `.elevated` (standing on the page) and skip it under `.flat` (inside a card) — since the card never clips its content, a square row fill would otherwise cover its rounded corners (`IMListRow(title:).imCard()` keeps round corners). One internal helper owns it: `imFlatRowSurface()` (`Sources/Foundations/SurfaceStyle.swift`) — the conditional fill (`Color.clear` when flat, so identity is stable) plus a full-rect `contentShape`, so the whole row stays hit-testable for caller taps and `.plain` button labels in both modes. Selection rings and separators are unaffected.

`IMSection`, `IMAlert`'s card, `IMCardDisclosureGroupStyle`, `IMBanner`'s card, and several style conformances all build on `.imCard()`.

## `.imRowPadding()` — the row rhythm, public

`Card.swift`, beside `.imCard()`. Pads custom content to the standard row rhythm so it lines up with library rows (pickers, toggles, inputs) in the same card: `frame(maxWidth: .infinity, alignment: .leading)` → `padding(.horizontal, tokens.spacing.lg)` → `padding(.vertical, tokens.spacing.md)` → `frame(minHeight: IMTheme.rowMinHeight)` (content vertically centered). Environment-aware (reads `\.imTokens`), draws no surface. The private `RowPaddingModifier` is the **one definition** of the rhythm: the internal `imPickerRow()` (all picker-row widgets, `Inputs.md`), the card disclosure header, and `IMFilledButtonBody` (`Actions.md`) all delegate to it. Canonical use: `Text("…").imRowPadding().imCard()` (bare card, no `padding:`), or `.imRowPadding().background(IMTheme.Surface.primary)` for a flat row; stack several with `IMDivider(inset: IMTheme.Spacing.lg)` between. Unlike `.imCard(padding:)`, it still applies inside a nested (flat) card — it is the row's own inset, not the card's. Prefer it over `.imCard(padding: .imRow)`, which lacks the min height. `RowPaddingTests` pins it to a menu-picker row's size and text inset and to token overrides.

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
Themed hairline = `Rectangle().fill(IMTheme.separator)` at `IMTheme.hairlineWidth`. `inset:` is leading padding; **pass `IMTheme.Spacing.lg` between picker rows / `.imRowPadding()` rows, or `IMTheme.Input.inset` to line up with `IMListRow`'s leading inset** — the doc comment names the token so overrides track.

## See also
- `Foundations.md` — `IMSurfaceStyle`, hairlines, elevation, the token recipes behind surfaces
- `Navigation.md` — panels and toolbars
- `Overlays.md` — sheets, alerts, and other presented surfaces built on `.imCard()`
- `Inputs.md` — flat row widgets that sit inside a card
- `Lists.md` — `IMListCard`, which composes `.imCard`
