---
scope: The demo catalog app — the split-view browser, CatalogCategory/ComponentEntry registry, the ComponentPage scaffold (preview, playground, examples with source-region code, parameters, accessibility, related), stage layouts, the overlay demo host, inspection controls, debug launch arguments, the app icon, and the recipe for adding a component page.
globs: [Demo/Sources/App/CatalogRoot.swift, Demo/Sources/App/DemoApp.swift, Demo/Sources/App/Inspection.swift, Demo/Sources/Catalog/Scaffold/CatalogCategory.swift, Demo/Sources/Catalog/Scaffold/CodeBlock.swift, Demo/Sources/Catalog/Scaffold/ComponentEntry.swift, Demo/Sources/Catalog/Scaffold/ComponentPage.swift, Demo/Sources/Catalog/Scaffold/Example.swift, Demo/Sources/Catalog/Scaffold/LaunchOptions.swift, Demo/Sources/Catalog/Scaffold/OverlayDemoLauncher.swift, Demo/Sources/Catalog/Scaffold/Playground.swift, Demo/Sources/Catalog/Scaffold/Reference.swift, Demo/Sources/Catalog/Scaffold/SourceRegions.swift, Demo/Sources/Catalog/Pages/**, Demo/Sources/Assets.xcassets/AppIcon.appiconset/Contents.json, Demo/Sources/Assets.xcassets/AppIcon.appiconset/iOS-Dark.png, Demo/Sources/Assets.xcassets/AppIcon.appiconset/iOS-Light.png, Demo/Sources/Assets.xcassets/AppIcon.appiconset/iOS-Tinted-Dark.png, Demo/Sources/Assets.xcassets/Contents.json, Demo/Sources/Info.plist]
keywords: [Demo, catalog, CatalogRoot, NavigationSplitView, sidebar, searchable, CatalogCategory, ComponentEntry, CatalogRegistry, InputsPages, TextInputsPages, RowControlsPages, ShowcasePages, ComponentPage, ExampleGroup, Example, ExamplePair, StagePair, flat and card pair, Surfaces group, example region, "// example:", "// end example", missing example region, page traps on open, SourceRegions, "#filePath", folder reference, CodeBlock, Playground, PlaygroundRow, CodeBuilder, imRowPadding, hand-built rows, FoundationsSupport, FoundationsRowTable, foundationsStrip, swiftLiteral, ComponentParameter, ParameterTable, AccessibilityNote, RelatedLinks, openEntry, Stage, StageLayout, floating, fullBleed, wide, fill, pageGutter, flat code region, leading icon column, no stage box, PageSection, OverlayDemoLauncher, catalogAutoPresent, catalogTarget, IMOverlayActivePreferenceKey, InspectionMenu, SceneAppearanceButton, catalogInspection, AppStorage, LaunchOptions, catalogEntry, catalogScrollTo, catalogPresent, catalogShowsCode, shopFillsCheckout, Showcase, URLCache, XcodeGen, project.yml, Info.plist, app icon, adding a component page]
updated: 2026-11-03
---

# Demo

`Demo/` is the catalog app: a searchable sidebar of every component grouped by category, a documentation page per component (live preview, playground, examples with their exact code, parameters, accessibility notes, related links), and the six Showcase scenes. It dogfoods the library wherever a library piece fits.

## Where things live

`Demo/project.yml` defines the target (see "XcodeGen workflow"). Everything else is under `Demo/Sources/`:

| Path | What lives there | Who edits it |
|---|---|---|
| `App/DemoApp.swift` | `@main`; sizes `URLCache.shared` (32 MB memory / 256 MB disk) at launch; `CatalogRoot().catalogInspection()` | shared |
| `App/CatalogRoot.swift` | `CatalogRoot` (`NavigationSplitView` browser, Showcase presentation) and the private `CatalogSidebar`, `CatalogRow`, `CatalogWelcome` | shared |
| `App/Inspection.swift` | inspection settings (`InspectionKey`, `InspectionAppearance`, `InspectionTextSize`, `InspectionLayoutDirection`), `.catalogInspection()`, `InspectionMenu`, `SceneAppearanceButton` | shared |
| `Catalog/Scaffold/` | `CatalogCategory.swift`; `ComponentEntry.swift` (`ComponentEntry`, `CatalogRegistry`); `ComponentPage.swift`; `Example.swift` (`ExampleGroup`, `Example`, `ExamplePair`, `StagePair`, `StageLayout`, `Stage`, `PageSection`, `\.catalogTarget`); `OverlayDemoLauncher.swift` (`OverlayDemoLauncher`, `catalogAutoPresent`); `SourceRegions.swift`; `CodeBlock.swift`; `Playground.swift` (`Playground`, `PlaygroundRow`, `CodeBuilder`, `String.swiftLiteral`); `Reference.swift` (`ComponentParameter`, `ParameterTable`, `AccessibilityNote`, `AccessibilityNotes`, `RelatedLinks`, `ShowcaseGlyph`, `Text(markdown:)`, `OpenEntryAction`, `\.openEntry`); `LaunchOptions.swift` | shared |
| `Catalog/Pages/<Category>/` | one `<Category>Pages.swift` (the category's `entries`) + one `<Name>Page.swift` per component | that category only |
| `Catalog/Pages/Inputs/` | as above, except `InputsPages.entries` is `TextInputsPages.entries + RowControlsPages.entries`, so its pages list in `TextInputsPages.swift` or `RowControlsPages.swift` | Inputs only |
| `Catalog/Pages/Foundations/FoundationsSupport.swift` | the token-specimen helpers for Foundations previews and playgrounds (never inside a region): `FoundationsSwatch`, `FoundationsRowTable`, `foundationsStrip()`, `FoundationsSpacingChip`, `FoundationsRadiusChip`, `FoundationsElevationChip`, `FoundationsTypeRow` | Foundations only |
| `Catalog/Pages/Showcase/ShowcasePages.swift` | the six scene entries, in sidebar order: Social (`socialScene`), Music (`musicScene`), Photos (`photosScene`), Calendar (`calendarScene`), Shop (`shopScene`), Account (`accountScene`) | shared |
| `Catalog/Scenes/` | the six scenes (`DemoScenes.md` and each `Scene<Name>.md`) | scene work only |
| `Assets.xcassets/AppIcon.appiconset/` | the app icon (see "XcodeGen workflow") | shared |
| `Info.plist` | written by XcodeGen from `project.yml`'s `info:` block; edit the YAML, not the plist | shared |

Category folders: `Foundations`, `Actions`, `Inputs`, `Selection`, `Navigation`, `Layout`, `Lists`, `Feedback`, `Overlays`, `DataDisplay`. Each folder owns its `<Category>Pages.swift`, so a category's pages never touch a file outside its folder. `FoundationsRowTable(_ title:)` draws each subview as a `.imRowPadding()` row, `IMDivider(inset: IMTheme.Spacing.lg)` between, on an edge-to-edge `Surface.primary` strip (`.fullBleed`), with an optional `IMSectionHeader` title above: the Motion token table, the Typography ramp, and the Color swatch groups. `foundationsStrip()` pads a specimen by the gutter on the same strip (the Spacing, Page Header, and Section Header previews).

## Browsing — `CatalogRoot`

- `NavigationSplitView`: sidebar column + detail column; collapses to a stack on iPhone (`preferredCompactColumn`).
- **Sidebar** (`CatalogSidebar`): `List(selection:)` with one `Section` per `CatalogCategory` that has matching entries, headed by `IMSectionHeader(category.title)` as the `Section`'s custom `header:` view — its explicit font, color, and `.textCase(nil)` override the list's own header styling, so the category headers (Foundations, Actions, …) match the page section headers exactly; only the placement (the native header inset) is the list's. Component rows are `NavigationLink(value: entry.id)` — they drive the split view's selection (highlight on iPad, push with chevron on iPhone). Rows (`CatalogRow`) show the entry's SF Symbol, full title, and one-line summary (one line, truncating). Native list chrome on purpose: the sidebar is navigation, not a component demo.
- **Search**: `.searchable(placement: .sidebar)`; `ComponentEntry.matches(_:)` checks title, summary, category name, and keywords (`localizedStandardContains`). No matches → `IMEmptyState("No Results", …)` overlay.
- **Detail**: a `NavigationStack(path: [ComponentEntry])` whose root is the selected entry's page (`.id(entry.id)`), or `CatalogWelcome` (an `IMEmptyState`) when nothing is selected. Changing the selection clears the path.
- **Showcase**: the last sidebar section. Its rows are `Button`s (trailing `ShowcaseGlyph`, an expand arrow, instead of a chevron) that present the scene with `.fullScreenCover(item:)`, re-applying `.catalogInspection()` inside the cover. A scene owns its own `NavigationStack`, which only a fresh presentation context allows; the scene's FAB Exit tile dismisses it.
- **`openEntry`** (`EnvironmentValues.openEntry`, an `OpenEntryAction` set by `CatalogRoot`): Showcase entry → present full-screen; component entry → push onto the detail path. Related links and Showcase rows call it.
- Toolbar: every `ComponentPage` and the welcome state carry `InspectionMenu` (`.topBarTrailing`); on iPhone the sidebar carries it too.

## Registry

- **`CatalogCategory`** (`Scaffold/CatalogCategory.swift`): `foundations, actions, inputs, selection, navigation, layout, lists, feedback, overlays, dataDisplay, showcase` — case order is sidebar order. Each has `title` ("Data display" — sentence case, like the section headers) and `systemImage`. `entries` switches to the category's `<Category>Pages.entries`.
- **`ComponentEntry`** (`Scaffold/ComponentEntry.swift`): `id`, `category`, `title` (full component name, no abbreviations — also the nav title), `summary` (one line), `systemImage`, `keywords`, `related` (entry ids), and a `@ViewBuilder page:` builder (stored type-erased; `entry.page()` builds it). `Identifiable, Hashable` on `id`.
- **Id convention**: lowerCamelCase of the title — "Button Styles" → `buttonStyles`, "Floating Action Button" → `floatingActionButton`, Showcase scenes take a `Scene` suffix so they never collide with a component ("Calendar" scene → `calendarScene`, "Photos" → `photosScene`, "Music" → `musicScene`, "Shop" → `shopScene`). `related` ids are plain strings: `RelatedLinks` skips any id with no registered entry, so a typo silently drops the link.
- **`CatalogRegistry`** (`@MainActor enum`): `all` (every category's entries in order) and `entry(id:)`. Debug asserts catch an entry listed under the wrong category and duplicate ids.

## The page scaffold — `ComponentPage`

`ComponentPage(entry, parameters:, accessibility:, previewLayout:) { preview } playground: { … } examples: { … }` (the playground-less overloads omit `playground:`; `previewLayout` is a `StageLayout`, default `.floating`). A component that lives flat or in a card previews both: `ComponentPage(entry, parameters:, accessibility:) { flat } card: { card } playground: { … } examples: { … }` makes the Preview a `StagePair`. Builders run in `init`; the page holds no state. Top to bottom, in a `ScrollView` on `IMTheme.Surface.page`, content capped at 720 pt wide (iPad) and centered:

1. **Title + summary** — nav title `entry.title` (large); `entry.summary` in `.title3` secondary, then a `Label(category.title, systemImage:)` footnote.
2. **Preview** — the default setup on a `Stage(previewLayout)`, or the flat + card `StagePair`.
3. **Playground** — optional (`Playground`).
4. **Examples** — the `examples` slot: `ExampleGroup`s of `Example`s and `ExamplePair`s, in one block with `.id("examples")` that keeps the page's `.xxl` section rhythm.
5. **Parameters** — `ParameterTable` (hidden when empty).
6. **Accessibility** — `AccessibilityNotes` (hidden when empty).
7. **Related** — `RelatedLinks(ids: entry.related)` (hidden when none resolve).

Building blocks (`Scaffold/`):
- **`PageSection(title) { }`** — `IMSectionHeader` over content, both inset by the page gutter (`StageLayout.pageGutter`, `.lg`), `.id(title.lowercased())`. Preview/Playground/Parameters/Accessibility/Related and every `ExampleGroup` use it, so all section headers look alike — sentence case, semibold callout, secondary gray (Preview, Playground, Variants, States, …, Parameters, Accessibility, Related). Titles are written in sentence case; the header renders them as written. It sets `\.catalogTarget` to its lowercased title for its content (`preview`, `playground`, a group), the id `-catalogPresent` matches.
- **`Stage(layout) { }`** — the component placed directly on the page per its `StageLayout` (below), with no frame around it. Surfaces (buttons, cards) sit bare, the way an app places them; flat widgets (rows, inputs, pickers) get their container (`.imCard()`, `IMSection`, a `Surface.primary` strip) inside the example code itself.
- **`ExampleGroup("Variants") { }`** — a `PageSection` of examples, `.xl` apart.
- **`Example("Title", layout:) { }`** — title (`.subheadline` semibold), the live content placed per `layout` (default `.floating`), then a **Code** `DisclosureGroup` styled `.imCard` that follows the demo's presentation (`ExampleBody`): under a `.floating` or `.wide` demo it sits `.md` below as a card of its own within the gutters; under a flat region (`.fullBleed`, `.fill`, `StageLayout.isFlatRegion`) it is a flat, full-bleed `Surface.primary` region attached directly below the demo — a full-width `IMDivider()` between them, no gap, corners, or shadow — the same style demoted with `.imSurfaceStyle(.flat)`. The package animates the reveal in both forms. Collapsed by default. `.id(title.lowercased())`; sets `\.catalogTarget` to its title for its live content.
- **`ExamplePair("Title") { flat } card: { card }`** — one setup shown both ways an app places it, each half an ordinary example with its own region and Code disclosure (flat and attached under the Flat half, a card under the Card half): a footnote-semibold secondary **Flat** label over the `flat` content at `.fullBleed`, then a **Card** label over the `card` content at `.floating`, `.lg` apart under the optional title. The content brings its own container — `.background(IMTheme.Surface.primary)` in the flat region (none for a component that paints that fill itself, like `.imBar`), `.imCard()` in the card one — so the shown code is what runs. Region ids are `<Title> / Flat` and `<Title> / Card`; an untitled `ExamplePair { … } card: { … }` (a page's one plain setup) uses `Flat` and `Card`. Each half carries a lowercased `.id` and a `\.catalogTarget` of its region id; a titled pair also ids itself with its lowercased title.
- **`StagePair`** — the Preview form of the pair (same labels and placements, no code), built by `ComponentPage(…) { flat } card: { card }`.
- **`CodeBlock(code)`** — "Swift" caption, a Copy button (`.imGhost`, copies to `UIPasteboard`, success haptic, "Copied" for 1.5 s), and the code in `tokens.typography.code` (monospaced `.footnote`), selectable, in a horizontal `ScrollView` that bleeds to the edges of its card or flat region; always left-to-right.
- **`ParameterTable`** — stacked rows on compact width (name, type, purpose, "Default …"), a four-column `Grid` (Name · Type · Default · Purpose) on regular width, in a bare `.imCard()`. Each parameter follows the row rule: a stacked entry is padded with `.imRowPadding()` with `IMDivider(inset: IMTheme.Spacing.lg)` between; grid cells each carry `IMTheme.rowVerticalPadding` top and bottom (`rowCell()`) and the grid the 16 pt sides.
- **`AccessibilityNotes`** — icon column + topic + note per row, each padded with `.imRowPadding()`, `IMDivider(inset: IMTheme.Spacing.lg)` between, in a bare `.imCard()`.
- **`RelatedLinks`** — chevron `IMListRow`s (Showcase targets show `ShowcaseGlyph`), `IMDivider`s between, in a bare `.imCard()` (no clip — rows in a card paint no fill of their own, so the corners stay round); taps call `openEntry`.
- Parameter purposes and accessibility notes render inline Markdown (`Text(markdown:)`), so `` `code` `` spans show monospaced.

### Stage layouts — `StageLayout`

**The demo rule:** a demo is never inside a box — no hairline frame, no outlined or transparent container. Every demo (the Preview, the Playground's live preview, every example) is EITHER **(a) a flat region**, full-bleed and edge to edge, on `Surface.primary`, OR **(b) content floating directly on the page background** within the page gutters — cards, filled buttons, chips, and other self-surfaced components with nothing around them; flat content that isn't a surface goes in a card via `.imCard()`. Text inside a demo sits on a surface (`Surface.primary` strip or a card), never on bare page; the exceptions are a launcher's full screen and a field label or helper line beside a carded input (Field Label, Secure Field's mismatch line, Search Field's readout). A component that can live either flat or in a card shows both, as an `ExamplePair` (and a `StagePair` Preview); components that are cards by nature (Card, List Card, the filled button styles, Action Grid tiles, Toolbar chips) show the card form only, and strips that only live flat (Toolbar, Page Header, Section Header) show the flat form only, at `.fullBleed`.

Every stage takes a `StageLayout`:

| Layout | Placement | Use it for |
|---|---|---|
| `.floating` (default) | full width within the page gutters, centered, no padding | surfaces, and flat content wrapped in its `.imCard()` — option (b) |
| `.fullBleed` | widened past the gutters by `StageLayout.pageGutter` on each side, so it runs edge to edge of the screen (of the 720 pt column on iPad) | option (a): flat strips whose content carries `.background(IMTheme.Surface.primary)` — the Flat half of every pair. An example's Code attaches below as a flat region |
| `.wide` | widened past the gutters exactly like `.fullBleed` | a component that carries its own side insets and floats its own surfaces — the action grid's preview and examples (its tiles land on the gutters). An example's Code stays a card, like `.floating` |
| `.fill` | edge to edge like `.fullBleed`, on a `Surface.primary` band the scaffold paints, clipped to it | content that is itself a small screen — the FAB page's `SceneFrame` scenes and `HubStage`. The band is the screen; the framing view carries only a fixed height |

Pages pick it with `ComponentPage(…, previewLayout: .fill)`, `Playground(layout: .fill) { … }`, and `Example("Title string", layout: .fullBleed) { … }` (`ExamplePair` sets its halves itself) — never with negative padding or a frame around the demo. A demo's own container (`.background(IMTheme.Surface.primary)`, `.imCard()`) belongs to its content: in the region for an example, in the closure for a Preview.

### Screen-level overlays — `OverlayDemoLauncher`

`.imBanner`, `.imToast`, `.imLoadingOverlay`, `.imSheet`, `.imAlert`, and `.imActionsOverlay` cover the screen only on a scene-root view (`Overlays.md`), and an example sits inside a scrolling page. So every overlay example is a small private **screen** view whose root carries the real modifier, and its declaration is the example's code region:

```swift
Example("Success") {
    OverlayDemoLauncher { ProfileScreen() }
}
…
// example: Success
private struct ProfileScreen: View {
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Save Changes") { banner = IMBanner.Item(title: "Changes Saved", style: .success) }
            .buttonStyle(.imPrimary)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .imBanner(item: $banner)
    }
}
// end example
```

`OverlayDemoLauncher(_ title = "Try It") { screen }` (a page's Preview names it: `"Open Banner Demo"`) is an `.imSecondary` button that presents the screen in a `.fullScreenCover` on `Surface.page`, re-applying `.catalogInspection()`. A **Close Demo** `.imGhost` button sits in the top leading corner and disappears while any overlay is up — the launcher reads `IMOverlayActivePreferenceKey` with `overlayPreferenceValue`, the signal the FAB hub uses — so it never covers the overlay on show. Each presentation starts the screen with fresh state. The page holds no overlay state and no region carries a "put this on the root view" comment. Overlay playgrounds put a launcher in their stage: its screen is a private `PlaygroundScreen` built from the option `@State`, and the generated code is that whole screen struct, root modifier included. Async stand-ins live at file scope (`private func saveChanges() async { try? await Task.sleep(for: .seconds(2)) }`) so a loading example reads `Task { isSaving = true; await saveChanges(); isSaving = false }`.

Other full-screen demos use the launcher too: Page Header's "On a bar-less screen" and Reorderable Card List's "Inside a scrolling page" have no overlay, and add `.safeAreaPadding(.top, 44)` in the `Example` closure so the screen starts below Close Demo. Motion's "presentSpring: toast" replay is the one overlay without a launcher, with `.imToast` on its Replay button. `.imPanel` examples sit inline as well, since the catalog's detail `NavigationStack` hosts their pushes.

`catalogAutoPresent($isPresented)` (`OverlayDemoLauncher.swift`) is the screenshot hook: on appear it sets the binding once, after 800 ms, when `-catalogPresent` names the view's `\.catalogTarget`. The launcher uses it; so does any catalog-owned demo view outside a code region that shows an overlay inline (the FAB page's `HubStage` opens its menu). Never put it inside a region.

### Example code — compiled once, shown verbatim

`project.yml` ships `Demo/Sources/Catalog/Pages` twice: compiled (inside `Demo/Sources`) and as a blue-folder **resources** reference, so the app bundle carries `Demo.app/Pages/<Category>/<File>.swift`. `Example("Primary")` captures its caller's `#filePath`, and `SourceRegions.code("Primary", in:)` maps the path to `Pages/<relative path>` in the bundle, finds the lines between `// example: Primary` and `// end example`, drops marker lines, trims blank edges, removes the common indentation, and caches each parsed file. The shown code is the code that runs; no script or generated file is involved.

Region rules: markers sit on their own lines; the id after `// example:` is the Example's title, exactly; ids are unique per file; regions can sit inside the example closure or around a declaration anywhere in the same file; regions may nest, and an outer region's code then includes the inner one's lines. A page file outside `Catalog/Pages/`, a missing file, missing region, duplicate id, unmatched `// end example`, or unclosed region is an assertion failure in Debug — the page traps on open, so drift can't ship. In Release a missing region shows a `// Missing example region …` line as its code.

### Playground

`Playground { preview } controls: { … } code: { … }` lays out a `Stage(layout)` with the live preview (default `.floating`; `Playground(layout: .fill) { … }` for a screen-like preview, the FAB's; `.fullBleed` for a flat strip, as on Toolbar, Section, Page Header, and Section Header), the controls in one `.imCard()` (each control a row; `Group(subviews:)` interleaves `IMDivider(inset: IMTheme.Spacing.lg)` automatically), and a `CodeBlock` of the generated code in `.imCard(padding: .imBlock)`. The `code:` closure is a `@CodeBuilder`: each string expression is one line, a `[String]` expression splices in several, with `if`/`else`/`switch`/`for` supported. `String.swiftLiteral` quotes and escapes typed text for splicing into code. `PlaygroundRow("Label") { control }` labels a control that has no label of its own (`IMSegmentedControl`) — headline label leading, control trailing, stacking vertically when the row doesn't fit (large text) — padded with `.imRowPadding()`, so it matches the library rows around it.

Controls come from the library: `IMSegmentedControl` (in a `PlaygroundRow`) for 2–4 short choices, `IMMenuPicker` for longer lists, `Toggle(…).toggleStyle(.imRow)` for Bools, `IMSlider`/`IMStepper` for numbers, `IMFieldLabel` + `IMTextField` for text (in `VStack(alignment: .leading, spacing: 0)`, the label carrying `.padding(.top, IMTheme.Spacing.md)`).

## Inspection controls

`App/Inspection.swift`. Three `@AppStorage` settings — `inspection.appearance` (`InspectionAppearance`: System/Light/Dark), `inspection.textSize` (`InspectionTextSize`: System or one of the 12 `DynamicTypeSize`s), `inspection.layoutDirection` (`InspectionLayoutDirection`: LTR/RTL) — persisted app-wide. `InspectionMenu` (eye icon, `eye.fill` when anything is non-default) edits them: inline Appearance picker, Text Size and Layout Direction submenus, Reset. `SceneAppearanceButton` is the scenes' one-tap light/dark switch on the same `inspection.appearance` key: an `IMToolbarButton` that reads `\.colorScheme` and writes `.light` or `.dark` — away from the scheme on screen, from System too — its glyph the target mode's `systemImage`, its label "Switch to Light Mode" / "Switch to Dark Mode" (placement: `DemoScenes.md`). The private `InspectionModifier`, applied once at the root via `.catalogInspection()` (and again inside the Showcase cover), applies `.preferredColorScheme(appearance.colorScheme)` around the content, so the Appearance setting drives the catalog and every presented scene (scenes never set their own scheme; they flip the shared setting). It also applies `.dynamicTypeSize(range)` (always a `ClosedRange` — the full range for System, `size...size` otherwise — so changing it never changes view identity), and `.environment(\.layoutDirection, …)`. Only the menu, `SceneAppearanceButton` and the root modifier read the stored values; pages don't hold or re-read them.

## Debug launch arguments — `LaunchOptions`

For screenshots and page checks. `LaunchOptions` reads them in Debug only, so Release ignores them:
- `-catalogEntry <id>` — opens that entry on launch (iPhone starts on the detail column); a Showcase id presents its scene.
- `-catalogScrollTo <target>` — scrolls the page (400 ms after it appears) to a section (`preview`, `playground`, `examples`, `parameters`, `accessibility`, `related`), an example group (`states`), an example (`"Enabled by a condition"`), or a pair half (`"Labeled / Flat"`). Case-insensitive: `LaunchOptions.scrollTarget` lowercases the argument and every target carries a lowercased `.id` (`PageSection`, the examples block, `Example`, `ExamplePair`).
- `-catalogPresent <target>` — presents one demo once the page appears: the `OverlayDemoLauncher` (or other `catalogAutoPresent` view) whose `\.catalogTarget` matches, case-insensitively — an example title (`"Content height"`), or `preview` / `playground` for the launcher in that section. One demo per launch (`LaunchOptions.claimPresentation(for:)`). It opens the demo screen; tapping the screen's own trigger is left to the screenshot tool (e.g. `axe tap --label "Save Changes" --udid <sim>`).
- `-catalogShowsCode YES` — every example starts with its Code disclosure open.
- `@AppStorage` keys work as launch arguments too, in any build configuration: `-inspection.appearance dark`, `-inspection.textSize accessibility2`, `-inspection.layoutDirection rightToLeft`. A launch argument sits in the argument domain, above what the controls write, so it pins that setting for the launch: the Inspect menu and the scenes' light/dark switch can't change it until a launch without it.
- `-shopFillsCheckout YES` — the Shop scene's Checkout opens with its form filled in (the sample ship-to, Ada Lovelace at 214 Van Brunt St), for walks where synthetic typing doesn't land on the simulator; without it the form opens empty and Place Order greys. `LaunchOptions.shopFillsCheckout` (DEBUG only, like the other `LaunchOptions`) feeds `ShopModel.prefillsCheckout`, and it lasts for that launch only. `xcrun simctl launch … -catalogEntry shopScene -shopFillsCheckout YES`.

```bash
xcrun simctl launch --terminate-running-process <sim> com.ideamtrls.iosmtrls.demo -catalogEntry buttonStyles -catalogScrollTo states -catalogShowsCode YES
xcrun simctl launch --terminate-running-process <sim> com.ideamtrls.iosmtrls.demo -catalogEntry floatingActionButton -catalogPresent preview
xcrun simctl io <sim> screenshot shot.png
```

## Adding a component page

The reference page is `Catalog/Pages/Actions/ButtonStylesPage.swift` — copy its shape. Follow these steps exactly; touch only your category's folder.

1. **File.** `Demo/Sources/Catalog/Pages/<Category>/<Name>Page.swift`, where `<Name>` is the title without spaces (`IconButtonPage`, `FloatingActionButtonPage`). One component per file. Start with `import SwiftUI` and `import iOSMtrls`.

2. **Entry.** On the page struct:
   ```swift
   struct IconButtonPage: View {
       static let entry = ComponentEntry(
           id: "iconButton",                       // lowerCamelCase of the title
           category: .actions,                     // this folder's category
           title: "Icon Button",                   // full name, no abbreviations
           summary: "Bare SF Symbol with a 44 pt tap target",  // about 45 characters (the sidebar row truncates to one line), no period
           systemImage: "ellipsis.circle",
           keywords: ["IMIconButton", "glyph", "toolbar"],     // API names + synonyms
           related: ["buttonStyles", "cardButton"]             // entry ids, any category
       ) { IconButtonPage() }
   ```

3. **Register.** Append `IconButtonPage.entry` to `entries` in `Pages/<Category>/<Category>Pages.swift`, flagship component first (an Inputs page goes in `TextInputsPages.swift` or `RowControlsPages.swift`). Nothing else changes.

4. **Body.**
   ```swift
       var body: some View {
           ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
               // Preview: the default setup, live — no state, no code.
           } playground: {
               IconButtonPlayground()
           } examples: {
               ExampleGroup("Variants") { … }
               ExampleGroup("Sizes") { … }
               ExampleGroup("States") { … }
           }
       }
   ```
   Drop `playground:` (use the two-closure overload) when the component has no real options. No `@State` on the page struct — state lives in the playground view and in per-example views.

   A component that lives flat or in a card previews the pair: the preview view leaves out its container, and the page adds one per placement —
   ```swift
           ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
               PreviewField()
                   .background(IMTheme.Surface.primary)
           } card: {
               PreviewField()
                   .imCard()
           } playground: { … } examples: { … }
   ```

5. **Examples.** Groups are short nouns, in this order when present: Surfaces (the flat + card pairs of the plain setups), Variants, Sizes, States, then component-specific ones (Layouts, Content, …), with Composition last. Token pages group by token family instead (Elevation's Levels, Motion's Springs, Spacing's Stacks). Each example's title is its region id:
   ```swift
   Example("Primary") {
       // example: Primary
       Button("Save", action: save)
           .buttonStyle(.imPrimary)
       // end example
   }
   ```
   - The region holds exactly what the user would write: the component plus its container when it needs one (`.imCard()` around a flat row). No catalog helpers inside regions (`Foundations*`, `OverlayDemoLauncher`, `catalogAutoPresent`, `SceneFrame`); sample data and small sample views a region calls stay at file scope outside it (`orderSteps`, `RecipeCard`, `ContactRow`).
   - Hand-built rows — a title or title + subtitle, a label/value or title + trailing accessory line, a one-line readout — flat or in a card, carry `.imRowPadding()` (written in the region) so their text inset and padding match the library rows (list rows, labeled content, inputs, pickers, toggles, playground controls — all on the same row recipe): `Text("Project Atlas").imRowPadding().imCard()`, or `.background(IMTheme.Surface.primary)` for a flat strip. A two-line row is the row's two lines — a `.headline` title over a `.caption` secondary subtitle in `VStack(alignment: .leading, spacing: 2)`, 22 pt above and below like every row (the Card page's Project Atlas cards, its "Custom row beside library rows", Color's "Hierarchy", Toggle's "Title and detail", and title + subtitle `IMListCard` content). Several stack in `VStack(spacing: 0)` with `IMDivider(inset: IMTheme.Spacing.lg)` between — the one divider inset for every kind of row (the Divider page's playground calls it Row, next to None and Wide). A small caption hint above a row in the same container (Swipeable Row, Reorderable Row List) isn't a row: it pads `.padding(.horizontal, IMTheme.Spacing.lg)` and `.padding(.vertical, IMTheme.Spacing.sm)`. `.imCard(padding: .imBlock)` is for block content: prose, composite cards, component specimens (avatars, tags, badges), and centered specimens of a surface property (elevation, radius, nesting) — and for token specimens whose point is a spacing or padding value itself (the Card page's `padding:` examples, the Spacing page's stacks).
   - Stand-in actions are `private func save() {}` at file scope, so code reads `Button("Save", action: save)` like Apple's docs.
   - Leading SF Symbols in row demos (`IMListRow`'s `leading:`) sit in a fixed `.frame(width: 28)` column, written in the region, so titles line up down a stack whatever each glyph's width (List Row, Swipeable Row, and `RelatedLinks` follow it).
   - Stateful example → a `private struct` view in the same file with the region around its declaration, and the `Example` closure just instantiates it:
     ```swift
     Example("Enabled by a condition") { TermsGate() }
     …
     // example: Enabled by a condition
     private struct TermsGate: View { @State private var hasAgreed = false … }
     // end example
     ```
   - Screen-level overlays (banner, toast, loading overlay, sheet, alert, actions overlay): the region is a screen view whose root carries the real modifier, and the `Example` closure is `OverlayDemoLauncher { ThatScreen() }` (see "Screen-level overlays" above).
   - Flat or card → `ExamplePair`, flat half first, each half its own region: inline in the closure when stateless (Avatar, Tag, Timeline), around its own `private struct` when stateful. A pair showing one variant or state sits in that group (Avatar's "Photo" in Variants, Button Styles' "Disabled" in States). The plain setup goes in a **Surfaces** group: one pair per page untitled, several with titles (`"Labeled"`, `"Stacked"` — a stack of rows separated by `IMDivider(inset: IMTheme.Spacing.lg)`):
     ```swift
     ExampleGroup("Surfaces") {
         ExamplePair("Labeled") {
             FlatLabeledSlider()
         } card: {
             CardLabeledSlider()
         }
     }
     …
     // example: Labeled / Flat
     private struct FlatLabeledSlider: View {
         @State private var volume = 0.6

         var body: some View {
             IMSlider(value: $volume, in: 0...1, label: "Volume")
                 .background(IMTheme.Surface.primary)
         }
     }
     // end example

     // example: Labeled / Card
     private struct CardLabeledSlider: View { … .imCard() … }
     // end example
     ```
     Reference pages: the Inputs pages (Text Field, Secure Field, Search Field, Text Editor, Slider, Stepper, Toggle, Date Picker, Color Picker) and Selection's Calendar.
   - Stage fit (the demo rule above): self-surfaced content and carded flat content float (default); a flat strip that spans the screen → `Example(…, layout: .fullBleed)`; a self-inset component whose surfaces float edge to edge (the action grid) → `layout: .wide`; content that is itself a small screen → `layout: .fill` (and `previewLayout:` / `Playground(layout:)` for the preview and playground). Never negative padding, a frame, or a box.
   - Sizes run largest → smallest. Use theme tokens (`IMTheme.Spacing.*`, `IMTheme.Text.secondary`, `IMTheme.Semantic.*`), never raw values or SwiftUI default colors.

6. **Playground** (when options exist): a `private struct <Name>Playground: View` with one `@State` per option, returning
   ```swift
   Playground {
       // the component built from the @State values
   } controls: {
       PlaygroundRow("Style") { IMSegmentedControl(selection: $style, options: …) }
       IMMenuPicker("Role", selection: $role, options: Role.allCases, display: \.title)
       Toggle("Disabled", isOn: $isDisabled).toggleStyle(.imRow)
   } code: {
       "Button(\(label.swiftLiteral)\(role.argument)) {"
       "    // action"
       "}"
       ".buttonStyle(.\(style.accessor))"
       if isDisabled { ".disabled(true)" }
   }
   ```
   Option enums are nested in the playground struct and carry `title` (control text) plus the code spelling. Generated code omits arguments left at their defaults and must produce exactly the configuration the preview shows. Pick controls per the Playground section above.

7. **Parameters.** `static let parameters: [ComponentParameter]`, one per public init argument (init order), then the modifiers/environment values that shape the component:
   ```swift
   .init("size", type: "IMIconButtonSize", default: ".medium", "Glyph size: `.large`, `.medium`, or `.small`."),
   .init("systemImage", type: "String", "SF Symbol name."),   // required → no default
   ```
   `name` and `type` and `default` are written as in Swift; `purpose` is a sentence or two, with `` `code` `` for API names. Read the component's source — never guess a default. `ComponentParameter.id` is its `name` and `type`, and `ForEach` keys on it, so overloads can repeat a name as long as their types differ. `AccessibilityNote.id` is its topic, so each topic appears once per page.

8. **Accessibility.** `static let accessibility: [AccessibilityNote]` — always `.voiceOver(…)`, `.dynamicType(…)`, `.reduceMotion(…)` (write "No motion." when there is none); add `.touchTarget(…)` / `.contrast(…)` when they matter. One note per topic: `AccessibilityNote.id` is its topic. State facts verified in the component's source (labels, traits, sizes, which `IMTokens.Motion` resolver it uses), not hopes.

9. **Related.** 2–5 ids in `entry.related`: siblings, alternatives, and often the Showcase scene that uses it most.

10. **Verify.** `cd Demo && xcodegen generate` (new files must be in the project), build, then launch with `-catalogEntry <id> -catalogShowsCode YES` (+ `-catalogScrollTo …`) and look at screenshots in light, dark (`-inspection.appearance dark`), and a large text size. Opening the page proves every region resolves. Run the motion grep (`Build.md`).

Rules for category work: don't edit `App/`, `Scaffold/`, `Showcase/`, `Scenes/`, or another category's folder; file-scope helpers are `private` (two categories may both need a `save()`); a helper shared by several pages in one category goes in a `<Category>Support.swift` in that folder with a category-prefixed name. Missing scaffold capability → report it rather than patching shared files.

## Motion in the catalog

The catalog writes no animation code: the split view, pushes, and the full-screen covers are native; the Code disclosure (card or flat) animates inside the package's `.imCard` disclosure style; the scroll-to-target jump, the copy label swap, and the overlay demo's Close Demo button stepping aside are instant. The motion grep in `Build.md` covers `Demo/Sources`.

## XcodeGen workflow

After adding or removing files under `Demo/Sources`, run `cd Demo && xcodegen generate` (`Build.md` holds the workflow and the `project.yml` facts). New page files appear in the folder resource automatically at build time; the compiled side still needs the regeneration.

**App icon:** `Demo/Sources/Assets.xcassets` holds the `AppIcon.appiconset` — an appearance-aware set of three 1024×1024 PNGs: `iOS-Light.png` (default/light), `iOS-Dark.png` (dark), and `iOS-Tinted-Dark.png` (tinted), wired via the `luminosity` appearances in `Contents.json`. XcodeGen emits `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` for the app target by default and picks the catalog up from the `Sources` tree automatically, so no `project.yml` change is needed. To swap the icon, replace the three 1024×1024 PNGs (the Light variant should be opaque; Dark/Tinted variants may carry alpha).

## See also
- `DemoScenes.md` — the rules the six Showcase scenes share; each scene has its own `Scene<Name>.md`.
- `Build.md` — building/running the package and Demo (XcodeGen, simulators, motion grep).
