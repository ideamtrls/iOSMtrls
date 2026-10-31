---
scope: Transient and status feedback — banners, toasts, the loading overlay, empty states, progress styles, and skeleton/shimmer loading states
globs:
  - Sources/Feedback/**
keywords: [imBanner, IMBanner, imToast, IMToast, IMTransientItem, imAutoDismiss, anchor, scrim, imLoadingOverlay, IMEmptyState, IMEmptyStateAction, IMEmptyStateActionButton, ContentUnavailableView, imSpinner, imBar, imRow, IMSkeleton, imShimmer, shimmer, loading states, IMOverlayActivePreferenceKey, IMModalBackdrop]
updated: 2026-10-31
---

# Feedback

How the UI tells the user what is happening: banners and toasts (transient, auto-dismissing), the blocking loading overlay, empty states, ProgressView styles, and skeleton/shimmer placeholders. Files live in `Sources/Feedback/`. The shared overlay plumbing (scene-root rule, `IMOverlayActivePreferenceKey`, Reduce Motion policy, drag-dismiss, `IMModalBackdrop`) is documented in `Overlays.md`.

## `IMBanner` and `IMToast` (`Banner.swift`, `Toast.swift`)

Both are `Item?`-binding overlays — `.imBanner(item:)`, `.imToast(item:anchor:)` (see "Presentation ergonomics" in `Overlays.md`) — sharing the internal `.imAutoDismiss` timer. `IMBanner.Item` / `IMToast.Item` are `Identifiable, Hashable, Sendable` (every field is a plain value); `IMToast.Anchor` is `Sendable, Hashable`.

Banner default duration 4s, Toast default 2s; both also dismiss on tap. `.imToast` takes `anchor: .center` (default) / `.trailing` / `.leading` — the corner anchors pin the pill away from centered content (the FAB needs no clearing; it fades while any overlay is up). Banner also renders a separate 220pt top scrim behind its card — a `Surface.primary` gradient, opaque through location 0.2 then fading to clear — so the (also `Surface.primary`) card blends into the screen top with only its hairline and shadow defining edges; the scrim is non-hit-testing and carries its own `.opacity` transition while the card slides.

## `IMLoadingOverlay` (`LoadingOverlay.swift`)

`.imLoadingOverlay(isPresented:message:)` — no `blurRadius:` knob (backdrop knobs are signature-locked; see the backdrop-knob policy under `IMModalBackdrop`). Full-screen blocking spinner for saves/uploads. Presented through `IMModalBackdrop(dismiss: .blocking)` (blur + `IMDarkScrim` + a `.blocking` input-wall catcher) wrapping a centered `ProgressView` with `.progressViewStyle(.imSpinner)` (message defaults to "Loading"). Fades with `overlayFade` + `.opacity` (already RM-correct) and gets `.isModal` from the scaffold; reports the overlay preference like every overlay, so a floating hub fades out of its way. **No dismissal gesture** — the `.blocking` catcher only blocks input; the caller flips `isPresented` back to false when async work finishes.

## IMEmptyState — `EmptyState.swift`
Themed wrapper over iOS 17+ `ContentUnavailableView` (keeps system a11y: large icon, dynamic type, VoiceOver order). Generic over `Actions: View`. The action buttons are fed into **`ContentUnavailableView`'s own `actions:` slot** (not a sibling VStack) so the system owns their layout, spacing, and VoiceOver ordering.
- Three init surfaces, shaped like CUV's own (unlabeled `_ title` first, then `systemImage:`, `description: String? = nil`): the designated `@ViewBuilder actions:` init does **NOT** force a style — caller owns the treatment, mirroring CUV's own `actions` slot; the no-action convenience is `where Actions == EmptyView` (the EmptyView-convenience rule in `Conventions.md`); the `action: Action` convenience is `where Actions == IMEmptyStateActionButton` and renders the single button with `.buttonStyle(.imPrimary)` **forced** + `.fixedSize(horizontal: true, vertical: false)`. No `AnyView` anywhere in the public surface.
- `IMEmptyStateActionButton` follows the StringLabel visibility norm: public type (so the constraint can name it), internal `action` property and init, only `body` public.
- The payload is top-level `IMEmptyStateAction` (title + optional systemImage + `action` closure, mirroring `Button(_:systemImage:action:)`) with a nested `public typealias Action = IMEmptyStateAction`, so call sites keep spelling `IMEmptyState.Action` / `.init(…)` — a nested type of the generic `IMEmptyState` couldn't be named without its type argument (the `IMTagTint` pattern in `Conventions.md`). It follows the canonical action-payload stance: a `public struct … : Sendable` whose `public let action: @MainActor () -> Void` closure runs from a button tap (same shape and closure name as `IMAlert.Action` / `IMSwipeAction`; see `Conventions.md`).

## ProgressView styles — `ProgressView.swift`
- `.imSpinner` — centered `.circular` spinner + caption label below, wrapped in `.imCard()` for full-screen loading. `.imSpinner(compact: true)` drops the card so it composes inline inside an existing card.
- `.imBar` — `IMBarProgressViewStyle`. Linear determinate bar, **6pt track** (deliberately thinner than any spacing token so it reads as an indicator). Renders `configuration.label` as title with `configuration.currentValueLabel` trailing, bar below = separator track + `Color.accentColor` fill via `GeometryReader * fractionCompleted`. NOTE: this is a **full-bleed `Surface.primary` row, NOT card-framed** (unlike `.imSpinner`, which wraps itself in a card), padded with the row recipe `.imRowPadding()` (16 sides, 12 top/bottom, 64 minimum — `Layout.md`), so its title lines up with every other row. The fill follows the `imSurfaceStyle` nesting contract via the internal `imFlatRowSurface()` (`Layout.md`): painted on the page, skipped inside a `.imCard()` so the card's rounded corners show.

## Loading states — `.imShimmer()` + `IMSkeleton` (`Skeleton.swift`)
**`.imShimmer()` is the public shimmer modifier**, and the **preferred loading pattern is to shimmer the *real* view redacted** — `realView.redacted(reason: .placeholder).imShimmer()` — so the placeholder reuses the finished layout instead of a hand-maintained skeleton twin (one source of truth). `imShimmer()` runs the sweep over *any* content, masked to what it draws.
- `enum IMSkeleton` (the compose-primitives alternative, for a bespoke loading arrangement with no real view to redact): static builders `.rect(width:height:cornerRadius:)` (width default `.infinity`, height 14), `.circle(diameter:)` (40), `.text(lines:lineHeight:spacing:)` (3 lines / 12 / `tokens.spacing.sm`). Each `IMSkeleton.*` shape is a `IMTheme.separator` fill run through the **same one `.imShimmer()`** — there is a single shimmer implementation.
- Shimmer recipe: `IMTheme.separator` base + a white highlight band (peak opacity 0.55, `.plusLighter` blend so it brightens in both schemes) masked to the content, sweeping left→right every **1.2s**. Band width `max(40% of container, 60pt floor)`.
- **Reduce Motion:** under `\.accessibilityReduceMotion` `imShimmer` renders the content **static** — the overlay is empty and no `TimelineView` timer is created.
- **Bespoke recipe, deliberately NOT theme tokens** — the loading rhythm shouldn't drift when an app re-tunes motion/color. The recipe lives as `private static let`s on the non-generic `ShimmerModifier`, including the band `LinearGradient` itself (built once, not per frame).
- Driven by `TimelineView(.animation(paused:))`, NOT `withAnimation(.repeatForever)`: the timer is bound to view lifetime and stops when the content disappears; `repeatForever`/`CABasicAnimation` would keep running on the render server until cancelled. The `GeometryReader` sits **outside** the timeline, so each frame only recomputes the band offset. Phase is wall-clock (`timeIntervalSinceReferenceDate`), so every shimmer sweeps in step and a resumed one picks up in phase.
- **Scroll pause:** `.onScrollVisibilityChange(threshold: 0.001)` (attached outside the Reduce Motion branch) drives an `isOnScreen` `@State` that pauses the timeline once the shimmer is fully scrolled out of its scroll view. It starts `true` and only flips from the callback, so outside a scroll view the sweep always runs.
- **Double placement caveat:** the sweep is `sweep.mask(content)`, so while it runs the shimmered view is **instantiated twice** — `onAppear`/`.task`/`@State`/image loads happen in both copies. No single-copy construction keeps the look (`.sourceAtop`/`compositingGroup` or a layer shader change how the `.plusLighter` band composites over translucent content). Documented on `imShimmer()`: keep side effects outside the shimmered subtree. Under Reduce Motion the view exists once.
- Text block: **last line shortens to 60%** (only when `lines > 1`) so it reads as text, not blocks. One outer `GeometryReader` for the whole block (a per-line `GeometryReader` would force N independent layout passes); outer `.frame(height:)` constrains it. The full-width lines sit in an inner `VStack` under **one** `.imShimmer()` — pixel-identical to per-line sweeps because band geometry depends only on container width and the gradient is horizontal; the short last line keeps its own shimmer (narrower container ⇒ different band).

## See also
- `Overlays.md` — scene-root rule, `IMOverlayActivePreferenceKey`, Reduce Motion, drag-dismiss thresholds, `IMModalBackdrop`
- `Foundations.md` — motion springs, `IMSemantic` (`IMBanner.Style`), `Overlay` blur/scrim tokens, `neutralFill`
- `Layout.md` — the `.imCard` modifier `IMBanner` builds on
