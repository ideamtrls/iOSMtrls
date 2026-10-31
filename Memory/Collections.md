---
scope: Sequence-driven interactive primitives — own the gesture/animation of moving through a list, leave meaning to the caller
globs:
  - Sources/Collections/**
keywords: [IMCardStack, IMCarousel, IMChipGroup, IMPageIndicator, IMTabs, IMTab, swipe, fling, pager, peek, FlowLayout, Layout protocol, chip, matchedGeometryEffect, result builder, paging, DragGesture, predictedEndTranslation, imClampIndex, IndexClamp, visibleWindowIDs, withAnimation completion, resolved, resolvedOrNil, accessibilityAdjustableAction, accessibilityAction]
updated: 2026-10-30
---

# Collections

Primitives that take a list of items, own the gesture/animation choreography of moving through it, and emit events or write a binding — visual mechanics stay in the primitive, MEANING stays with the caller.

## Shared contract

`IMCardStack`, `IMCarousel`, and `IMChipGroup` take a `[Item]` plus an `id: KeyPath<Item, ID>` (ID: Hashable); `IMTabs` declares its tabs via `@IMTabsBuilder`; `IMPageIndicator` takes plain `count:`/`currentIndex:` Ints. Card/page content is supplied via `@ViewBuilder` with **no imposed visual treatment** — no card fill, no typography, no elevation. The primitives *do* size content for layout (`IMCardStack` pins each card to full width/height, `IMCarousel` to `itemWidth`), so callers still give the container an outer `.frame(height:)`; they wrap the content in `.imCard()` / `.imElevation()` themselves (chips are the exception: `IMChipGroup` imposes the fixed capsule treatment described below).

Two output styles: **emit an event** (`IMCardStack.onSwipe`) or **write a binding** (`IMCarousel.currentIndex`, `IMChipGroup.selection`, `IMTabs.selection`). `IMPageIndicator` is read-only.

Tunables (`sideInset`/`spacing` on `IMCarousel`, `spacing` on `IMChipGroup`) take `CGFloat?` and fall back to `@Environment(\.imTokens)` when `nil`. Shared motion comes from `tokens.motion` — `snapSpring`, `modalSpring`, `selectionFade` (values in `Foundations.md`); bespoke per-component springs are noted in each section below.

NOTE: there is **no reorderable list** in `Sources/Collections/` — the reorderable list variants live in `Sources/Lists/` (see `Lists.md`).

## IMCardStack (CardStack.swift)

Tinder-style deck. Renders `items.prefix(visibleDepth)` (default `visibleDepth: 3` = top + 2 peeks, clamped to `max(1, _)`); items beyond it don't draw. Depth styling per step: scale `pow(0.96, depth)`, yOffset `8 * depth`, opacity `pow(0.72, depth)`, `zIndex(-depth)`. Only the top card (`depth == 0`) gets `allowsHitTesting` and the drag gesture. An internal `GeometryReader` pins every card to a uniform width/height — that uniformity is what makes the peek read as a stack; **give it an explicit `.frame(height:)` from outside.**

Per-fling constants are deliberately **not tokenized** — the physicality is tuned as one piece:
- Tilt clamps at **±12°** (`maxTiltDegrees`), reaching max at `0.5 * width` of drag (`tiltFullAtWidthFraction`). Tinder uses ~±20°; kept restrained for the quiet aesthetic.
- Commit on release if `|dx| > 0.25 * width` (`commitDistanceFraction`) **OR** `|predictedDX| > 0.6 * width` (`commitVelocityFraction`, uses `value.predictedEndTranslation` so a quick flick commits on a short drag).
- Fling travels `1.6 * width` off-screen (`flingDistanceFraction`); exit height = current drag dy + `0.3 *` predicted vertical (`flingVerticalCarry`) so the exit follows the finger's diagonal.
- Springs: `flingAnimation` = `.easeOut(duration: 0.28)` (ease-out not spring — the card is leaving, must not overshoot back); `snapBackSpring` = `.spring(response: 0.35, dampingFraction: 0.78)` (rejection); `stackSettleSpring` = `.spring(response: 0.42, dampingFraction: 0.82)` (depth promotion). The settle `.animation(...)` keys off the **visible window** (`visibleWindowIDs` = `items.prefix(visibleDepth).map { id }`), not the whole array — a change past the visible peeks can't trigger a settle animation — and routes the spring through `tokens.motion.resolved(...)`.
- **Reduce Motion:** drag tracking stays 1:1 (`onChanged` is untouched); the release choreography softens. `stackSettleSpring` and `snapBackSpring` → `overlayFade` (via `resolved`). The **fling becomes a fade in place** — instead of translating `1.6·width` off-screen, a `fadingOutID` state drops the committed card's opacity to 0 with `overlayFade`.

GOTCHA — the key state trick: `dragOffset` applies only to the card whose id matches `@State draggingID` (set in `onChanged`, **tagged to the picked-up card's id, not "the top card"**). The swipe report is delivered from the **completion handler of `withAnimation(_:completion:)`** — both paths use it: the normal fling wraps `withAnimation(flingAnimation) { dragOffset = target } completion: { report(...) }`, the RM fade wraps `withAnimation(overlayFade) { fadingOutID = topID } completion: { report(...) }`. There is **no `flingSettleDelay` constant and no unstructured `Task`** — the completion fires exactly when the animation ends. `report(direction:topID:)` is **guarded** — `guard let top = items.first, top[keyPath: idKeyPath] == topID else { return }` — so if the flung card is no longer the top (items changed mid-flight), the stale report is dropped. The caller removes the swiped item from its own `@State` in `onSwipe`; once that item leaves `items`, `dragOffset` matches no rendered card so the new top sits at rest with no reset-in-lockstep dance. `onSwipe` direction is `.left`/`.right` only — caller decides what each means (skip/save/etc.).
- **Accessibility:** the top card exposes named actions `.accessibilityAction(named: "Swipe Right")` / `"Swipe Left"` so VoiceOver users trigger a swipe without the drag gesture.

## IMCarousel (Carousel.swift)

Horizontal pager with peek-of-neighbors. **NOT a `ScrollView`** — a custom `HStack(spacing:)` + `.offset(x:)` + `DragGesture`. (A `ScrollView` *can* peek on iOS 26 via `.contentMargins` + `.scrollTargetBehavior(.viewAligned)`; that isn't the reason it's custom.) The real rationale is the **API shape**: `IMCarousel` exposes a direct `currentIndex: Binding<Int>` — an `Int` page index the caller reads/writes and an `IMPageIndicator` binds to — and it wants a **single index-keyed animation authority** where a drag-commit snap and a programmatic `currentIndex` change animate through the *same* `.animation(_, value: currentIndex)` on the HStack. A `ScrollView` owns its own scroll offset and animation, so wiring an external Int binding to that (and keeping the two in lockstep) is more fragile than owning the offset math directly. `currentIndex: Binding<Int>`.

Geometry per render (inside `GeometryReader`): `itemWidth = max(0, containerWidth - sideInset*2)`, `stride = itemWidth + spacing`, base offset `sideInset - clampedIndex * stride + dragOffset`. `sideInset` default = `tokens.spacing.lg`, `spacing` default = `tokens.spacing.md`. The side inset is what makes neighbors peek in as edge hints.

Paging: `onEnded` computes `pageShift = Int((-predictedEndTranslation.width / stride).rounded())` (negative/leftward drag advances), then `target = imClampIndex(clampedIndex + pageShift, count: items.count)`. **One animation authority:** a single `.animation(tokens.motion.resolved(modalSpring, reduceMotion:), value: currentIndex)` on the HStack drives every index-driven shift — both the drag-commit snap AND external/programmatic `currentIndex` changes (a "next" button, an `IMPageIndicator` tap). On a page-change `onEnded` sets `currentIndex = target` and `dragOffset = 0` as **plain assignments** (the index-keyed authority animates both together); a **rejected** drag (`target == clampedIndex`) or the degenerate case (`stride <= 0`/empty) has no index change, so it springs `dragOffset` home with an explicit `withAnimation(degenerateReturnSpring = .spring(response: 0.35, dampingFraction: 0.82))` (→ `overlayFade` under RM, via `resolved`). An `.onChange(of: currentIndex)` clears any stale `dragOffset` from an interrupted drag so a programmatic jump lands centered. `clampedIndex` (`imClampIndex(currentIndex, count:)`) guards a briefly out-of-range binding — the shared clamp is `imClampIndex(_:count:)` in `Collections/IndexClamp.swift` (internal), used by Carousel (index computation + clamp, ~4 sites) and `IMPageIndicator`. **Accessibility:** the carousel is an adjustable element — `.accessibilityValue("Page \(clampedIndex + 1) of \(max(items.count, 1))")` + `.accessibilityAdjustableAction { … }` so VoiceOver swipe-up/down pages it. Pairs with `IMPageIndicator` for the dot strip.

## IMChipGroup (ChipGroup.swift)

Wrapping flow of selectable capsule chips, multi-select via `selection: Binding<Set<ID>>` (tap toggles membership; `toggle` does insert/remove). `spacing` default = `tokens.spacing.sm`.

Two init paths. In both, the `selection:` binding comes BEFORE the defaulted `spacing:` (bindings before config, per convention):
- String keypath: `IMChipGroup(items, id:, label: \.name, selection:, spacing:)` (extension where `Label == Text`).
- Custom `@ViewBuilder` label: the trailing closure is the `label:` param — `IMChipGroup(items, id:, selection:, spacing:, label: { item in ... })`, usually written as a trailing closure `IMChipGroup(items, id:, selection:) { item in ... }`.

Both populate `makeLabel: (Item) -> Label` (no type erasure; the private `ChipLabelView<Label>` is generic too) so `body` never branches. Chip **treatment is fixed** for consistency: `.font(.caption.weight(.semibold))`, horizontal pad `spacing.md`, vertical pad `spacing.xs + 2` (the `+2` `verticalPadBoost` sits chips between the xs/sm steps), `Capsule(style: .continuous)` filled with `Color.accentColor` when selected else `IMTheme.neutralFill`, `imHairline` width `IMTheme.hairlineWidth` unless selected (width 0). Selected label is hardcoded `Color.white` (accent tints are saturated enough that white reads in both schemes). Toggle animates with `tokens.motion.selectionFade`.

Wrapping is a **custom `FlowLayout: Layout`** (the SwiftUI `Layout` protocol, not an HStack — SwiftUI has no wrapping stack). Greedy left-to-right: a row fills until the next item won't fit, then breaks; row height = tallest item. An item whose ideal width exceeds the container is clamped — re-measured at `ProposedViewSize(width: maxWidth, height: nil)` so its label wraps; only a rigid (fixed-width) label still overflows. `makeCache`/`updateCache` measure every subview at `.unspecified` once (`CacheData.sizes`); computed `[Row]` are cached keyed by container width (`CacheData.width`/`.rows`) so `placeSubviews` reuses the work `sizeThatFits` did in the same cycle and a new width redoes only row breaking.

## IMPageIndicator (PageIndicator.swift)

Read-only dot strip: `IMPageIndicator(count: Int, currentIndex: Int)`. **No binding, no gesture** — purely reflects index.

`HStack(spacing: tokens.spacing.sm)` of `Capsule`s. Active dot = `activeDotWidth` **18** × `dotSize` **6** (3× the dot); inactive = 6×6. The strip height never changes (all dots are `dotSize` tall, only the active one elongates in width). Colors: active fill `IMTheme.Text.primary`; inactive `IMTheme.Text.secondary.opacity(0.35)` (`inactiveDotOpacity`). Width change animates on `clampedIndex` with `tokens.motion.resolved(modalSpring, reduceMotion:)` — the carousel's own paging curve — so the two settle in genuine lockstep (softened to `overlayFade` under Reduce Motion). `clampedIndex` uses the shared `imClampIndex(currentIndex, count:)` (`Collections/IndexClamp.swift`) — the same internal clamp `IMCarousel` uses. Has accessibility: `.accessibilityLabel("Page \(clampedIndex + 1) of \(max(count, 1))")`.

GOTCHA: the active-dot fill is **hardcoded to `IMTheme.Text.primary`** — it does not honor `.tint()`, so the active dot can't be recolored.

## IMTabs (Tabs.swift)

**In-page** content switcher (tab strip header + cross-fading content area) — explicitly **NOT a screen-level tab bar**; iOSMtrls uses `IMFloatingActionButton` + `IMActionsOverlay` for that role. `IMTabs<Selection: Hashable>(selection: Binding<Selection>) { ... }`.

Tabs are declared with a **result builder** (`@IMTabsBuilder`) so call sites read like SwiftUI; it supports `buildArray`/`buildOptional`/`buildEither` (for/if/else → conditional tab sets). Each `IMTab<Selection>: Identifiable` has `id` (matched against `selection`), a public `label: String?` (**`nil` for custom-label tabs** — no empty-string sentinel), an internal type-erased `labelView: AnyView`, and `content: () -> AnyView`. Two inits: string `label:` (the init bakes `.font(.subheadline.weight(.semibold))` into `labelView`) and a custom `@ViewBuilder` label (caller owns font; NOTE the custom-label init takes `content:` BEFORE the trailing `label:` closure — `IMTab(id:, content: { ... }) { Label(...) }` — and sets the public `label` to `nil`). Content is stored as a **closure, not eager `AnyView`** — inactive tabs' trees never build; only the selected tab pays the cost. `AnyView` boxing is the price of heterogeneous tabs in one array.

`body` renders the active tab via `ForEach` + `if tab.id == selection` with `.transition(.opacity)`, animated by `.animation(tokens.motion.resolved(contentSwapSpring, reduceMotion:), value: selection)` where private `contentSwapSpring` = `.spring(response: 0.28, dampingFraction: 0.86)` (quicker than snapSpring — a stationary fade that should settle just behind the underline). Keying the crossfade to `selection` (not to a tap-scoped `withAnimation`) means an EXTERNAL/programmatic selection change crossfades exactly like a tap. The whole thing sits on one flat `RoundedRectangle(cornerRadius: tokens.radius.lg)` surface (`IMTheme.Surface.primary`, no elevation), clipped so the strip's hairline doesn't escape the rounded edge.

The header `IMTabStrip` (private): equal-width cells (`.frame(maxWidth: .infinity)`), vertical pad `tokens.spacing.md`. Active label = `Text.primary`, inactive = `Text.secondary`. The underline is a `Capsule().frame(height: 1)` (`underlineHeight` = 1pt, deliberately independent of `IMTheme.hairlineWidth` so it never thins) drawn via **`matchedGeometryEffect(id: "underline", in: underline)`** so it animates across the strip. Tapping a cell sets selection with a **plain assignment**; the strip carries a single `.animation(tokens.motion.resolvedOrNil(snapSpring, reduceMotion:), value: selection)` as the sole authority for the underline slide, so tap and programmatic selection animate the underline identically (the underline + content thus move under one deliberate relationship — content settles just behind). Under Reduce Motion the resolver returns `nil` so the underline repositions instantly while the content still crossfades — "crossfade only." A full-width bottom `IMTheme.separator` hairline (`hairlineWidth`) separates strip from content; the 1pt underline sits on top of it.

## See also
- `Foundations.md` — motion tokens (`snapSpring`, `modalSpring`, `selectionFade`), `neutralFill`, `hairlineWidth`
