---
scope: The XcodeGen-driven demo catalog app — the ComponentEntry registry, per-component Pages, the ComponentPage scaffold, catalog helpers, and project generation.
globs:
  - Demo/**
keywords: [Demo, catalog, ComponentEntry, CatalogRegistry, ComponentPage, ComponentSection, Pages, catalogGroup, catalogFlatDemo, widgetCatalogPair, catalogSwatch, catalogSpacingChip, SceneCarouselBand, EntryTileGrid, tileTitle, storybook, XcodeGen, project.yml, app icon, one-file, token discipline]
updated: 2026-10-30
---

# Demo

The `Demo/` target is a data-driven catalog app: a flat registry of `ComponentEntry` values, one section per catalog grouping (components are drawn from several `Sources/` directories), where adding a component to the catalog touches exactly one file.

## Registry pattern — one file to add a component

The whole catalog is a single flat array, `CatalogRegistry.all` (in `Demo/Sources/Catalog/ComponentEntry.swift`). It concatenates one per-section array from each `Pages/` file:

```swift
enum CatalogRegistry {
    @MainActor static let all: [ComponentEntry] =
        ScreensPages.entries + FoundationsPages.entries
        + FramesPages.entries + ListsPages.entries
        + ButtonsPages.entries + TextInputsPages.entries
        + PickersPages.entries + OverlaysPages.entries
        + ContentPages.entries + CollectionsPages.entries
    static func entries(in section: ComponentSection) -> [ComponentEntry] {
        all.filter { $0.section == section }
    }
}
```

Each catalog page is a `View` struct that declares its own entry next to its stories:

```swift
struct IMTextFieldPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imTextField", section: .textInputs, title: "Text Field",
        intro: "Single-line text input…"
    ) { IMTextFieldPage() }   // trailing @ViewBuilder builds the page
    var body: some View { ComponentPage(entry: Self.entry) { /* stories */ } }
}
```

At the bottom of each `Pages/` file, an enum lists that section's entries **in display order**:

```swift
enum TextInputsPages {
    @MainActor static let entries: [ComponentEntry] = [
        IMTextFieldPage.entry, IMSecureFieldPage.entry, /* … */
    ]
}
```

**To add a component:** in the one relevant `Pages/<Section>.swift` file, write the `*Page` struct (with its `static let entry`), then append `MyPage.entry` to that file's `entries` array. Nothing else changes — `CatalogRegistry` and navigation pick it up automatically. The registry symbol is **`CatalogRegistry`** (an `enum`, all `@MainActor`).

`ComponentEntry` is `Identifiable, Hashable` keyed on `id` (a stable string). Fields: `id`, `section`, `title`, `tileTitle?`, `subtitle?`, `intro`, `systemImage?`, and a type-erased `makeView: @MainActor () -> AnyView`. `tileTitle` is the compact, ideally one-word label the home grid shows on each launcher tile (e.g. "Floating Action Button" → "FAB"); it falls back to `title` when nil, so single-word components leave it unset. **Every entry sets `subtitle` (a one-line pitch) and `systemImage`** — Scene cards on the root render icon + title + subtitle; component tiles render icon + `tileTitle`/`title` (subtitle unused on tiles but still required for consistency). Navigation in `ContentView.swift` routes through one `open(_:)` function: **component pages push** onto the catalog's `NavigationPath` via `navigationDestination(for: ComponentEntry.self)` (there is no per-section list page), while **`.screens` entries present as a `fullScreenCover(item:)`** — a scene owns its own `NavigationStack`, which a `fullScreenCover`'s fresh presentation context makes legal (the nesting mechanism is detailed in `DemoScenes.md` under Scene rules → Navigation architecture), so scenes read as the real apps they demo. The root and every pushed component page title the nav bar **"iOSMtrls Components"**; the per-component name shows only as the page's in-body `catalogCategoryHeader`. (Scenes carry no nav chrome at all; see `DemoScenes.md`.)

## Sections and the Pages files

`ComponentSection` (in `ComponentSection.swift`) is a `String, CaseIterable` enum. Each case maps 1:1 to a `Pages/*.swift` file whose trailing enum is `<Name>Pages`. The catalog's sections are its own grouping and do not mirror the `Sources/` directories one-to-one — the table's "Source dirs" column names where each section's components live. **Three deliberate exceptions:** `IMPageHeader` and `IMSectionHeader` (which live in `Sources/Foundations/`) are demoed on the Foundations **Typography** page, not as Content tiles — they're typographic, and standalone "Page"/"Section" tiles would read as catalog structure rather than components; `.imSelectionCheck` (`Sources/Selection/SelectionMark.swift`) is demoed as the Pickers **Selection Check** page (tile "Select") — it reads as a selection control, not display content; and `IMBackdropBlur` (`Sources/Overlays/BackdropBlur.swift`) is demoed as the Content **Backdrop Blur** page (tile "Blur") — it's a read-only visual treatment, not an attention-taking presentation, so it reads as display content rather than an overlay. Foundations has two pages: **Theme** (color swatches + spacing/radius chips + the elevation scale) and **Typography** (chrome-free by design: `ComponentPage(entry:showsTitle: false)` hides the scaffold title and there are NO `catalogGroup` headers — just one `IMPageHeader("Page Header")` + one `IMSectionHeader("Section Header")` specimen pair whose strings name the component they render, then the bare type ramp title→caption2 largest-to-smallest, largeTitle and callout omitted since nothing in the kit uses them). The runtime `.imTokens { … }` override layer and `imCrossfade` carry no catalog page — the package `///` doc comments are their documentation.

| Section case | Source dirs | Pages file | `<Name>Pages` enum |
|---|---|---|---|
| `.screens` | — (Scenes) | `Pages/Screens.swift` | `ScreensPages` |
| `.foundations` | `Foundations/` | `Pages/Foundations.swift` | `FoundationsPages` |
| `.frames` | `Layout/`, `Navigation/` (Panel, Toolbar) | `Pages/Frames.swift` | `FramesPages` |
| `.lists` | `Lists/` | `Pages/Lists.swift` | `ListsPages` |
| `.buttons` | `Actions/` | `Pages/Buttons.swift` | `ButtonsPages` |
| `.textInputs` | `Inputs/` (text inputs) | `Pages/TextInputs.swift` | `TextInputsPages` |
| `.pickers` | `Inputs/` (date, color, toggle, slider, stepper), `Selection/` (segmented, menu, selection check) | `Pages/Pickers.swift` | `PickersPages` |
| `.overlays` | `Overlays/`, `Feedback/` (banner, toast, loading) | `Pages/Overlays.swift` | `OverlaysPages` |
| `.content` | `DataDisplay/`, `Feedback/`, `Selection/` (calendar), `Layout/` (divider), `Lists/` (LabeledContent), `Overlays/` (backdrop blur) | `Pages/Content.swift` | `ContentPages` |
| `.collections` | `DataDisplay/` (card stack, carousel), `Selection/` (chip group), `Navigation/` (page indicator, tabs) | `Pages/Collections.swift` | `CollectionsPages` |

Case order is **curated root-screen order** (it does not follow the table's row order): screens, foundations, textInputs, buttons, content, pickers, frames, overlays, lists, collections — `.screens` leads (the big-picture pitch), then foundations + display content, then interactive controls, then structural surfaces, then list/collection containers. Per-section entry order in each file's `entries` array is flagship-first, EXCEPT Lists which is paired: Row, Reorderable Row, Card, Reorderable Card (see below).

Section order on the root screen comes from `allCases`; per-section order from each file's `entries` array. The root screen (`CatalogRoot` in `ContentView.swift`) renders each section as a `IMSectionHeader` plus: for `.screens`, a **`SceneCarouselBand`** — a `IMCarousel` of wide scene cards (icon top-left, title + one-line subtitle at bottom, 140pt tall, shadowless via `.imCard(elevation: .none)` + an explicit `.imHairline` for light-mode definition) with a `IMPageIndicator` under it; for every other section, an **`EntryTileGrid`** — a `LazyVGrid` of `IMActionGridButton` tiles, 3 columns by default with a `columns:` param; **Lists renders 2-wide** (row + its reorderable variant on line one, card + its variant on line two, the Swipeable Row tile trailing on line three) (icon + `tileTitle`, dogfooding the component, shadowless via the button's own `elevation: .none` param). The `.screens` header is special-cased to read "Scenes"; tapping any card/tile routes through `ContentView.open(_:)` — pages push via the shared `NavigationPath`, scene cards present their full-screen cover.

## ComponentPage scaffold

`ComponentPage<Content>` (`ComponentPage.swift`) is the shared chrome for every primitive page: outer `ScrollView`, `Surface.page` background, and a `catalogCategoryHeader(entry.title)` — a **`IMPageHeader`** (the catalog's structural headers are all iOSMtrls components: `IMPageHeader` for the page title, `IMSectionHeader` for group titles) — then the caller's stories. `showsTitle: Bool = true` suppresses the scaffold title for pages whose content IS header typography (only the Typography page uses `showsTitle: false`). `entry.intro` is metadata only and is not displayed. It adds the **storybook light/dark toggle** as a `.topBarTrailing` toolbar button that cycles `schemeOverride` (nil → opposite of system → nil) and applies `.preferredColorScheme`, so any component can be inspected in both modes without leaving the page.

Gotcha: overlay-presenting pages (IMBanner, IMToast, IMSheet, …) attach their overlay modifier to the `ComponentPage` **outside** the content slot, so the overlay scopes to the full pushed page rather than the stories block. The Panel page (`Frames.swift`) demos the native-push API by calling `.imPanel(isPresented:title:)` — which works because the catalog root is itself a `NavigationStack`, so the demo pushes onto it. The Toast page has an "Anchor" story alongside its default. The Backdrop Blur page (tile "Blur") shows the same `IMRemoteImage` photo crisp ("Default") and under an `IMBackdropBlur` overlay ("Blurred") so the effect reads side-by-side; `imPausedBackdrop` has no catalog page (the Gallery detail panel is its living demo).

## Helpers (`Helpers.swift`)

All `@MainActor` (SwiftUI views are MainActor-isolated under Swift 6) and `@ViewBuilder`; access is left implicit (internal) — the Demo is one app target, so `public` on these would be inert. The scenes' instant tab-bar-style root swap is the package's `imInstantSwitch` (`Tokens/Motion.swift`), not a Demo helper.
- `catalogGroup(title:content:)` — section block: inset `IMSectionHeader` + flush content (sections decide their own horizontal padding). Every demo group on a primitive page is a `catalogGroup`; there is no code-snippet disclosure.
- `catalogFlatDemo(padding:content:)` — a full-bleed `Surface.primary` strip (no `.imSurfaceStyle(.flat)` applied — widgets are flat by nature and need no override). **`padding` defaults to zero insets (`EdgeInsets()`)** — widgets self-pad horizontally, so the flat strip sits flush to the screen edges and the common call is just `catalogFlatDemo { … }`; pass explicit insets only for the rare widget that wants breathing room. Backs the "Flat" group.
- `widgetCatalogPair(flat:card:)` — emits the **canonical Flat+Card two-group block** in one call: a `catalogGroup("Flat") { catalogFlatDemo { flat() } }` then a `catalogGroup("Card") { card().imCard().padding(.horizontal, .lg) }`. Takes the flat and card widgets as **separate builders** so each keeps its own state binding (dragging the flat slider must not move the card one). This is the byte-identical block every text-input and row-picker page opens with — used across `TextInputs.swift` (×4), `Pickers.swift` (×6), and the `Content.swift` Calendar page (11 call sites total).
- Swatch/chip helpers all fill with theme tokens: `catalogSwatch` (strokes its color chip with `IMTheme.separator` at `IMTheme.hairlineWidth` so it defines against the page), `catalogSpacingChip` (fills its bar with `IMTheme.Semantic.info`), `catalogRadiusChip`, `catalogElevationChip`, `catalogTypeRow` (resolves live font name + pt size via `UIFont.preferredFont(forTextStyle:)`).

**Token discipline in Pages:** the `Pages/*.swift` files use `IMTheme.Text.secondary` (never a raw `.secondary`) for supporting copy and `IMTheme.Semantic.*` (e.g. `IMTheme.Semantic.destructive`) for semantic tints, so the catalog dogfoods the package's own tokens rather than SwiftUI defaults.

Catalog pages carry **no "Playground" group** and **no "Show code" toggle** — each component is shown as plain `catalogGroup` blocks, not driven by live knobs.

**Group-title + caption conventions (enforced across all Pages):** `catalogGroup` titles are short structural noun labels ("Default", "Sizes", "States", "Variants", "Flat", "Card", "Nested", "Badges") — never interaction instructions ("Hold to lift, then drag"), never sentences ("Zero hides the badge"), never dot-separated enumerations ("Sizes · small · medium · large"). A page's single basic demo group is titled "Default". Prose captions explaining rationale or API usage are banned from pages — that content lives in the package's `///` doc comments. The only in-group text allowed: tiny variant legends ("sm · AB", "count: 0", "3 pages"), live state readouts ("Selected: …", "Last result:"), and a one-line gesture hint on gesture-driven components (`.font(.caption)` + `Text.secondary`, e.g. "Long-press a card, then drag to reorder.").

**Size ordering:** whenever one object is shown at multiple sizes — avatar sizes, icon-button sizes, the spacing/radius token chips, elevation chips — arrange **largest → smallest** (e.g. avatars lg→md→sm, spacing xxl→xs, elevation medium→low→none). Package `#Preview` blocks follow the same order. Avatar shapes order roundest → squarest: circle, then squares lg→md→sm.

**Widget page structure (canonical pattern for inputs and row pickers):** exactly two groups, **flat first, card second** — **"Flat"** (`catalogFlatDemo`, zero insets, since the widgets self-pad horizontally) then **"Card"** (inputs AND row pickers stacked inside a bare `.imCard()` — no `padding:`, both self-pad and pin to `rowMinHeight`). These byte-identical pages emit the pair through the shared `widgetCatalogPair(flat:card:)` helper rather than re-spelling the two `catalogGroup`s. `TextInputs.swift` (including the Search Field page) and the row-widget pages in `Pickers.swift` follow this structure (Segmented Control, not a row widget, has a single "Default" group; the Content section's Calendar page shows `IMCalendar` in the same Flat-then-Card pair since the widget is flat by nature), matching the "Flat"/"Card" pair the Disclosure page in `Frames.swift` opens with (it adds a third "Nested" group). The Card page in `Frames.swift` has a nested demo titled "Nested". The Lists section has five pages mirroring the five `Sources/Lists/` types, ordered Row, Reorderable Row ("Reorder"), Card, Reorderable Card (tile "Move"), Swipeable Row (tile "Swipe") so the 2-wide root grid pairs each shape with its reorderable variant, the swipe tile trailing. Row and Swipeable-Row pages stack `IMListRow`s in a plain `VStack(spacing: 0)` with **no interleaved `IMDivider`s** — the bare-stack treatment (dividers are shown on the Sheet/other pages, not the list-row pages).

## XcodeGen workflow

`Demo/project.yml` is the **tracked source of truth**. `Demo/Demo.xcodeproj` is **gitignored and generated** — never hand-edit it. After adding/removing files under `Demo/Sources`, regenerate:

```
cd Demo && xcodegen generate && open Demo.xcodeproj
```

The build/run workflow and `project.yml` facts (deployment target, signing, bundle id, device family, local-package dependency) live in `Build.md`.

**App icon:** `Demo/Sources/Assets.xcassets` holds the `AppIcon.appiconset` — an appearance-aware set of three 1024×1024 PNGs: `iOS-Light.png` (default/light), `iOS-Dark.png` (dark), and `iOS-Tinted-Dark.png` (tinted), wired via the `luminosity` appearances in `Contents.json`. XcodeGen emits `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` for the app target by default and picks the catalog up from the `Sources` tree automatically, so no `project.yml` change is needed. To swap the icon, replace the three 1024×1024 PNGs (the Light variant should be opaque; Dark/Tinted variants may carry alpha).

## See also
- `DemoScenes.md` — the five realistic scenes (Social, NowPlaying, Gallery, Calendar, Auth) and the scene rules they share.
- `Build.md` — building/running the package and Demo (XcodeGen, simulators).
