---
scope: The demo catalog app — the split-view browser, CatalogCategory/ComponentEntry registry, the ComponentPage scaffold (preview, loaded — nothing else on a page), stage layouts, frosted-over-art variants, the overlay demo host, sample photos, inspection controls, debug launch arguments, the app icon, and the recipe for adding a component page.
globs: [Demo/Sources/App/CatalogRoot.swift, Demo/Sources/App/DemoApp.swift, Demo/Sources/App/Inspection.swift, Demo/Sources/Catalog/Scaffold/CatalogCategory.swift, Demo/Sources/Catalog/Scaffold/ComponentEntry.swift, Demo/Sources/Catalog/Scaffold/ComponentPage.swift, Demo/Sources/Catalog/Scaffold/Stage.swift, Demo/Sources/Catalog/Scaffold/FrostedOverArt.swift, Demo/Sources/Catalog/Scaffold/LaunchOptions.swift, Demo/Sources/Catalog/Scaffold/CatalogOverlay.swift, Demo/Sources/Catalog/Scaffold/Reference.swift, Demo/Sources/Catalog/Scaffold/CatalogPhoto.swift, Demo/Sources/Catalog/Pages/**, Demo/Sources/Assets.xcassets/AppIcon.appiconset/Contents.json, Demo/Sources/Assets.xcassets/AppIcon.appiconset/iOS-Dark.png, Demo/Sources/Assets.xcassets/AppIcon.appiconset/iOS-Light.png, Demo/Sources/Assets.xcassets/AppIcon.appiconset/iOS-Tinted-Dark.png, Demo/Sources/Assets.xcassets/Contents.json, Demo/Sources/Info.plist]
keywords: [Demo, catalog, CatalogRoot, NavigationSplitView, sidebar, searchable, CatalogCategory, ComponentEntry, CatalogRegistry, InputsPages, TextInputsPages, RowControlsPages, ShowcasePages, ShowcaseGlyph, ComponentPage, Preview, Loaded, Loaded-only page, loadedLayout, no code on a page, imRowPadding, hand-built rows, FoundationsSupport, FoundationsRowTable, foundationsStrip, openEntry, Stage, StageLayout, floating, fullBleed, wide, fill, pageGutter, leading icon column, no stage box, PageSection, FrostedOverArt, frosted variant, CatalogOverlay, catalogOverlay, no launcher buttons, catalogAutoPresent, catalogTarget, catalogPhoto, CatalogPhoto, CatalogArt, commonsPhoto, InspectionMenu, SceneAppearanceButton, catalogInspection, AppStorage, inspection.surfaces, LaunchOptions, catalogEntry, catalogScrollTo, catalogPresent, shopFillsCheckout, demoArtwork, demoArt, demoTime, Showcase, URLCache, Info.plist, app icon, adding a component page]
updated: 2026-11-17
---

# Demo

`Demo/` is the catalog app: a searchable sidebar of every component grouped by category, a page per component (a simple live preview and one loaded composition, nothing else), and the six Showcase scenes. It dogfoods the library wherever a library piece fits.

## Where things live

`Demo/project.yml` defines the app target and the `DemoUITests` target (`Build.md`). Everything else of the app's is under `Demo/Sources/`:

| Path | What lives there | Who edits it |
|---|---|---|
| `App/DemoApp.swift` | `@main`; sizes `URLCache.shared` (32 MB memory / 256 MB disk) at launch; `CatalogRoot().imStatusBar().catalogInspection()` — the library's status bar, inside the inspection settings so it reads the scheme on screen | shared |
| `App/CatalogRoot.swift` | `CatalogRoot` (`NavigationSplitView` browser, Showcase presentation) and the private `CatalogSidebar`, `CatalogRow`, `CatalogWelcome` | shared |
| `App/Inspection.swift` | inspection settings (`InspectionKey`, `InspectionAppearance`, `InspectionTextSize`, `InspectionLayoutDirection`, `InspectionSurfaces`), `.catalogInspection()`, `InspectionMenu`, `SceneAppearanceButton` | shared |
| `Catalog/Scaffold/` | `CatalogCategory.swift`; `ComponentEntry.swift` (`ComponentEntry`, `CatalogRegistry`); `ComponentPage.swift`; `Stage.swift` (`StageLayout`, `Stage`, `PageSection`, `\.catalogTarget`); `CatalogOverlay.swift` (`CatalogOverlay`, `.catalogOverlay`, `catalogAutoPresent`); `Reference.swift` (`ShowcaseGlyph`, `OpenEntryAction`, `\.openEntry`); `LaunchOptions.swift`; `CatalogPhoto.swift` (`catalogPhoto`, `CatalogPhoto`, `commonsPhoto`, `CatalogArt`); `FrostedOverArt.swift` (`FrostedOverArt`) | shared |
| `Catalog/Pages/<Category>/` | one `<Category>Pages.swift` (the category's `entries`) + one `<Name>Page.swift` per component | that category only |
| `Catalog/Pages/Inputs/` | as above, except `InputsPages.entries` is `TextInputsPages.entries + RowControlsPages.entries`, so its pages list in `TextInputsPages.swift` or `RowControlsPages.swift` | Inputs only |
| `Catalog/Pages/Foundations/FoundationsSupport.swift` | the token-specimen helpers for Foundations previews: `FoundationsSwatch`, `FoundationsRowTable`, `foundationsStrip()`, `FoundationsSpacingChip`, `FoundationsRadiusChip`, `FoundationsElevationChip`, `FoundationsTypeRow` | Foundations only |
| `Catalog/Pages/Showcase/ShowcasePages.swift` | the six scene entries, in sidebar order: Social (`socialScene`), Music (`musicScene`), Photos (`photosScene`), Calendar (`calendarScene`), Shop (`shopScene`), Account (`accountScene`) | shared |
| `Catalog/Scenes/` | the six scenes (`DemoScenes.md` and each `Scene<Name>.md`) | scene work only |
| `Assets.xcassets/AppIcon.appiconset/` | the app icon (see "App icon") | shared |
| `Info.plist` | written by XcodeGen from `project.yml`'s `info:` block; edit the YAML, not the plist | shared |

`Demo/UITests/` holds the `DemoUITests` UI-test target, which drives the app through the debug launch arguments (`Testing.md`).

Category folders: `Foundations`, `Actions`, `Inputs`, `Selection`, `Navigation`, `Layout`, `Lists`, `Feedback`, `Overlays`, `DataDisplay`. Each folder owns its `<Category>Pages.swift`, so a category's pages never touch a file outside its folder. The Foundations helpers draw Preview specimens only; no Loaded composition uses them. `FoundationsRowTable { rows }` draws each subview as a `.imRowPadding()` row, `IMDivider(inset: IMTheme.Spacing.lg)` between, on an edge-to-edge `Surface.primary` strip (place it at `.fullBleed`): the Color swatches, the Typography ramp, and the Motion token table. `foundationsStrip()` pads a specimen by the gutter on the same strip (the Spacing, Page Header, and Section Header previews).

## Browsing — `CatalogRoot`

- `NavigationSplitView`: sidebar column + detail column; collapses to a stack on iPhone (`preferredCompactColumn`).
- **Sidebar** (`CatalogSidebar`): `List(selection:)` with one `Section` per `CatalogCategory` that has matching entries, headed by `IMSectionHeader(category.title)` as the `Section`'s custom `header:` view — its explicit font, color, and `.textCase(nil)` override the list's own header styling, so the category headers (Foundations, Actions, …) match the page section headers exactly; only the placement (the native header inset) is the list's. Component rows are `NavigationLink(value: entry.id)` — they drive the split view's selection (highlight on iPad, push with chevron on iPhone). Rows (`CatalogRow`) show the entry's SF Symbol, full title, and one-line summary (one line, truncating). Native list chrome on purpose: the sidebar is navigation, not a component demo.
- **Search**: `.searchable(placement: .sidebar)`; `ComponentEntry.matches(_:)` checks title, summary, category name, and keywords (`localizedStandardContains`). No matches → `IMEmptyState("No Results", …)` overlay.
- **Detail**: a `NavigationStack(path: [ComponentEntry])` whose root is the selected entry's page (`.id(entry.id)`), or `CatalogWelcome` (an `IMEmptyState`) when nothing is selected. Changing the selection clears the path.
- **Showcase**: the last sidebar section. Its rows are `Button`s (trailing `ShowcaseGlyph`, an expand arrow, instead of a chevron) that present the scene with `.fullScreenCover(item:)`, re-applying `.catalogInspection()` inside the cover, with `.imStatusBar()` under it: a scene is a scene root, and its status bar follows its own art. A scene owns its own `NavigationStack`, which only a fresh presentation context allows; the scene's FAB Exit tile dismisses it.
- **`openEntry`** (`EnvironmentValues.openEntry`, an `OpenEntryAction` set by `CatalogRoot`): Showcase entry → present full-screen; component entry → push onto the detail path. The sidebar's Showcase rows call it.
- Toolbar: every `ComponentPage` and the welcome state carry `InspectionMenu` (`.topBarTrailing`); on iPhone the sidebar carries it too.

## Registry

- **`CatalogCategory`** (`Scaffold/CatalogCategory.swift`): `foundations, actions, inputs, selection, navigation, layout, lists, feedback, overlays, dataDisplay, showcase` — case order is sidebar order. Each has `title` ("Data display" — sentence case, like the section headers) and `systemImage`. `entries` switches to the category's `<Category>Pages.entries`.
- **`ComponentEntry`** (`Scaffold/ComponentEntry.swift`): `id`, `category`, `title` (full component name, no abbreviations — also the nav title), `summary` (one line), `systemImage`, `keywords`, and a `@ViewBuilder page:` builder (stored type-erased; `entry.page()` builds it). `Identifiable, Hashable` on `id`.
- **Id convention**: lowerCamelCase of the title — "Button Styles" → `buttonStyles`, "Floating Action Button" → `floatingActionButton`, Showcase scenes take a `Scene` suffix so they never collide with a component ("Calendar" scene → `calendarScene`, "Photos" → `photosScene`, "Music" → `musicScene`, "Shop" → `shopScene`).
- **`CatalogRegistry`** (`@MainActor enum`): `all` (every category's entries in order) and `entry(id:)`. Debug asserts catch an entry listed under the wrong category and duplicate ids.

## The page scaffold — `ComponentPage`

`ComponentPage(entry, previewLayout:, loadedLayout:) { preview } loaded: { loaded }` (both layouts are `StageLayout`s, default `.floating`), or the Loaded-only `ComponentPage(entry, loadedLayout:, loaded:)` (`Preview == EmptyView`, no Preview section) for a page whose Preview would only repeat its Loaded demo (Card Stack, Art Rows). A component that lives flat or in a card previews flat, edge to edge (`previewLayout: .fullBleed`, the content carrying `.background(IMTheme.Surface.primary)`), and shows the card placement inside its Loaded composition — the Preview never shows the same widget twice. Builders run in `init`; the page holds no demo state (its one `@State` is the scroll-fit reading behind `-catalogScrollTo`). Top to bottom, in a `ScrollView` on `IMTheme.Surface.page`, sections `spacing.xxl` apart, content capped at 720 pt wide (iPad) and centered:

1. **Title** — nav title `entry.title` (large), with nothing under it: the summary shows in the entry's sidebar row and the category heads its sidebar section, not on the page. The first section starts `spacing.lg` under the title.
2. **Preview** — the component once, in its simplest, default setup, on a `Stage(previewLayout)`.
3. **Loaded** — one fuller composition on a `Stage(loadedLayout)` that shows most of the component's main ideas at once, as a believable fragment of an app screen (a settings card mixing a row's options, a form using an input several ways). No captions, no labels naming a variant. Not every variation is shown: a page conveys the main ideas, and a behaviour you can't see at rest (a date range, a callback, a binding) is left off the page.

**A page is the widget and nothing else.** A catalog page holds exactly the title, the Preview, and the Loaded composition. It has no section headings of its own, no parameter tables, no accessibility notes, no related links, no "see also", no captions or explanations, and no code: no code samples, no type or symbol names, no monospaced code spans. The one exception is a Foundations token specimen, which labels each token by its name (`Surface.primary`, `snapSpring`, `.headline`, `xl`) because the token is the subject. The API reference is the library's DocC documentation, accessibility facts and every other reference live in `Digest/`, and navigation lives in the sidebar; a page is a showcase of the widget itself. Anything a demo can't show stays off the page. Another section is rarely wanted: ask the owner before adding a section, footer, or note to `ComponentPage` or any page.

Building blocks (`Scaffold/`):
- **`PageSection(title) { }`** — content inset by the page gutter (`StageLayout.pageGutter`, `.lg`), with no header: the title only gives it `.id(title.lowercased())` and sets `\.catalogTarget` for its content (`preview`, `loaded`), the ids `-catalogScrollTo` and `-catalogPresent` match.
- **`FrostedOverArt(art:) { }`** (`Scaffold/FrostedOverArt.swift`) — a frosted demonstration: the content padded `spacing.lg` over the appearance's `CatalogArt` (default `.valley`) as an `IMRemoteImage` background clipped to `radius.lg`, the whole under `.imTokens { $0.surfaceFill = .frosted }`, so the component draws its frosted form over art and the rest of the page stays solid. Content stands on the photo only through the component's own surfaces (text straight on it is art-ink text, `.imArtText()`, as in the Section, Toolbar and Toolbar Button variants; a field there is named by its placeholder, with no label on the photo, as in the Text Field, Secure Field, Text Editor and Banner variants; no catalog `Surface.primary` strip, which stays opaque under the Surfaces setting). An inline component whose look changes under frost carries one **first** in its Loaded demo, so a screenshot of the Loaded section's top shows it: Card, Section, Disclosure, Tabs, Toolbar, Toolbar Button, Form Actions, Button Pair, Button Styles, Text Field, Secure Field, Search Field, Text Editor, Chip Group, Segmented Control, Tag, List Card, List Row, Labeled Content, Reorderable Card List, Reorderable Row List and Progress. Banner and Toast carry one first too, the banner or toast already up on the frosted stage itself ("Screen-level overlays" below), and the Floating Action Button's Loaded opens with a lone + over a photo, solid there too, its hub attached outside the photo's padding like Banner's and Toast's overlays (re-frosted, clipped to the photo), so its menu covers the photo to its corners. On a `.fullBleed` or `.wide` Loaded stage the frosted demo is inset back by the page gutter (`.padding(.horizontal, StageLayout.pageGutter)`: Toolbar, Toolbar Button, Reorderable Card List, Reorderable Row List, Floating Action Button). The other overlay pages (Sheet, Alert, Loading Overlay, Actions Overlay, Spotlight, and Action Grid's Show Menu) draw in a `CatalogOverlay` cover and Panel's panels are pushes, both outside the page's subtree, the Floating Action Button's menus draw inside their own small scenes, and Action Grid Button's Loaded is its mailbox tiles alone, so these show frost through the Surfaces setting instead.
- **`Stage(layout) { }`** — the component placed directly on the page per its `StageLayout` (below), with no frame around it. Surfaces (buttons, cards) sit bare, the way an app places them; flat widgets (rows, inputs, pickers) get their container (`.imCard()`, `IMSection`, a `Surface.primary` strip) inside the demo itself.

### Stage layouts — `StageLayout`

**The demo rule:** a demo is never inside a box — no hairline frame, no outlined or transparent container. Every demo (the Preview, the Loaded composition) is EITHER **(a) a flat region**, full-bleed and edge to edge, on `Surface.primary`, OR **(b) content floating directly on the page background** within the page gutters — cards, filled buttons, chips, and other self-surfaced components with nothing around them; flat content that isn't a surface goes in a card via `.imCard()`. Text inside a demo sits on a surface (`Surface.primary` strip or a card) or on art, never on bare page; the exceptions are a field label or helper line beside a carded input (`IMFieldLabel` on Field Label, Text Editor, Form Actions and Banner; Secure Field's mismatch line) and an empty state, which lies on the page and never on a card (Empty State, Calendar's empty day). A component that can live either flat or in a card previews flat and shows the card inside its Loaded composition; components that are cards by nature (Card, List Card, the filled button styles, Action Grid tiles, Toolbar chips) show the card form only, and strips that only live flat (Toolbar, Page Header, Section Header) show the flat form only, at `.fullBleed`.

Every stage takes a `StageLayout`:

| Layout | Placement | Use it for |
|---|---|---|
| `.floating` (default) | full width within the page gutters, leading-aligned, no padding — a row of tiles or chips starts at the leading gutter | surfaces, and flat content wrapped in its `.imCard()` — option (b) |
| `.fullBleed` | widened past the gutters by `StageLayout.pageGutter` on each side, so it runs edge to edge of the screen (of the 720 pt column on iPad) | option (a): flat strips whose content carries `.background(IMTheme.Surface.primary)` — the Preview of a component that lives flat or in a card, and the FAB's Loaded mail scene (a fixed-height `SceneFrame` on a `Surface.primary` band the page's closure paints and clips) under its inset frosted demo; and Toolbar Button's Loaded photo screen (the toolbar on the photo's art backdrop, over the photo) under its inset frosted toolbar |
| `.wide` | widened past the gutters exactly like `.fullBleed` | a component that carries its own side insets and floats its own surfaces — Action Grid's Preview (its tiles land on the gutters), both Reorderable Card List demos (its cells' margins are the gutter), Reorderable Row List's Loaded |
| `.fill` | edge to edge like `.fullBleed`, on a `Surface.primary` band the scaffold paints, clipped to it | content that is itself a small screen — the FAB Preview (`HubStage`, a fixed-height `SceneFrame`), Page Header's Loaded reading-list screen, Art Rows' Loaded feed. The band is the screen; the framing view carries only a fixed height |

Pages pick it with `ComponentPage(…, previewLayout: .fill, loadedLayout: .fullBleed)` — never with negative padding or a frame around the demo. A demo's own container (`.background(IMTheme.Surface.primary)`, `.imCard()`) belongs to its content, in its closure.

### Screen-level overlays — `CatalogOverlay`

**No demo hides behind a button that opens a view.** Every demo sits inline on its page: no "Open … Demo" launcher, no full-screen demo screen, no Close button. The only things that open over a page are a demo's own overlay (from its own button or hold) and a push from a row; an action overlay's tiles may open things.

`.imBanner`, `.imToast`, `.imLoadingOverlay`, `.imSheet`, `.imAlert`, `.imActionsOverlay`, and `.imSpotlight` cover the screen only on a scene-root view (`Overlays.md`), and a page's demos sit inside a scrolling page under the catalog's navigation bar. So a demo hosts its overlay through `CatalogOverlay` (`Scaffold/CatalogOverlay.swift`): the demo's button calls `overlay.show { state = … }`, which covers the screen with a clear, unanimated `.fullScreenCover` (`imInstantSwitch`, `.presentationBackground(.clear)`, `.catalogInspection()` re-applied — a cover is a fresh presentation context) whose root carries the real modifier, then runs the state change ~30 ms after the cover is up, so the overlay animates in over the whole screen, page and bar included. `.catalogOverlay(overlay, isActive:)` takes whether the overlay's state is set; when it turns false, the cover goes 600 ms later (after the overlay's exit), unless the overlay came back. A Preview's button says plainly what it shows — "Show Banner", "Show Toast", "Show Loading Overlay", "Show Sheet", "Show Alert", "Show Actions" (and Action Grid's Loaded "Show Menu") — and never pretends to do app work; a Loaded demo sets its overlay in a small composition with its own context (a name field whose banner suggests a name, a project card over Delete Project, a photo over Photo Actions):

```swift
ComponentPage(Self.entry) { ShowBanner() } loaded: { SuggestName() }
…
private struct ShowBanner: View {
    @State private var overlay = CatalogOverlay()
    @State private var banner: IMBanner.Item?

    var body: some View {
        Button("Show Banner") {
            overlay.show { banner = IMBanner.Item(title: "Changes Saved", style: .success) }
        }
        .buttonStyle(.imPrimary)
        .catalogOverlay(overlay, isActive: banner != nil) {
            Color.clear.imBanner(item: $banner)
        }
    }
}
```

One cover can host more than one overlay: the Sheet Preview's cover, active while either is up, holds its `.imSheet` with `.imBanner` attached after it, so the warning a Save with no display name raises comes down over the sheet, which stays up.

Holds work the same way: Spotlight's rows (both demos) call `.imHoldable(_:)` inside a spotlight around the demo bound to `overlay.routing($held)` — reading `nil`, it never draws, and its setter runs `overlay.show { held = … }` — with the same `tiles(_:)` as the cover's spotlight, so the rows' VoiceOver actions are those tiles; and Calendar's Loaded day view (a month card over the selected day's events; today always has a few) calls `overlay.show` from `onLongPress`, peeking at the held day in the spotlight (`.imSpotlight(item:title:)`): titled with the date, the day's events as rows on its card or "Nothing scheduled", over Add Event and Open Day tiles, the Open Day tile selecting the day.

Four pages have demos that present without a `CatalogOverlay`. Banner's and Toast's frosted demos attach `.imBanner` / `.imToast` to the frosted stage itself, its item set from the start with an hour's duration, so it shows at rest and draws inside the photo's corners: Banner's suggestion over a 330 pt stage whose name field card (its placeholder "Project name") sits at its bottom (tapping the banner fills the field), Toast's pill under the two-track card at the top of a stage at least 320 pt tall. Motion's Loaded panel keeps `.imToast` inline on the panel itself, with 88 pt of bottom room for the pill, so its Replay toast lands within the demo's width rather than over the screen. Panel's demos push on the catalog's own detail `NavigationStack`: the Preview's project rows each push their project's `.imPanel(item:)` with a Share accessory, and the Loaded album row pushes an `.imArtBackdrop` screen under `.imArtPanelChrome` through `navigationDestination(isPresented:)`.

`catalogAutoPresent($isPresented)` (`CatalogOverlay.swift`) is the screenshot hook for a demo that shows something inline on its own (the FAB page's `HubStage` and mail scene open their menus): on appear it sets the binding once, after 800 ms, when `-catalogPresent` names the view's `\.catalogTarget`. Overlay screenshots tap the demo's own button instead.

## Inspection controls

`App/Inspection.swift`. Four `@AppStorage` settings — `inspection.appearance` (`InspectionAppearance`: System/Light/Dark), `inspection.textSize` (`InspectionTextSize`: System or one of the 12 `DynamicTypeSize`s), `inspection.layoutDirection` (`InspectionLayoutDirection`: LTR/RTL), `inspection.surfaces` (`InspectionSurfaces`: Solid/Frosted, default Solid) — persisted app-wide. `InspectionMenu` (eye icon, `eye.fill` when anything is non-default) edits them: inline Appearance picker, Text Size, Layout Direction and Surfaces submenus, and a Reset that shows only when something is non-default. `SceneAppearanceButton` is the scenes' one-tap light/dark switch on the same `inspection.appearance` key: an `IMToolbarButton` that reads `\.colorScheme` and writes `.light` or `.dark` — away from the scheme on screen, from System too — its glyph the target mode's `systemImage`, its label "Switch to Light Mode" / "Switch to Dark Mode" (placement: `DemoScenes.md`). The private `InspectionModifier`, applied once at the root via `.catalogInspection()` (and again inside the Showcase cover), applies `.preferredColorScheme(appearance.colorScheme)` around the content, so the Appearance setting drives the catalog and every presented scene (scenes never set their own scheme; they flip the shared setting). It also applies `.dynamicTypeSize(range)` (always a `ClosedRange` — the full range for System, `size...size` otherwise — so changing it never changes view identity), and `.environment(\.layoutDirection, …)`. It also sets `.imTokens { $0.surfaceFill = surfaces.fill }`, so the catalog root and every `.catalogInspection()` cover (the overlay covers, the Showcase cover) follow Surfaces; a scene sets its own `surfaceFill` at its root, which is the innermost setting and wins, so scenes ignore the Surfaces setting. Only the menu, `SceneAppearanceButton` and the root modifier read the stored values; pages don't hold or re-read them.

## Debug launch arguments — `LaunchOptions`

For screenshots, page checks, and the UI tests. `LaunchOptions` (and `CatalogPhoto.swift`, for `-demoArtwork`) reads them in Debug only, so Release ignores them:
- `-catalogEntry <id>` — opens that entry on launch (iPhone starts on the detail column); a Showcase id presents its scene.
- `-catalogScrollTo <target>` — scrolls the page (400 ms after it appears, unanimated) to a section: `preview` or `loaded`. Case-insensitive: `LaunchOptions.scrollTarget` lowercases the argument and every `PageSection` carries a lowercased `.id`. While it's set, a page that scrolls gets the scroll view's height again as bottom content margin (`ComponentPage.scrollRoom`), so the target always reaches the top instead of the scroll stopping at the page's end with the section above cut under the bar; a page that doesn't scroll gets none and still doesn't. Whether it scrolls comes from `onScrollGeometryChange` (content taller than the container, which already excludes the bars and large title), read once the container has a nonzero height; the first yes is final, height included, because the room feeds back into the geometry and re-measuring would toggle it forever, hanging the app.
- `-catalogPresent <target>` — opens one `catalogAutoPresent` demo once the page appears (one of the FAB page's hub menus), the one whose `\.catalogTarget` matches, case-insensitively — `preview` or `loaded`. One demo per launch (`LaunchOptions.claimPresentation(for:)`). Overlay demos aren't opened this way: a screenshot taps their own button (e.g. `axe tap --label "Show Banner" --udid <sim>`).
- `@AppStorage` keys work as launch arguments too, in any build configuration: `-inspection.appearance dark`, `-inspection.textSize accessibility2`, `-inspection.layoutDirection rightToLeft`, `-inspection.surfaces frosted` (or `solid`). A launch argument sits in the argument domain, above what the controls write, so it pins that setting for the launch: the Inspect menu and the scenes' light/dark switch can't change it until a launch without it.
- `-shopFillsCheckout YES` — the Shop scene's Checkout opens with its form filled in, for walks where synthetic typing doesn't land on the simulator (`SceneShop.md`). `LaunchOptions.shopFillsCheckout` (a `UserDefaults` bool) feeds `ShopModel.prefillsCheckout` for that launch only. `xcrun simctl launch … -catalogEntry shopScene -shopFillsCheckout YES`.
- `-demoArtwork night` — every `catalogPhoto` switches to its `night` file (see "Sample photos"), for dark-mode screenshots, so a component's light and dark pictures show different artwork.
- `-demoArt white|black` — every cover and artist photo in the Music scene draws as solid white or solid black (`musicSolidArt`, `SceneMusic.md`), to check text, the status bar and frost over the lightest and darkest art.
- `-demoTime <H:MM>` — pins the time of day (24-hour, today's date) of the clock-driven samples so screenshots agree with a status bar override (`xcrun simctl status_bar <sim> override --time 9:41`): the Date Picker Preview's starting value and the Calendar scene's now marker (agenda and day peek). `LaunchOptions.clock(_:)` maps a date to that time, or passes it through when the argument is absent; a new sample that shows the current time reads it the same way.

```bash
xcrun simctl launch --terminate-running-process <sim> com.ideamtrls.iosmtrls.demo -catalogEntry buttonStyles -catalogScrollTo loaded
xcrun simctl launch --terminate-running-process <sim> com.ideamtrls.iosmtrls.demo -catalogEntry floatingActionButton -catalogPresent preview
xcrun simctl io <sim> screenshot shot.png
```

## Sample photos — `Scaffold/CatalogPhoto.swift`

Every catalog photo is a Wikimedia Commons file, loaded through `commonsPhoto(_:width:)`: a file by name as a thumbnail at least `width` px wide (1000 by default; `Special:FilePath?width=`, which Commons rounds up to its nearest standard size; the file's page credits its author and license). Pages pick photos three ways:
- **`catalogPhoto(_:_:_:)`** by a `CatalogPhoto` case (`.orchard`, `.cobalt`, `.ada`, `.mountain`, `.coast`, `.brooklyn`, and the Card Stack's albums `.morningWalk`, `.longWeekend`, `.fieldTrip`, `.lowTide`, `.nightOut`), each a `day`/`night` pair, all twenty-two files distinct; `-demoArtwork night` picks `night`. It asks for the larger of the frame's width and height, so a photo filling a tall frame stays sharp. It reads `UserDefaults` directly and is nonisolated (not on `@MainActor` `LaunchOptions`), so file-scope sample data like `private let albumCover = catalogPhoto(.cobalt, 600)` can call it.
- **`CatalogArt`** (`.mountain`, `.valley`, `.forest`, `.peaks`, `.garden`) — vetted pairs, lakes, valleys, peaks, a forest and a garden in daylight color by day, deep-blue dusk and blue-hour scenes by dark — read with `url(for: colorScheme)`, so it follows the appearance rather than `-demoArtwork`. `FrostedOverArt` backs every frosted variant with one, and Art Thumbnail, Art Card's Preview album, Art Rows, Remote Image's cover, Loading Overlay, Backdrop Blur and the Reorderable Row List thumbnails use them too.
- **`commonsPhoto` with a file of its own**, when the art has to show a particular subject; the page picks its night set from the color scheme itself. The Carousel's stories are a lake, a forest, a valley and sunflowers in light mode, and peaks and vineyards at dusk and the Blue Note in dark (`stories(for: colorScheme)`, the two sets sharing ids so the page holds across a switch); Selection Check's photos and Art Backdrop's Preview pictures are fixed files.

Every Commons sample photo, in the catalog and the scenes, is vivid: mean saturation at least 0.35 and mean luminance 0.25–0.75 — no snow, fog, black-and-white or night skylines — and a night or dark-mode photo is a deep-blue or purple scene rather than a black sky; the Music scene's art, the Shop scene's bag photos and the historical portraits (the Social scene's, and `.ada` on the Avatar and Spacing pages) are the exceptions. `DemoApp` sizes `URLCache.shared` so revisited pages read their photos from memory or disk.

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
           summary: "Bare SF Symbol with a proper tap target",  // about 45 characters (the sidebar row truncates to one line), no period
           systemImage: "play.circle",
           keywords: ["IMIconButton", "IMIconButtonSize", "glyph", "transport"]  // API names + synonyms
       ) { IconButtonPage() }
   ```

3. **Register.** List `IconButtonPage.entry` in the `entries` array of `Pages/<Category>/<Category>Pages.swift`, in sidebar order, flagship component first (an Inputs page goes in `TextInputsPages.swift` or `RowControlsPages.swift`). Nothing else changes: `CatalogCategory.entries` and `CatalogRegistry` read that array.

4. **Body.**
   ```swift
       var body: some View {
           ComponentPage(Self.entry) {
               // Preview: the simplest setup, live.
           } loaded: {
               // Loaded: one fuller composition.
           }
       }
   ```
   No `@State` on the page struct — state lives in the demo views.

   A component that lives flat or in a card previews flat — the preview view leaves out its container and the page adds the strip —
   ```swift
           ComponentPage(Self.entry, previewLayout: .fullBleed) {
               PreviewField()
                   .background(IMTheme.Surface.primary)
           } loaded: { … }
   ```

5. **Demos.** Two, and neither carries a title, caption, header, or any code: the widgets speak for themselves. A page whose Preview would only repeat its Loaded composition shows the Loaded demo alone — `ComponentPage(Self.entry, loaded: { … })`, the scaffold's Loaded-only init (`Preview == EmptyView`, no Preview section) — as Card Stack and Art Rows do.
   - **Preview** — the component in its simplest, default setup.
   - **Loaded** — one composition showing most of the component's main ideas at once, as a believable fragment of an app screen: a settings card mixing a row's options, a toolbar using several button kinds, a form using an input with a label, a value and a disabled field. Not a grid of variants and not every variation; nothing in it labels what it shows ("Disabled", "Large"). Roughly one screen tall or less. A behaviour you can't see at rest (a date range, a callback, a binding) stays off the page.
   - A demo holds the component plus its container when it needs one (`.imCard()` around a flat row); sample data and small sample views stay at file scope (`draftSteps`, `AlbumCard`, `ContactRow`). A stateful demo is a `private struct` view in the same file that the closure instantiates.
   - Hand-built rows — a title or title + subtitle, a label/value or title + trailing accessory line, a one-line readout — flat or in a card, carry `.imRowPadding()` so their text inset and padding match the library rows (list rows, labeled content, inputs, pickers, toggles — all on the same row recipe): `Text("Project Atlas").imRowPadding().imCard()`, or `.background(IMTheme.Surface.primary)` for a flat strip. A two-line row is the row's two lines — a `.headline` title over a `.caption` secondary subtitle in `VStack(alignment: .leading, spacing: 2)`, 22 pt above and below like every row. Several stack in `VStack(spacing: 0)` with `IMDivider(inset: IMTheme.Spacing.lg)` between — the one divider inset for every kind of row. `.imCard(padding: .imBlock)` is for block content: prose, composite cards, component specimens (avatars, tags, badges), and centered specimens of a surface property (elevation, radius, nesting) — and for token specimens whose point is a spacing or padding value itself.
   - Stand-in actions are `private func save() {}` at file scope under a `// Stand-ins for your own actions.` comment, as in `Button("Save", action: save)`.
   - Leading SF Symbols in row demos (`IMListRow`'s `leading:`) sit in a fixed `.frame(width: 28)` column, so titles line up down a stack whatever each glyph's width.
   - Screen-level overlays (banner, toast, loading overlay, sheet, alert, actions overlay, spotlight): the demo sits inline and its own button calls `overlay.show { … }`, with `.catalogOverlay(overlay, isActive:) { Color.clear.imX(…) }` hosting the real modifier (see "Screen-level overlays" above).
   - Stage fit (the demo rule above): self-surfaced content and carded flat content float (default); a flat strip that spans the screen → `.fullBleed`; a self-inset component whose surfaces float edge to edge (the action grid) → `.wide`; content that is itself a small screen → `.fill` — through `previewLayout:` / `loadedLayout:`. Never negative padding, a frame, or a box.
   - Use theme tokens (`IMTheme.Spacing.*`, `IMTheme.Text.secondary`, `IMTheme.Semantic.*`), never raw values or SwiftUI default colors. Sample data is the exception: a color picker's starting colors, Art Backdrop's all-white and all-black covers, a Theming override's values.
   - A frosted variant, when the component's look changes under frost, comes first in the Loaded demo as `FrostedOverArt { … }` (see the building blocks above).

6. **Verify.** `cd Demo && xcodegen generate` (new or removed files under `Demo/Sources` must reach the project; `Build.md`), build, then launch with `-catalogEntry <id>` (+ `-catalogScrollTo loaded`) and look at screenshots in light, dark (`-inspection.appearance dark`), and a large text size. Run the motion grep (`Build.md`).

Rules for category work: don't edit `App/`, `Scaffold/`, `Showcase/`, `Scenes/`, or another category's folder; file-scope helpers are `private` (two categories may both need a `save()`); a helper shared by several pages in one category goes in a `<Category>Support.swift` in that folder with a category-prefixed name. Missing scaffold capability → report it rather than patching shared files.

## Motion in the catalog

The catalog writes no animation code: the split view, pushes, and the Showcase cover are native; the scroll-to-target jump is unanimated, and an overlay demo's clear cover comes and goes instantly (`imInstantSwitch`). The motion grep in `Build.md` covers `Demo/Sources`.

## App icon

`Demo/Sources/Assets.xcassets` holds the `AppIcon.appiconset` — an appearance-aware set of three 1024×1024 PNGs: `iOS-Light.png` (default/light), `iOS-Dark.png` (dark), and `iOS-Tinted-Dark.png` (tinted), wired via the `luminosity` appearances in `Contents.json`. XcodeGen emits `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` for the app target by default and picks the catalog up from the `Sources` tree automatically, so no `project.yml` change is needed. To swap the icon, replace the three 1024×1024 PNGs (the Light variant should be opaque; Dark/Tinted variants may carry alpha).

## See also
- `DemoScenes.md` — the rules the six Showcase scenes share; each scene has its own `Scene<Name>.md`.
- `Build.md` — building/running the package and Demo (XcodeGen, simulators, motion grep).
