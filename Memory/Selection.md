---
scope: Option-choosing primitives — segmented control, menu picker, chip group, calendar, and selection marks
globs:
  - Sources/Selection/**
keywords: [IMSegmentedControl, IMSegmentedControl.Option, IMMenuPicker, IMChipGroup, Identifiable overload, IMCalendar, calendar environment, month grid, markers, IMSelectionMark, imSelectionCheck, selectionRing, imPickerRow, imPickerRowLabel, flow layout, chips, selection binding]
updated: 2026-10-30
---

# Selection

Primitives for picking one or more values from a set: `IMSegmentedControl`, `IMMenuPicker` (row pickers), `IMChipGroup` (flow-layout chips), `IMCalendar` (month display with tappable days), and `IMSelectionMark`/`.imSelectionCheck`. Files live in `Sources/Selection/`. Row widgets share the `imPickerRow` recipe documented in `Inputs.md`; the collection contract (`id:` key paths, `CGFloat?` tunables, shared motion) is in `DataDisplay.md`.

## Wrapper Views (no conformable style)
- **`IMSegmentedControl<Value: Hashable>`** (`SegmentedControl.swift`): thin wrapper over `Picker("", ...).pickerStyle(.segmented)`. Options are a nested `Option: Identifiable, Hashable` (`id == value`, so values must be unique; conditionally `Sendable` where `Value: Sendable`). **Deliberately NOT `.imCard()`-wrapped** — the system segmented pill is already self-contained chrome; nesting card-around-pill reads as double framing. Pad from screen edges at the call site.
- **`IMMenuPicker<Value: Hashable, Label: View>`** (`MenuPicker.swift`): flat row opening a system `Menu`; generic `Label` leading + fixed trailing "value `chevron.down`" cluster. Selected option carries a leading `checkmark` (`SwiftUI.Label`) in the menu (stock affordance). `display: (Value) -> String`. Designated `init(selection:options:display:@ViewBuilder label:)` builds the label once and stores it (`public let label: Label`); the `where Label == Text` string convenience leads with the title like `SwiftUI.Picker`: `IMMenuPicker("Sort by", selection:options:display:)`.

## IMCalendar — `Calendar.swift`
Month-grid display (fully custom, wraps no SwiftUI control — and NOT a picker: `DatePicker` covers date *entry*): `init(month: Date, selection: Binding<Date>, markers: @escaping (Date) -> Int = { _ in 0 })` — `month` is any date within the month to display, a tap writes the tapped day into `selection` (the family's one binding, see the intro exception), and `markers` returns each day's event-dot count (rendered capped at 3, default zero → no dots). All the grid's date math (today/selection comparisons, day extraction, `firstWeekday`, month range) reads `@Environment(\.calendar)` — NOT `Calendar.current`; weekday symbols come from that calendar re-localized to `\.locale`, and each day's accessibility label is a `Date.FormatStyle(.complete)` built from `\.locale` + the environment calendar and its time zone. **Render cost:** `body` resolves the month layout (`[Day?]`, day number + date), today's and the selection's day numbers once per pass; each in-month cell is a `Button` built in the grid's `ForEach` — rebuilt every pass, so a tap always writes through the current `selection` binding — whose label is a private display-only `DayCell` used via `.equatable()`, so a selection tap re-renders two labels, not 42; the weekday header is an input-less private `WeekdayHeader` view keyed by column index (short symbols can repeat). **Large text:** numerals and headers take `lineLimit(1)` + `minimumScaleFactor(0.5)` (headers add a 2pt horizontal inset) — default sizes fit untouched, accessibility sizes shrink to the fixed 30pt circle / column instead of truncating or wrapping. Visuals: weekday header row, bare day numerals, blank out-of-month cells (no gridlines or per-cell boxes), a solid accent circle behind today's numeral, an `IMTheme.neutralFill` wash behind the selected day. **Flat by nature** — no card chrome; it self-pads (`.horizontal, spacing.lg` / `.vertical, spacing.md`) and takes `frame(maxWidth: .infinity)`, so callers drop it on a full-bleed `Surface.primary` band or inside a bare `.imCard()` with no extra padding. The Demo's Calendar scene is its living composition (`DemoScenes.md`).

## IMChipGroup (ChipGroup.swift)

Wrapping flow of selectable capsule chips, multi-select via `selection: Binding<Set<ID>>` (tap toggles membership; `toggle` does insert/remove). `spacing` default = `tokens.spacing.sm`.

Two init paths, each in two identity forms like `ForEach`: an explicit `id:` key path, or — when `Item: Identifiable` — an overload with no `id:` that keys on the item's own `id` (`extension … where Item: Identifiable, ID == Item.ID`, forwarding `id: \.id`). In all four, the `selection:` binding comes BEFORE the defaulted `spacing:` (bindings before config, per convention):
- String keypath: `IMChipGroup(items, id:, label: \.name, selection:, spacing:)` / `IMChipGroup(items, label: \.name, selection:, spacing:)` (extensions where `Label == Text`).
- Custom `@ViewBuilder` label: the trailing closure is the `label:` param — `IMChipGroup(items, id:, selection:, spacing:, label: { item in ... })`, usually written as a trailing closure `IMChipGroup(items, selection:) { item in ... }`.

Both populate `makeLabel: (Item) -> Label` (no type erasure; the private `ChipLabelView<Label>` is generic too) so `body` never branches. Chip **treatment is fixed** for consistency: `.font(.caption.weight(.semibold))`, horizontal pad `spacing.md`, vertical pad `spacing.xs + 2` (the `+2` `verticalPadBoost` sits chips between the xs/sm steps), `Capsule(style: .continuous)` filled with `Color.accentColor` when selected else `IMTheme.neutralFill`, `imHairline` width `IMTheme.hairlineWidth` unless selected (width 0). Selected label is hardcoded `Color.white` (accent tints are saturated enough that white reads in both schemes). Toggle animates with `tokens.motion.selectionFade`.

Wrapping is a **custom `FlowLayout: Layout`** (the SwiftUI `Layout` protocol, not an HStack — SwiftUI has no wrapping stack). Greedy left-to-right: a row fills until the next item won't fit, then breaks; row height = tallest item. An item whose ideal width exceeds the container is clamped — re-measured at `ProposedViewSize(width: maxWidth, height: nil)` so its label wraps; only a rigid (fixed-width) label still overflows. `makeCache`/`updateCache` measure every subview at `.unspecified` once (`CacheData.sizes`); computed `[Row]` are cached keyed by container width (`CacheData.width`/`.rows`) so `placeSubviews` reuses the work `sizeThatFits` did in the same cycle and a new width redoes only row breaking.

## IMSelectionMark — `SelectionMark.swift`
The selection checkmark for a selectable photo/album tile: a white `checkmark.circle.fill` (`.font(.body)`) carrying `.imElevation(.text)` for glyph legibility over any image — the **same** two-layer near+far text-shadow `IMSectionHeader` uses for a light glyph on a busy substrate (no `IMBadge`-style ring: a white ring around a white glyph adds nothing).
- Most callers use the **`.imSelectionCheck(_ isSelected: Bool)`** modifier, which `overlay(alignment: .topTrailing)`s the mark, inset by `tokens.spacing.xs`, and draws nothing when `false` — so a live selection binding needs no conditional application (same zero-state hiding as `.imBadge`). Used by Gallery photo and album tiles.

## See also
- `Inputs.md` — `imPickerRow()`/`imPickerRowLabel()` row recipe; date, color, toggle, slider, stepper
- `DataDisplay.md` — the shared collection contract (`id:` key paths, tunables, motion tokens)
- `Foundations.md` — `selectionRing`, the `.text` shadow `IMSelectionMark` shares with `IMSectionHeader`, hairlines, motion tokens (`selectionFade`)
- `Layout.md` — the `.imCard` modifier
