---
scope: The XcodeGen-driven demo catalog app — the split-view browser, CatalogCategory/ComponentEntry registry, the ComponentPage scaffold (preview, playground, examples with source-region code, parameters, accessibility, related), stage layouts, the overlay demo host, inspection controls, debug launch arguments, and project generation.
globs:
  - Demo/**
keywords: [Demo, catalog, CatalogRoot, NavigationSplitView, sidebar, searchable, CatalogCategory, ComponentEntry, CatalogRegistry, ActionsPages, ShowcasePages, ComponentPage, ExampleGroup, Example, example region, "// example:", "// end example", SourceRegions, "#filePath", folder reference, CodeBlock, Playground, PlaygroundRow, CodeBuilder, swiftLiteral, ComponentParameter, ParameterTable, AccessibilityNote, RelatedLinks, openEntry, Stage, StageLayout, fullBleed, fill, PageSection, OverlayDemoLauncher, catalogAutoPresent, catalogTarget, IMOverlayActivePreferenceKey, InspectionMenu, catalogInspection, AppStorage, LaunchOptions, catalogEntry, catalogScrollTo, catalogPresent, catalogShowsCode, Showcase, URLCache, XcodeGen, project.yml, app icon, adding a component page]
updated: 2026-10-30
---

# Demo

`Demo/` is the catalog app: a searchable sidebar of every component grouped by category, a documentation page per component (live preview, playground, examples with their exact code, parameters, accessibility notes, related links), and the five Showcase scenes. It reads like Apple's UIKit Catalog crossed with a Storybook docs page, and dogfoods the library wherever a library piece fits.

## Layout of `Demo/Sources`

| Path | What lives there | Who edits it |
|---|---|---|
| `App/DemoApp.swift` | `@main`; sizes `URLCache.shared` (32 MB memory / 256 MB disk) at launch; `CatalogRoot().catalogInspection()` | shared |
| `App/CatalogRoot.swift` | `NavigationSplitView` browser, sidebar, Showcase presentation, welcome state | shared |
| `App/Inspection.swift` | inspection settings, `.catalogInspection()`, `InspectionMenu` | shared |
| `Catalog/Scaffold/` | `CatalogCategory`, `ComponentEntry` + `CatalogRegistry`, `ComponentPage`, `Example`/`ExampleGroup`/`Stage`/`StageLayout`/`PageSection`, `OverlayDemoLauncher` + `catalogAutoPresent`, `SourceRegions`, `CodeBlock`, `Playground`/`PlaygroundRow`/`CodeBuilder`, `Reference.swift` (parameters, accessibility, related, `OpenEntryAction`), `LaunchOptions` | shared |
| `Catalog/Pages/<Category>/` | one `<Category>Pages.swift` (the category's `entries`) + one `<Name>Page.swift` per component | that category only |
| `Catalog/Pages/Showcase/ShowcasePages.swift` | the five scene entries | shared |
| `Catalog/Scenes/` | the five scenes (`DemoScenes.md`) | scene work only |

Category folders: `Foundations`, `Actions`, `Inputs`, `Selection`, `Navigation`, `Layout`, `Lists`, `Feedback`, `Overlays`, `DataDisplay`. Every folder has its `<Category>Pages.swift` from the start (empty `entries` except Actions), so a category's pages never touch a file outside its folder.

## Browsing — `CatalogRoot`

- `NavigationSplitView`: sidebar column + detail column; collapses to a stack on iPhone (`preferredCompactColumn`).
- **Sidebar** (`CatalogSidebar`): `List(selection:)` with one `Section` per `CatalogCategory` that has matching entries, headed by `IMSectionHeader(category.title)`. Component rows are `NavigationLink(value: entry.id)` — they drive the split view's selection (highlight on iPad, push with chevron on iPhone). Rows (`CatalogRow`) show the entry's SF Symbol, full title, and one-line summary (one line, truncating). Native list chrome on purpose: the sidebar is navigation, not a component demo.
- **Search**: `.searchable(placement: .sidebar)`; `ComponentEntry.matches(_:)` checks title, summary, category name, and keywords (`localizedStandardContains`). No matches → `IMEmptyState("No Results", …)` overlay.
- **Detail**: a `NavigationStack(path: [ComponentEntry])` whose root is the selected entry's page (`.id(entry.id)`), or `CatalogWelcome` (an `IMEmptyState`) when nothing is selected. Changing the selection clears the path.
- **Showcase**: the last sidebar section. Its rows are `Button`s (trailing `ShowcaseGlyph`, an expand arrow, instead of a chevron) that present the scene with `.fullScreenCover(item:)`, re-applying `.catalogInspection()` inside the cover. A scene owns its own `NavigationStack`, which only a fresh presentation context allows; the scene's FAB Exit tile dismisses it.
- **`openEntry`** (`EnvironmentValues.openEntry`, an `OpenEntryAction` set by `CatalogRoot`): Showcase entry → present full-screen; component entry → push onto the detail path. Related links and Showcase rows call it.
- Toolbar: every `ComponentPage` and the welcome state carry `InspectionMenu` (`.topBarTrailing`); on iPhone the sidebar carries it too.

## Registry

- **`CatalogCategory`** (`Scaffold/CatalogCategory.swift`): `foundations, actions, inputs, selection, navigation, layout, lists, feedback, overlays, dataDisplay, showcase` — case order is sidebar order. Each has `title` ("Data Display") and `systemImage`. `entries` switches to the category's `<Category>Pages.entries`.
- **`ComponentEntry`** (`Scaffold/ComponentEntry.swift`): `id`, `category`, `title` (full component name, no abbreviations — also the nav title), `summary` (one line), `systemImage`, `keywords`, `related` (entry ids), and a `@ViewBuilder page:` builder (stored type-erased; `entry.page()` builds it). `Identifiable, Hashable` on `id`.
- **Id convention**: lowerCamelCase of the title — "Button Styles" → `buttonStyles`, "Floating Action Button" → `floatingActionButton`, Showcase scenes take a `Scene` suffix so they never collide with a component ("Calendar" scene → `calendarScene`, "Now Playing" → `nowPlayingScene`). Pages link to related ids before those pages exist; unregistered ids are skipped by the Related section.
- **`CatalogRegistry`** (`@MainActor enum`): `all` (every category's entries in order) and `entry(id:)`. Debug asserts catch an entry listed under the wrong category and duplicate ids.

## The page scaffold — `ComponentPage`

`ComponentPage(entry, parameters:, accessibility:, previewLayout:) { preview } playground: { … } examples: { … }` (the playground-less overload omits `playground:`; `previewLayout` is a `StageLayout`, default `.padded`). Builders run in `init`; the page holds no state. Top to bottom, in a `ScrollView` on `IMTheme.Surface.page`, content capped at 720 pt wide (iPad) and centered:

1. **Title + summary** — nav title `entry.title` (large); `entry.summary` in `.title3` secondary, then a `Label(category.title, systemImage:)` footnote.
2. **Preview** — the default setup on a `Stage(previewLayout)`.
3. **Playground** — optional (`Playground`).
4. **Examples** — the `examples` slot: `ExampleGroup`s of `Example`s, in one block with `.id("examples")` that keeps the page's `.xxl` section rhythm.
5. **Parameters** — `ParameterTable` (hidden when empty).
6. **Accessibility** — `AccessibilityNotes` (hidden when empty).
7. **Related** — `RelatedLinks(ids: entry.related)` (hidden when none resolve).

Building blocks (`Scaffold/`):
- **`PageSection(title) { }`** — `IMSectionHeader` over content, both inset `.lg`, `.id(title.lowercased())`. Preview/Playground/Parameters/Accessibility/Related and every `ExampleGroup` use it, so all section headers look alike (PREVIEW, PLAYGROUND, VARIANTS, STATES, …, PARAMETERS, ACCESSIBILITY, RELATED). It sets `\.catalogTarget` to its lowercased title for its content (`preview`, `playground`, a group), the id `-catalogPresent` matches.
- **`Stage(layout) { }`** — the component on the page substrate, framed by a separator hairline (`stageFrame()`); `layout` is a `StageLayout` (below). Surfaces (buttons, cards) sit on it bare, the way an app places them; flat widgets (rows, inputs, pickers) get their container (`.imCard()`, `IMSection`) inside the example code itself.
- **`ExampleGroup("Variants") { }`** — a `PageSection` of examples, `.xl` apart.
- **`Example("Title", layout:) { }`** — title (`.subheadline` semibold) over a hairline frame: the live content on top (laid out per `layout`, default `.padded`), an `IMDivider`, then a **Code** `DisclosureGroup` styled `.imCard` and flattened with `.imSurfaceStyle(.flat)` (the package animates the reveal), on a `Surface.primary` footer. Collapsed by default. `.id(title.lowercased())`; sets `\.catalogTarget` to its title for its live content.
- **`CodeBlock(code)`** — "Swift" caption, a Copy button (`.imGhost`, copies to `UIPasteboard`, success haptic, "Copied" for 1.5 s), and the code in `.footnote` monospaced, selectable, in a horizontal `ScrollView` that bleeds to the card edges; always left-to-right.
- **`ParameterTable`** — stacked rows on compact width (name, type, purpose, "Default …"), a four-column `Grid` (Name · Type · Default · Purpose) on regular width, in `.imCard(padding: .imBlock)`.
- **`AccessibilityNotes`** — icon column + topic + note per row, in `.imCard(padding: .imBlock)`.
- **`RelatedLinks`** — chevron `IMListRow`s (Showcase targets show `ShowcaseGlyph`), `IMDivider`s between, clipped to the card radius, `.imCard()`; taps call `openEntry`.
- Parameter purposes and accessibility notes render inline Markdown (`Text(markdown:)`), so `` `code` `` spans show monospaced.

### Stage layouts — `StageLayout`

Every stage (the Preview, the Playground's preview, an example's live area) takes a `StageLayout`:

| Layout | Padding | Use it for |
|---|---|---|
| `.padded` (default) | all sides (`.xl` on stages; `.lg` horizontal + `.xl` vertical in an example) | surfaces and anything that sits centered on the page |
| `.fullBleed` | vertical only | flat strips that span a screen edge to edge: the Inputs pages' "Flat" rows — fields, editor, sliders, steppers, toggle, date and color pickers (`IMTextField(…).background(IMTheme.Surface.primary)`) — and the action grid's examples (the grid carries its own side insets) |
| `.fill` | none; content clipped to the frame (top corners in an example) | content that is itself a small screen — the FAB page's `SceneFrame` scenes and `HubStage`, the Action Grid preview's `GridFrame` — so the stage's hairline is the screen's edge, never a box inside a box. Those framing views carry only a fixed height and the page background |

Pages pick it with `ComponentPage(…, previewLayout: .fill)`, `Playground(layout: .fill) { … }`, and `Example("Flat", layout: .fullBleed) { … }` — never with negative padding or a hairline of their own.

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

`OverlayDemoLauncher(_ title = "Try It") { screen }` (`Scaffold/OverlayDemoLauncher.swift`) is an `.imSecondary` button that presents the screen in a `.fullScreenCover` on `Surface.page`, re-applying `.catalogInspection()`. A **Close Demo** `.imGhost` button sits in the top leading corner and disappears while any overlay is up — the launcher reads `IMOverlayActivePreferenceKey` with `overlayPreferenceValue`, the signal the FAB hub uses — so it never covers the overlay on show. Each presentation starts the screen with fresh state. The page holds no overlay state and no region carries a "put this on the root view" comment. Overlay playgrounds put a launcher in their stage: its screen is a private `PlaygroundScreen` built from the option `@State`, and the generated code is that whole screen struct, root modifier included. Async stand-ins live at file scope (`private func saveChanges() async { try? await Task.sleep(for: .seconds(2)) }`) so a loading example reads `Task { isSaving = true; await saveChanges(); isSaving = false }`.

`catalogAutoPresent($isPresented)` (same file) is the screenshot hook: on appear it sets the binding once, after 800 ms, when `-catalogPresent` names the view's `\.catalogTarget`. The launcher uses it; so does any catalog-owned demo view outside a code region that shows an overlay inline (the FAB page's `HubStage` opens its menu). Never put it inside a region.

### Example code — compiled once, shown verbatim

`project.yml` ships `Sources/Catalog/Pages` twice: compiled (inside `Sources`) and as a blue-folder **resources** reference, so the app bundle carries `Demo.app/Pages/<Category>/<File>.swift`. `Example("Primary")` captures its caller's `#filePath`, and `SourceRegions.code("Primary", in:)` maps the path to `Pages/<relative path>` in the bundle, finds the lines between `// example: Primary` and `// end example`, drops marker lines, trims blank edges, removes the common indentation, and caches each parsed file. The shown code is the code that runs; no script or generated file is involved.

Region rules: markers sit on their own lines; the id after `// example:` is the Example's title, exactly; ids are unique per file; regions can sit inside the example closure or around a declaration anywhere in the same file; regions may nest. A missing file, missing region, duplicate id, unmatched `// end example`, or unclosed region is an `assertionFailure` in Debug — the page traps on open, so drift can't ship.

### Playground

`Playground { preview } controls: { … } code: { … }` lays out a `Stage(layout)` with the live preview (`Playground(layout: .fill) { … }` for a screen-like preview; default `.padded`), the controls in one `.imCard()` (each control a row; `Group(subviews:)` interleaves `IMDivider(inset: IMTheme.Spacing.lg)` automatically), and a `CodeBlock` of the generated code in `.imCard(padding: .imBlock)`. The `code:` closure is a `@CodeBuilder`: each string expression is one line, with `if`/`else`/`switch`/`for` supported. `String.swiftLiteral` quotes and escapes typed text for splicing into code. `PlaygroundRow("Label") { control }` labels a control that has no label of its own (`IMSegmentedControl`) — headline label leading, control trailing, stacking vertically when the row doesn't fit (large text).

Controls come from the library: `IMSegmentedControl` (in a `PlaygroundRow`) for 2–4 short choices, `IMMenuPicker` for longer lists, `Toggle(…).toggleStyle(.imRow)` for Bools, `IMSlider`/`IMStepper` for numbers, `IMFieldLabel` + `IMTextField` for text.

## Inspection controls

`App/Inspection.swift`. Three `@AppStorage` settings — `inspection.appearance` (`InspectionAppearance`: System/Light/Dark), `inspection.textSize` (`InspectionTextSize`: System or one of the 12 `DynamicTypeSize`s), `inspection.layoutDirection` (`InspectionLayoutDirection`: LTR/RTL) — persisted app-wide. `InspectionMenu` (eye icon, `eye.fill` when anything is non-default) edits them: inline Appearance picker, Text Size and Layout Direction submenus, Reset. The private `InspectionModifier`, applied once at the root via `.catalogInspection()` (and again inside the Showcase cover), applies `.preferredColorScheme`, `.dynamicTypeSize(range)` (always a `ClosedRange` — the full range for System, `size...size` otherwise — so changing it never changes view identity), and `.environment(\.layoutDirection, …)`. Only the menu and the root modifier read the stored values; pages don't hold or re-read them.

## Debug launch arguments — `LaunchOptions`

For screenshots and page checks (ignored in Release):
- `-catalogEntry <id>` — opens that entry on launch (iPhone starts on the detail column); a Showcase id presents its scene.
- `-catalogScrollTo <target>` — scrolls the page (400 ms after it appears) to a section (`preview`, `playground`, `examples`, `parameters`, `accessibility`, `related`), an example group (`states`), or an example (`"Enabled by a condition"`). Case-insensitive: `LaunchOptions.scrollTarget` lowercases the argument and every target carries a lowercased `.id` (`PageSection`, the examples block, `Example`).
- `-catalogPresent <target>` — presents one demo once the page appears: the `OverlayDemoLauncher` (or other `catalogAutoPresent` view) whose `\.catalogTarget` matches, case-insensitively — an example title (`"Content height"`), or `preview` / `playground` for the launcher in that section. One demo per launch (`LaunchOptions.claimPresentation(for:)`). It opens the demo screen; tapping the screen's own trigger is left to the screenshot tool (e.g. `axe tap --label "Save Changes" --udid <sim>`).
- `-catalogShowsCode YES` — every example starts with its Code disclosure open.
- `@AppStorage` keys work as launch arguments too: `-inspection.appearance dark`, `-inspection.textSize accessibility2`, `-inspection.layoutDirection rightToLeft`.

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
           summary: "Bare SF Symbol with a 44 pt tap target",  // one line, ≤ 45 characters, no period
           systemImage: "ellipsis.circle",
           keywords: ["IMIconButton", "glyph", "toolbar"],     // API names + synonyms
           related: ["buttonStyles", "cardButton"]             // entry ids, any category
       ) { IconButtonPage() }
   ```

3. **Register.** Append `IconButtonPage.entry` to `entries` in `Pages/<Category>/<Category>Pages.swift`, flagship component first. Nothing else changes.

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

5. **Examples.** Groups are short nouns, in this order when present: Variants, Sizes, States, then component-specific ones (Layouts, Content, …). Each example's title is its region id:
   ```swift
   Example("Primary") {
       // example: Primary
       Button("Save", action: save)
           .buttonStyle(.imPrimary)
       // end example
   }
   ```
   - The region holds exactly what the user would write: the component plus its container when it needs one (`.imCard()` around a flat row). No catalog helpers inside regions.
   - Stand-in actions are `private func save() {}` at file scope, so code reads `Button("Save", action: save)` like Apple's docs.
   - Stateful example → a `private struct` view in the same file with the region around its declaration, and the `Example` closure just instantiates it:
     ```swift
     Example("Enabled by a condition") { TermsGate() }
     …
     // example: Enabled by a condition
     private struct TermsGate: View { @State private var hasAgreed = false … }
     // end example
     ```
   - Screen-level overlays (banner, toast, loading overlay, sheet, alert, actions overlay): the region is a screen view whose root carries the real modifier, and the `Example` closure is `OverlayDemoLauncher { ThatScreen() }` (see "Screen-level overlays" above).
   - Stage fit: a flat strip that spans the screen → `Example(…, layout: .fullBleed)`; content that is itself a small screen → `layout: .fill` (and `previewLayout:` / `Playground(layout:)` for the preview and playground). Never negative padding or a second frame.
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
   `name` and `type` and `default` are written as in Swift; `purpose` is one sentence, with `` `code` `` for API names. Read the source and `.notes/specs/api-changes.md` — never guess a default.

8. **Accessibility.** `static let accessibility: [AccessibilityNote]` — always `.voiceOver(…)`, `.dynamicType(…)`, `.reduceMotion(…)` (write "No motion." when there is none); add `.touchTarget(…)` / `.contrast(…)` when they matter. State facts verified in the component's source (labels, traits, sizes, which `IMTokens.Motion` resolver it uses), not hopes.

9. **Related.** 2–5 ids in `entry.related`: siblings, alternatives, the Showcase scene that uses it most.

10. **Verify.** `cd Demo && xcodegen generate` (new files must be in the project), build, then launch with `-catalogEntry <id> -catalogShowsCode YES` (+ `-catalogScrollTo …`) and look at screenshots in light, dark (`-inspection.appearance dark`), and a large text size. Opening the page proves every region resolves. Run the motion grep (`Build.md`).

Rules for category work: don't edit `App/`, `Scaffold/`, `Showcase/`, `Scenes/`, or another category's folder; file-scope helpers are `private` (two categories may both need a `save()`); a helper shared by several pages in one category goes in a `<Category>Support.swift` in that folder with a category-prefixed name. Missing scaffold capability → report it rather than patching shared files.

## Motion in the catalog

The catalog writes no animation code: the split view, pushes, and the full-screen covers are native; the Code disclosure animates inside the package's `.imCard` disclosure style; the scroll-to-target jump, the copy label swap, and the overlay demo's Close Demo button stepping aside are instant. The motion grep in `Build.md` covers `Demo/Sources`.

## XcodeGen workflow

`Demo/project.yml` is the **tracked source of truth**. `Demo/Demo.xcodeproj` is **gitignored and generated** — never hand-edit it. After adding/removing files under `Demo/Sources`, regenerate:

```
cd Demo && xcodegen generate && open Demo.xcodeproj
```

The target's sources are `Sources` (compiled), `Resources/Audio` (folder resource), and `Sources/Catalog/Pages` (folder resource, for example regions — new page files appear in it automatically at build time; the compiled side still needs `xcodegen generate`). The build/run workflow and the other `project.yml` facts (deployment target, signing, bundle id, device family, local-package dependency) live in `Build.md`.

**App icon:** `Demo/Sources/Assets.xcassets` holds the `AppIcon.appiconset` — an appearance-aware set of three 1024×1024 PNGs: `iOS-Light.png` (default/light), `iOS-Dark.png` (dark), and `iOS-Tinted-Dark.png` (tinted), wired via the `luminosity` appearances in `Contents.json`. XcodeGen emits `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` for the app target by default and picks the catalog up from the `Sources` tree automatically, so no `project.yml` change is needed. To swap the icon, replace the three 1024×1024 PNGs (the Light variant should be opaque; Dark/Tinted variants may carry alpha).

## See also
- `DemoScenes.md` — the five Showcase scenes and the rules they share.
- `Conventions.md` — the motion policy the catalog follows.
- `Build.md` — building/running the package and Demo (XcodeGen, simulators, motion grep).
