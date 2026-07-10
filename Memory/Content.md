---
scope: Read-only display primitives — avatars, tags, badges, timelines, page/section headers, skeletons/shimmer, selection marks, remote images, dividers, empty states, and the ProgressView/LabeledContent styles.
globs:
  - Sources/Content/**
keywords: [IMAvatar, IMTag, IMTagTint, IMSemantic, IMBadge, IMSectionHeader, IMPageHeader, imHeaderTreatment, IMEmptyState, IMRemoteImage, IMRemoteImageFallback, IMAsyncImageContent, ContentHelpers, IMDivider, IMSkeleton, imShimmer, IMSelectionMark, imSelectionCheck, IMTimeline, IMTimelineRow, IMTimelinePosition, IMTimelineDot, IMCalendar, calendar environment, month grid, markers, imSpinner, imBar, imRow, imBadge, shimmer, djb2, ContentUnavailableView]
updated: 2026-07-05
---

# Content

Non-interactive presentation primitives: they render data, never own a binding or emit events. (One deliberate exception: `IMCalendar` takes a selection binding — it's a month *display* whose day cells happen to be tappable; the family's picker is `DatePicker`, in `Controls.md`.) Color/spacing come from the inherited `\.imTokens` set; the static `IMTheme` is used for raw values (`separator`, `hairlineWidth`, `neutralFill`, `Surface.primary`, `Text.*`).

## IMAvatar — `Avatar.swift`
Profile glyph, circle or rounded square. The async-image dispatch goes through the shared internal `IMAsyncImageContent` (in `ContentHelpers.swift`, also used by `IMRemoteImage`): it runs `AsyncImage(url:)` when `url != nil` and shows the success image; every other phase (`.empty`/`.failure`/loading) AND `url == nil` fall through to the caller's fallback — here the initials/person view. Sizes `.sm/.md/.lg` = 32/44/64 pt diameter with matched 13/17/24 pt font; `IMAvatar.Size.diameter` is **public** so callers can size matching placeholders (skeletons, badges) off the same metric instead of hard-coding the number.
- Shape axis: nested `IMAvatar.Shape: Sendable, Equatable` — `.circle` (default) or `.square(cornerRadius: CGFloat)`; pass `IMTheme.Radius.sm/md/lg` so squares stay on the radius scale. `shape:` sits after `size:` in the init. Internally one `RoundedRectangle` drives fallback fill, clip, and hairline — `.circle` is `RoundedRectangle(cornerRadius: diameter/2, style: .circular)` (avoids `AnyShape`).
- `extractInitials`: first char of up to two whitespace-split words, uppercased ("Christopher Knight" → "CK", "" → ""). Empty result renders `person.fill` instead of text.
- Fallback fill hue is a **stable djb2 hash** (seed `5381`, `hash = ((hash << 5) &+ hash) &+ scalar.value`, then `Double(hash % 360) / 360.0`). Hashed from the **raw `initials` string**, not the extracted initials — same name always lands on the same hue. Sat/brightness fixed at 0.55 / 0.85 (mid-pastel keeps white glyph legible).
- Both `extractedInitials` and `backgroundHue` are computed once in `init` so `body` doesn't re-hash per render. Clipped to `clipRect` + `.imHairline(clipRect, color: IMTheme.separator)` — the same shape-derived `RoundedRectangle` for both.

## IMTag — `Tag.swift`
Caption-semibold capsule pill. Generic over `Label: View`; string init `IMTag("Active", systemImage: "checkmark", tint: .success)` builds a `IMTagStringLabel`.
- Tint enum is **top-level `IMTagTint`** (`Sendable`, not nested) because the generic can't be referenced without type args; `IMTag.Tint` is a typealias for `IMTagTint`. Axis: `.neutral/.info/.success/.warning/.destructive`.
- `.neutral` = `Text.primary` on `IMTheme.neutralFill`. The four **charged** cases delegate to the shared `IMSemantic` axis (`Foundations.md`): `IMTagTint` carries a `fileprivate var semantic: IMSemantic?` (`nil` for `.neutral`, else the matching `IMSemantic` role) and a `fileprivate var fillOpacity`, and `IMTag.foreground` / `IMTag.fill` call `semantic.color(tokens.semantic)` — so a charged tag resolves to the SAME color as an `IMBanner` of the same role, reading `\.imTokens` so overrides flow through. So `IMTagTint` is NOT a pure case enum — it holds those two fileprivate resolution helpers, and the `.neutral` case is the only one it colors itself (`Text.primary` / `neutralFill`). The wash is that same foreground color at a **per-hue-tuned** `fillOpacity` (info .12, success .15, warning .18, destructive .12) so every pill reads at equal perceived strength — yellow needs more wash.

## IMBadge — `Badge.swift`
Notification-pip micro-indicator, NOT a status pill (that's `IMTag`). `Content` enum (`Sendable`): `.dot` (8pt attention pip) or `.count(Int)` (capsule, min 16pt, `"99+"` past 99, **hidden when `≤ 0`**). Default tint is `tokens.semantic.destructive`; `tint:` overrides.
- Apply via modifiers `.imBadge(tint:)` / `.imBadge(count:tint:)` which `overlay(alignment: .topTrailing)` and use `alignmentGuide` to pull the pip half-outside the host corner. Zero-count hiding lets callers bind a live count without conditionally applying the modifier.
- 1.5pt `IMTheme.Surface.primary` ring keeps it legible on non-white hosts. Dot is `accessibilityHidden`; count exposes `"N notifications"`.

## IMSectionHeader — `SectionHeader.swift`
The "labels vanish over `IMBackdropBlur`" fix. Generic over `Content`; string init renders `IMSectionHeaderStringLabel`.
- Legibility + layout come from the shared internal `imHeaderTreatment(font:)` (in `ContentHelpers.swift`), the one recipe `IMPageHeader` and `IMSectionHeader` both apply to their slot: `.font(font)` + `IMTheme.Text.primary` + `.imElevation(.text)` + leading `frame(maxWidth: .infinity)`. The `.imElevation(.text)` is a **two-layer (near+far) drop shadow** tuned tight/dark for glyph edges (see `Tokens/Elevation.swift`, the `.text` case). `IMSectionHeader` passes `.caption.weight(.semibold)`.
- String label is `.uppercased()` with `0.5` tracking, then `.textCase(nil)` to **override Form's default uppercasing** so the already-cased text wins (without it Form would re-case). Font caption-semibold, `Text.primary`, leading-aligned — applied by the generic body, not the label.

## IMPageHeader — `PageHeader.swift`
Large screen-title header, the page-title counterpart to `IMSectionHeader`. Generic over `Content`; the `where Content == Text` string init (`IMPageHeader("Library")`) renders the title **as-is — no uppercasing** (page titles are headings, not labels). Body applies the same shared `imHeaderTreatment(font:)` recipe as `IMSectionHeader` — here with `.title.weight(.bold)` — so it gets `IMTheme.Text.primary`, leading alignment, and the same `.imElevation(.text)` two-layer legibility shadow, surviving over a `IMBackdropBlur`. The demo's page title helper (`catalogCategoryHeader`) dogfoods it (catalog placement in `Demo.md`).

## IMEmptyState — `EmptyState.swift`
Themed wrapper over iOS 17+ `ContentUnavailableView` (keeps system a11y: large icon, dynamic type, VoiceOver order). Generic over `Actions: View`. The action buttons are fed into **`ContentUnavailableView`'s own `actions:` slot** (not a sibling VStack) so the system owns their layout, spacing, and VoiceOver ordering.
- Two init surfaces: `action: Action?` (where `Actions == AnyView`) renders the single button with `.buttonStyle(.imPrimary)` **forced**; the `@ViewBuilder actions:` init does **NOT** force a style — caller owns the treatment, mirroring CUV's own `actions` slot. `IMEmptyState.Action` = title + optional systemImage + `perform` closure, and follows the canonical action-payload stance: a `public struct … : Sendable` whose `public let perform: @MainActor () -> Void` closure runs from a button tap (same shape as `IMAlert.Action` / `IMSwipeAction`; see `Conventions.md`).

## IMRemoteImage — `RemoteImage.swift`
Square rounded async image, "one API instead of an AsyncImage switch per call site". Uses the same shared `IMAsyncImageContent` dispatch as `IMAvatar`, going through `URLCache.shared` via `AsyncImage`. Clips to `RoundedRectangle(cornerRadius: cornerRadius ?? tokens.radius.sm, .continuous)`.
- `.empty`, `.failure`, loading, and `url == nil` all render the fallback; only `.success` shows the image (`contentMode` default `.fill` so square slots don't letterbox; pass `.fit` explicitly to letterbox).
- Default fallback `IMRemoteImageFallback`: muted SF Symbol (default `"photo"`) at `size * 0.5`, `.secondary` foreground, over a `Color.secondary.opacity(0.1)` wash. Custom `@ViewBuilder fallback` supported. Its stored properties (`systemImage`, `size`) are **`public`** — deliberately, since it is a caller-constructed value, not a constraint-naming shim like the `*StringLabel` helpers (see the `*StringLabel` visibility norm in `Conventions.md`).

## IMDivider — `Divider.swift`
Themed hairline = `Rectangle().fill(IMTheme.separator)` at `IMTheme.hairlineWidth`. `inset:` is leading padding; **pass `IMTheme.Input.inset` to line up with `IMListRow`'s leading inset** — the doc comment names the token so overrides track.

## ProgressView styles — `ProgressView.swift`
- `.imSpinner` — centered `.circular` spinner + caption label below, wrapped in `.imCard()` for full-screen loading. `.imSpinner(compact: true)` drops the card so it composes inline inside an existing card.
- `.imBar` — `IMBarProgressViewStyle`. Linear determinate bar, **6pt track** (deliberately thinner than any spacing token so it reads as an indicator). Renders `configuration.label` as title with `configuration.currentValueLabel` trailing, bar below = separator track + `Color.accentColor` fill via `GeometryReader * fractionCompleted`. NOTE: this is a **full-bleed `Surface.primary` row, NOT card-framed** (unlike `.imSpinner`, which wraps itself in a card).

## LabeledContent style — `LabeledContent.swift`
`.imRow` (`IMRowLabeledContentStyle`) — full-bleed label/value row, the label/value cousin of `IMListRow` (both non-tappable — interaction is the caller's job). Headline `Text.primary` label (fills width, leading) + body `Text.secondary` content trailing, `tokens.listRowInsets` padding on `Surface.primary`. Idiomatic because `LabeledContent` is the SwiftUI stock label/value primitive. Stack rows with `IMDivider(inset: 14)` between.

## IMTimeline — `Timeline.swift`
Vertical activity rail: markers (dots by default, any view via a slot — avatars, icons) connected by a continuous line, content beside each marker. Visual-only, draws NO surface fill — wrap in a bare `.imCard(padding: .imBlock)` for the card treatment.
- **`IMTimelineRow<Marker, Content>`** — one entry. Designated `init(position:marker:content:)`; default-dot convenience `init(position:tint:content:)` (`where Marker == IMTimelineDot`); string convenience `init(title:subtitle:position:tint:)` (adds `Content == IMTimelineRowStringLabel`, headline/caption with the same 2pt title/subtitle spacing as `IMListRow`).
- **Layout recipe (load-bearing):** `HStack(alignment: .top)` of rail column + content, with `.fixedSize(horizontal: false, vertical: true)` on the row so the rail's flexible bottom connector (`.frame(maxHeight: .infinity)`) fills the content's height instead of growing unbounded (the classic divider-matching-HStack trick). Rail column = `VStack`: a top segment whose height ADAPTS to the marker's measured height (`onGeometryChange` → `@State markerHeight`, defaulting to the dot size) so the marker center lands on the first text line (`timelineFirstLineCenter` = 11, half a headline line), clamped at 0 so markers taller than the line (avatars) sit flush with the row top instead of sagging below the text; then the marker; then a flexible segment below that stretches through the content's bottom padding so the line bridges into the next row. Hidden connector segments render `Color.clear` (not removed) so geometry is identical across positions. Content takes `.padding(.bottom, spacing.lg)` only when `hasLineBelow`.
- **`IMTimelinePosition`** (`Sendable, Equatable`): `.first/.middle/.last/.only` controls which connector segments draw (above/below).
- **`IMTimelineDot`** — 10pt circle, default `IMTheme.selectionRing` (quiet gray); pass `tokens.semantic.*` for status rows. `accessibilityHidden` (decorative).
- **`IMTimeline<Data, ID, Marker, Content>`** container — builds its `private let indexedItems: [IndexedItem]` **once in `init`** (each carries id + index + element), never recomputing in `body`, and derives each row's position from the stored count; `ForEach` keys on the `id:` key path via that private `IndexedItem: Identifiable` wrapper (identity follows the data, not the index). Default-dot convenience omits `marker:`.
- Bespoke private constants (not tokens): dot 10pt, line 2pt (heavier than hairline so the rail reads), first-line center 11pt, marker gap 2pt. Markers within one timeline should share a width so the rail stays straight (the rail column centers on the widest marker).

## IMCalendar — `Calendar.swift`
Month-grid display (fully custom, wraps no SwiftUI control — and NOT a picker: `DatePicker` covers date *entry*): `init(month: Date, selection: Binding<Date>, markers: @escaping (Date) -> Int = { _ in 0 })` — `month` is any date within the month to display, a tap writes the tapped day into `selection` (the family's one binding, see the intro exception), and `markers` returns each day's event-dot count (rendered capped at 3, default zero → no dots). All the grid's date math (today/selection comparisons, day extraction, weekday symbols + `firstWeekday`, month range) reads `@Environment(\.calendar)` — NOT `Calendar.current` — so the calendar honors the app's injected calendar/locale (first weekday, symbols). Visuals: weekday header row, bare day numerals, blank out-of-month cells (no gridlines or per-cell boxes), a solid accent circle behind today's numeral, an `IMTheme.neutralFill` wash behind the selected day. **Flat by nature** — no card chrome; it self-pads (`.horizontal, spacing.lg` / `.vertical, spacing.md`) and takes `frame(maxWidth: .infinity)`, so callers drop it on a full-bleed `Surface.primary` band or inside a bare `.imCard()` with no extra padding. The Demo's Calendar scene is its living composition (`DemoScenes.md`).

## Loading states — `.imShimmer()` + `IMSkeleton` (`Skeleton.swift`)
**`.imShimmer()` is the public shimmer modifier**, and the **preferred loading pattern is to shimmer the *real* view redacted** — `realView.redacted(reason: .placeholder).imShimmer()` — so the placeholder reuses the finished layout instead of a hand-maintained skeleton twin (one source of truth). `imShimmer()` runs the sweep over *any* content, masked to what it draws.
- `enum IMSkeleton` (the compose-primitives alternative, for a bespoke loading arrangement with no real view to redact): static builders `.rect(width:height:cornerRadius:)` (width default `.infinity`, height 14), `.circle(diameter:)` (40), `.text(lines:lineHeight:spacing:)` (3 lines / 12 / `tokens.spacing.sm`). Each `IMSkeleton.*` shape is a `IMTheme.separator` fill run through the **same one `.imShimmer()`** — there is a single shimmer implementation.
- Shimmer recipe: `IMTheme.separator` base + a white highlight band (peak opacity 0.55, `.plusLighter` blend so it brightens in both schemes) masked to the content, sweeping left→right every **1.2s**. Band width `max(40% of container, 60pt floor)`.
- **Reduce Motion:** under `\.accessibilityReduceMotion` `imShimmer` renders the content **static** — the overlay is empty and no `TimelineView` timer is created.
- **Bespoke recipe, deliberately NOT theme tokens** — the loading rhythm shouldn't drift when an app re-tunes motion/color. Statics are computed (`private static var`/`let`) because generic types can't store stored statics.
- Driven by `TimelineView(.animation)`, NOT `withAnimation(.repeatForever)`: the timer is bound to view lifetime and stops when the content disappears; `repeatForever`/`CABasicAnimation` would keep running on the render server until cancelled.
- Text block: **last line shortens to 60%** (only when `lines > 1`) so it reads as text, not blocks. One outer `GeometryReader` for the whole block (a per-line `GeometryReader` would force N independent layout passes); outer `.frame(height:)` constrains it.

## IMSelectionMark — `SelectionMark.swift`
The selection checkmark for a selectable photo/album tile: a white `checkmark.circle.fill` (`.font(.body)`) carrying `.imElevation(.text)` for glyph legibility over any image — the **same** two-layer near+far text-shadow `IMSectionHeader` uses for a light glyph on a busy substrate (no `IMBadge`-style ring: a white ring around a white glyph adds nothing).
- Most callers use the **`.imSelectionCheck(_ isSelected: Bool)`** modifier, which `overlay(alignment: .topTrailing)`s the mark, inset by `tokens.spacing.xs`, and draws nothing when `false` — so a live selection binding needs no conditional application (same zero-state hiding as `.imBadge`). Used by Gallery photo and album tiles.

## See also
- `Foundations.md` — hairline, elevation (the `.text` shadow `IMSectionHeader`/`IMSelectionMark` share), theme tokens
- `Surfaces.md` — the `.imCard` modifier
- `Lists.md` — `IMListRow`, the chevroned list-row cousin and the inset-14 reference
