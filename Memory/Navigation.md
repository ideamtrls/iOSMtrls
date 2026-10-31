---
scope: Navigation chrome — styled native panel pushes, toolbars, page indicators, and tabs
globs:
  - Sources/Navigation/**
keywords: [imPanel, imPanelChrome, IMPanelTitleBar, IMToolbar, IMToolbarButton, IMToolbarButtonSize, prominent, navigationDestination, IMPageIndicator, IMTabs, IMTab, IMTabsBuilder, pager, page dots, titleBarInsets]
updated: 2026-10-30
---

# Navigation

Chrome for moving between and within screens: panels (styled native navigation pushes), toolbars, page indicators, and tabs. Files live in `Sources/Navigation/`. Panels are NOT overlays — see `Overlays.md` for the scene-root rule that applies to the true overlays.

## Panels — styled native navigation pushes (`Panel.swift`)

A panel is a **styled native navigation push**, not a custom slide-in overlay. The package supplies only the chrome; the push/pop motion, the interactive finger-tracking edge-swipe-back, and Reduce Motion **all come from the system** — `Panel.swift` contains zero transition or animation code (the motion policy in action). Panels REQUIRE an enclosing `NavigationStack` (scenes own one at their root).

- **Internal `IMPanelTitleBar<Trailing>`**: a centered `.headline` title (ZStack optical-centering, the same trick as `IMToolbar`), a leading `IMToolbarButton(systemImage: "chevron.left")` back chip, and an optional trailing accessory slot sized to `IMToolbarChipMetrics.size` (36) so it aligns with the chip. The trailing accessory is stored as a **built view** (its builder runs in `init`), both in the title bar and in the private `IMPanelChromeModifier`, so `.imPanelChrome(title:trailing:)` takes a non-escaping `@ViewBuilder`. Padded by `tokens.titleBarInsets` (14/10) so it reads identically to `IMToolbar`. **Internal** — callers never build it directly (modifier-only doctrine).

Public API is all modifiers:
- **`.imPanelChrome(title:)`** (plus a `trailing:` accessory overload) styles a navigation destination as a panel: `.toolbar(.hidden, for: .navigationBar)` to drop the system bar, and a top `safeAreaInset` hosting `IMPanelTitleBar` whose back chip runs the destination's `\.dismiss` (popping the stack exactly like the system back button). **The chrome is transparent — it paints NO background of its own** (no page fill, no title-bar fill): the app's backdrop (a scene gradient, a pastel substrate, the plain page surface) runs uninterrupted behind the title bar and the status bar, and the destination supplies whatever fill it wants. There is no `showsBackground:` knob — nothing to opt out of.
- **`.imPanel(isPresented:title:content:)`** and the **preferred `.imPanel(item:title:content:)`** (each with a `trailing:` overload) are presentation sugar over `navigationDestination(isPresented:)` / `navigationDestination(item:)` that apply `.imPanelChrome` to the pushed content. The back chip and system swipe-back set the binding back to `false` / `nil`. **Prefer the `item:` form:** `navigationDestination(item:)` captures the item's value **at presentation**, so `title`/`content` are built from the captured value and can't blank out mid-pop the way an `isPresented` destination reading external scene state can. There is no back-drag strip and no bespoke slide animation — those concepts don't exist; the native push owns all of it.

## `IMToolbar` + `IMToolbarButton`

`Toolbar.swift`. Top action strip that floats over the page substrate like the panel's title bar (`IMPanelTitleBar`) — no fill, no hairline. Generic over `Leading`/`Trailing`/`Center`; the center is optically centered via a `ZStack` independent of edge-cluster widths. All three slots are stored as **built views** (`public let leading/trailing/center`; builders run in `init`, non-escaping). Eight inits, no `AnyView`:
- **Designated `init(leading:trailing:center:)`** — the only custom-center form; every slot is spelled out.
- **Title family (`Center == Text`)** — `title: String` (required, non-optional) renders `Text(title).font(.headline).foregroundStyle(IMTheme.Text.primary)`: `init(title:leading:trailing:)`, `init(title:trailing:)` (`Leading == EmptyView`), `init(title:leading:)` (`Trailing == EmptyView`), `init(title:)` (both empty).
- **No-title family (`Center == EmptyView`)** — `init(leading:trailing:)`, `init(trailing:)`, `init(leading:)`.
Absent edges default through `where Leading/Trailing == EmptyView` extensions (the `IMListRow` pattern). Padded by `tokens.titleBarInsets` (14/10) so it reads identically to the panel title bar. **Visual only** — taps inside slots stay with the caller's content.

`IMToolbarButton(systemImage:size: = .regular, role:accessibilityLabel:action:)` — `accessibilityLabel` is **required** (non-optional — there is no `nil → systemImage` fallback). Disabled state comes from SwiftUI's environment: callers apply `.disabled(_:)` exactly like `Button`, and the chip reads `@Environment(\.isEnabled)` (there is no `disabled:` parameter). The round surface chip: `IMTheme.Surface.primary` fill, the elevated treatment via the shared `.imElevatedSurface(Circle())` (fill casting `.imElevation(.low)` + dark-mode-only hairline — recipe in `Foundations.md`). `size: IMToolbarButtonSize` (`Sendable`) picks the scale, same fill/hairline/elevation recipe at both: **`.regular`** = 36×36 circle (`IMToolbarChipMetrics.size`) with an 18pt glyph (`IMToolbarChipMetrics.iconSize`) — the default toolbar/panel affordance; **`.prominent`** = a 60pt circle with a 30pt glyph, transport-control scale for a hero action (a media play/pause). The glyph color comes from the shared `IMTheme.controlForeground(enabled: !disabled, role:, semantic:)` cascade (see `Foundations.md`) so toolbar chips can't drift from the filled/ghost buttons: a disabled environment greys the glyph to `IMTheme.Icon.disabled` and stops taps; `role == .destructive` colors it `tokens.semantic.destructive`; otherwise `Text.primary`. One implementation shared by the toolbar *and* the panel back chip (`IMPanelTitleBar`) so chip affordances stay identical. For an icon-first button *inside* a card's action row use `IMCardButton` instead — it's deliberately flat (the surrounding `.imCard()` already supplies fill + shadow).

## IMPageIndicator (PageIndicator.swift)

Read-only dot strip: `IMPageIndicator(count: Int, currentIndex: Int)`. **No binding, no gesture** — purely reflects index.

`HStack(spacing: tokens.spacing.sm)` of `Capsule`s. Active dot = `activeDotWidth` **18** × `dotSize` **6** (3× the dot); inactive = 6×6. The strip height never changes (all dots are `dotSize` tall, only the active one elongates in width). Colors: active fill `IMTheme.Text.primary`; inactive `IMTheme.Text.secondary.opacity(0.35)` (`inactiveDotOpacity`). Width change animates on `clampedIndex` with `tokens.motion.resolved(modalSpring, reduceMotion:)` — the carousel's own paging curve — so the two settle in genuine lockstep (softened to `overlayFade` under Reduce Motion). `clampedIndex` uses the shared `imClampIndex(currentIndex, count:)` (`Collections/IndexClamp.swift`) — the same internal clamp `IMCarousel` uses. Has accessibility: `.accessibilityLabel("Page \(clampedIndex + 1) of \(max(count, 1))")`.

GOTCHA: the active-dot fill is **hardcoded to `IMTheme.Text.primary`** — it does not honor `.tint()`, so the active dot can't be recolored.

## IMTabs (Tabs.swift)

**In-page** content switcher (tab strip header + cross-fading content area) — explicitly **NOT a screen-level tab bar**; iOSMtrls uses `IMFloatingActionButton` + `IMActionsOverlay` for that role. `IMTabs<Selection: Hashable>(selection: Binding<Selection>) { ... }`.

Tabs are declared with a **result builder** (`@IMTabsBuilder`) so call sites read like SwiftUI; it supports `buildArray`/`buildOptional`/`buildEither` (for/if/else → conditional tab sets). Each `IMTab<Selection>: Identifiable` has `id` (matched against `selection`), a public `label: String?` (**`nil` for custom-label tabs** — no empty-string sentinel), plus an internal type-erased `labelView: AnyView` and internal `content: () -> AnyView` — **no `AnyView` in the public surface**; erasure is an internal detail. Two inits: string `label:` (the init bakes `.font(.subheadline.weight(.semibold))` into `labelView`) and a custom `@ViewBuilder` label (caller owns font; the custom-label init takes `content:` BEFORE `label:`, like `NavigationLink { } label: { }` — `IMTab(id:) { ... } label: { Label(...) }` — and sets the public `label` to `nil`). Content is stored as a **closure, not eager `AnyView`** — inactive tabs' trees never build; only the selected tab pays the cost (deliberately lazy, unlike the built-view slots elsewhere). `AnyView` boxing is the internal price of heterogeneous tabs in one array.

`body` renders the active tab via `ForEach` + `if tab.id == selection` with `.transition(.opacity)`, animated by `.animation(tokens.motion.resolved(contentSwapSpring, reduceMotion:), value: selection)` where private `contentSwapSpring` = `.spring(response: 0.28, dampingFraction: 0.86)` (quicker than snapSpring — a stationary fade that should settle just behind the underline). Keying the crossfade to `selection` (not to a tap-scoped `withAnimation`) means an EXTERNAL/programmatic selection change crossfades exactly like a tap. The whole thing sits on one flat `RoundedRectangle(cornerRadius: tokens.radius.lg)` surface (`IMTheme.Surface.primary`, no elevation), clipped so the strip's hairline doesn't escape the rounded edge.

The header `IMTabStrip` (private): equal-width cells (`.frame(maxWidth: .infinity)`), vertical pad `tokens.spacing.md`. Active label = `Text.primary`, inactive = `Text.secondary`. The underline is a `Capsule().frame(height: 1)` (`underlineHeight` = 1pt, deliberately independent of `IMTheme.hairlineWidth` so it never thins) drawn via **`matchedGeometryEffect(id: "underline", in: underline)`** so it animates across the strip. Tapping a cell sets selection with a **plain assignment**; the strip carries a single `.animation(tokens.motion.resolvedOrNil(snapSpring, reduceMotion:), value: selection)` as the sole authority for the underline slide, so tap and programmatic selection animate the underline identically (the underline + content thus move under one deliberate relationship — content settles just behind). Under Reduce Motion the resolver returns `nil` so the underline repositions instantly while the content still crossfades — "crossfade only." A full-width bottom `IMTheme.separator` hairline (`hairlineWidth`) separates strip from content; the 1pt underline sits on top of it.

## See also
- `Foundations.md` — `titleBarInsets`, motion tokens (`snapSpring`, `modalSpring`, `selectionFade`), `neutralFill`, `hairlineWidth`
- `DataDisplay.md` — the shared collection contract (`@IMTabsBuilder` vs `id:` key paths, binding vs event outputs)
- `Overlays.md` — scene-root attachment rule (panels are exempt)
- `Actions.md` — `IMIconButton`, the sibling of `IMToolbarButton`
