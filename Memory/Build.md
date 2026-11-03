---
scope: Building, running, documenting, and testing the iOSMtrls package and Demo app.
globs:
  - Package.swift
  - Demo/project.yml
  - Tests/**
  - .github/workflows/**
  - Sources/iOSMtrls.docc/**
  - README.md
keywords: [build, swift build, xcode, xcodegen, simulator, ios 26, tests, ci, swift 6.2, strict concurrency, demo, lint, motion-policy, no scripts, snapshot, swift-snapshot-testing, PreviewContent, record, reference images, github actions, docc, docbuild, documentation, readme, symbol links]
updated: 2026-11-02
---

# Build

How to build, run, document, and test the SPM package and its Demo catalog app.

## The package (Package.swift)

- swift-tools-version `6.2`. Single library product **`iOSMtrls`** built from one
  target named `iOSMtrls` whose `path` is `"Sources"` (sources live directly
  under `Sources/`, not `Sources/iOSMtrls/`).
- Platform: **`.iOS(.v26)` only** — there is no macOS platform.
- swiftSettings: `.swiftLanguageMode(.v6)` and
  `.enableExperimentalFeature("StrictConcurrency")`. Treat the whole module as
  Swift 6 strict-concurrency: new code must be `Sendable`-clean / actor-correct.
- The library target has no dependencies. The test target `iOSMtrlsTests`
  (`Tests/iOSMtrlsTests`, same Swift 6 / strict-concurrency settings) depends
  on `iOSMtrls` and Point-Free `swift-snapshot-testing` (`from: "1.19.0"`);
  SwiftPM's target-based resolution means library consumers never fetch it.

## Building / running — `swift build` does NOT work on a macOS host

`swift build` from the repo root **fails on a macOS host**: a clean build
errors with `no such module 'UIKit'`.
The sources `import UIKit` for the UIViewRepresentable text bridges
(`TextFieldBridge.swift`) and `UIVisualEffectView` blur, and the package targets
iOS exclusively, so SPM compiling for the macOS host cannot find UIKit. This is
expected, not a misconfiguration — do not try to "fix" it.

(Note: a *stale* `.build` ModuleCache can also error with `missing required
module 'SwiftShims'` / a wrong module-cache path if the repo was moved on disk.
`rm -rf .build` clears that; the underlying UIKit failure remains.)

Canonical way to build/run:

- Open the package in **Xcode 26** and build against an **iOS 26 simulator**
  (Requirements per README: iOS 26+, Xcode 26, Swift 6.2). Xcode picks the iOS
  SDK, so UIKit resolves and it compiles.
- To compile the library from the command line, target the simulator SDK rather
  than the host, e.g.
  `xcodebuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator' build`
  (or a concrete `-destination 'platform=iOS Simulator,name=...,OS=26.0'`).
- Per-component `#Preview` blocks (light + dark) make the Xcode canvas the
  fastest build-and-look loop for a single component.

## Demo app (XcodeGen)

The Demo is a catalog app under `Demo/`. **`Demo/project.yml` is the tracked
source of truth; `Demo/Demo.xcodeproj/` is generated and gitignored** (see
`.gitignore` — "recreate with `xcodegen generate` inside Demo/"). Never edit the
`.xcodeproj` by hand; regenerate it.

```bash
brew install xcodegen      # once, if not installed
cd Demo
xcodegen generate         # writes Demo.xcodeproj from project.yml
open Demo.xcodeproj
```

Then run the **Demo** scheme on an iOS 26 simulator. Key facts from
`project.yml`: deployment target iOS 26.0; the `Demo` app target sources the
`Demo/Sources` tree and depends on the local `iOSMtrls` package (`path: ..`);
also ships `Demo/Resources/Audio` as a blue-folder resources reference (not a
group), so the built app carries a real `Demo.app/Audio/` directory of MP3s that
the catalog's Music scene scans at launch — drop a file into
`Demo/Resources/Audio` and it appears next launch, no `xcodegen generate`
needed since folder references sync at build time; ships
`Demo/Resources/Artists` the same way, so `Demo.app/Artists/` carries the
Music scene's artist photos, one `<artist id>.jpg` per artist; ships
`Demo/Sources/Catalog/Pages` a second time as a blue-folder resources
reference, so the page sources `Sources` compiles also land verbatim in
`Demo.app/Pages/` for the catalog's example-code regions (`Demo.md`); universal
(`TARGETED_DEVICE_FAMILY "1,2"`); automatic code signing
(`CODE_SIGN_STYLE: Automatic`) — simulator builds need no signing team; bundle id
`com.ideamtrls.iosmtrls.demo`; `Info.plist` at `Demo/Sources/Info.plist`;
`SWIFT_VERSION: "6.0"` (language mode 6 for the app target);
`LM_SKIP_METADATA_EXTRACTION: YES` — the app has no App Intents, so metadata
extraction is skipped to keep the build log free of the
`appintentsmetadataprocessor` warning. After adding/removing files under
`Demo/Sources`, re-run `xcodegen generate`.

The Demo app's Music scene imports **AVFoundation** for local audio playback
(`Demo/Sources/Catalog/Scenes/Music/MusicData.swift` reads the ID3 tags,
`Demo/Sources/Catalog/Scenes/Music/MusicModel.swift` plays the files). The package itself stays
platform-pure — `grep -rn AVFoundation Sources/` is empty — since AVFoundation
is a demo-only concern, not a design-system dependency.

## Motion-policy check — a one-line grep, no script

**This repo carries no `Scripts/` directory or shell-script tooling, by owner decision — do not add one.** To verify the motion policy (apps never hand-roll animation — see `Conventions.md`), run the check directly from the repo root:

```bash
grep -rnE 'withAnimation|\.animation\(|\.transition\(|withTransaction\(' Demo/Sources | grep -v 'TimelineView(\.animation'
```

No output = the demo is clean. The second grep filters the one sanctioned pattern, the `TimelineView(.animation…)` schedule (a clock source, not the animation modifier). The only motion an app is allowed is native containers and the two `Sources/Foundations/Motion.swift` primitives (`imInstantSwitch`, `.imCrossfade`), none of which match the banned patterns.

## Documentation — DocC catalog, README, `///` comments

The package ships human-facing docs alongside `Memory/` (which stays the
agent-facing source of system-level context):

- **DocC catalog** at `Sources/iOSMtrls.docc/` (inside the target's `path`, so
  SwiftPM picks it up with no manifest change). `iOSMtrls.md` is the landing
  page: the signature-look overview plus a `## Topics` index that curates every
  public symbol into Essentials (the articles) and the ten source categories
  (Foundations … Data Display). Articles: `GettingStarted.md`, `Theming.md`,
  `FloatingActions.md`, `Motion.md`. A new public symbol gets a line in its
  category's Topics group.
- **`README.md`** — the human-facing front page: overview, requirements,
  installation, quick start, a component table by category, theming, the
  catalog app, testing, documentation.
- **`///` doc comments are the per-symbol docs** — keep them current; DocC
  renders them as each symbol's page.

Build: `xcodebuild docbuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator' -derivedDataPath <dd>`
(output `iOSMtrls.doccarchive` under `<dd>/Build/Products/Debug-iphonesimulator/`).
The build is warning-free; keep it that way. Link-syntax facts for the iOS 26
SDK: `View`, `EdgeInsets`, and `EnvironmentValues` extensions live under
**`SwiftUICore`** (`SwiftUICore/View/imCard(padding:radius:elevation:)`),
while style-protocol statics stay under `SwiftUI`
(`SwiftUI/ButtonStyle/imPrimary`). The two `imTokens(_:)` overloads
need disambiguation: `-(IMTokens)` for the token-set form and the hash
`-3f3pw` for the transform-closure form. Code samples in the README and
articles compile against the current API — check them by compiling a
throwaway copy inside the target before changing them.

## Tests & CI

**Run:** `xcodebuild -scheme iOSMtrls -destination 'platform=iOS Simulator,id=<iPhone 17 Pro, iOS 26.5>' -derivedDataPath <dd> test`
(~75 s wall clock; ~60 s inside the tests). XCTest throughout; every test
class is `@MainActor`. Tests run **hostless** — the `xctest` process has no
`UIApplication`, `UIWindowScene`, or key window.

Layout of `Tests/iOSMtrlsTests/`:

- `Support/SnapshotSupport.swift` — the rendering contract (below) and
  `assertComponentSnapshots(_ variants:reduceMotion:of:)`, the one assertion
  every snapshot test calls. `Support/Fixtures.swift` — shared scaffolding
  (`PlaceholderScene`, `SampleItem`, `SampleCard`). `Support/LayoutProbe.swift`
  — `GeometryRecorder` (the latest size, every size in order as `sizes`, and
  frames by id) + `performLayout(of:width:)` (an `ImageRenderer` pass) for
  asserting on geometry from layout code (`IMFlowLayout`, the calendar's
  private month grid, the card list's sizing).
- `Snapshots/` — one file per area (`Foundations`, `Surfaces`, `Controls`,
  `Lists`, `Content`, `Collections`) plus `AdaptiveLayoutSnapshotTests`.
  References live in `Snapshots/__Snapshots__/<TestFile>/<test>.<variant>.png`
  (excluded from the target in `Package.swift`). The assertion's `testName:`
  (default `#function`, e.g. `"testSectionRows()"`) picks the references, so
  a test can compare a second view against another test's references and
  record none of its own: `SurfacesSnapshotTests.testSectionRowsMatchTheRecipe`
  / `testSectionRowsFlatMatchTheRecipe` render the hand-built row-card recipe
  against `testSectionRows` / `testSectionRowsFlat` (`Layout.md`).
- `Unit/` — `imClampIndex`; `IMFlowLayout` (`FlowLayoutTests`: laid out
  directly over fixed-size boxes — default `spacing.sm`, `spacing`,
  `lineSpacing`, line height, the oversize clamp — and through `IMChipGroup`
  with fixed-size labels); calendar month-cell math (via `IMCalendar`'s laid-out height per
  week row); avatar initials + djb2 hue; the badge number's luminance
  rule (`BadgeTests`); the `.imBanner(item:onTap:)` call shapes (`BannerTests`: the
  one-argument form through the defaulted `onTap`, a trailing closure as the
  tap action, the labeled `onTap:`); the `.imSheet` `title:` call shapes
  (`SheetTests`: both forms take `title:` after `height:` and before the
  builder, and an omitted or `nil` title still resolves; `.imDiscardGuard(_:)`
  resolves inside either form's content and outside a sheet); the frosted fill and tile height
  (`SurfaceFillTests`: `IMTheme.Frosted.blurRadius` 24,
  `IMTheme.ActionGrid.tileHeight` 76, an `IMActionGridButton` laid out
  exactly that tall, a frosted card and button the size of their solid
  forms, and a frosted card nested in a solid card drawing nothing — the
  outer card's `ImageRenderer` pixels match its bare content's, light and
  dark); `IMTokens` defaults, `.imTokens`
  override/composition, derived insets, typography roles (`IMTheme.Typography`
  defaults, and an override reaching `IMSectionHeader`/`IMFieldLabel`/
  `IMPageHeader`/`IMListRow`/`IMTag` layout), Reduce-Motion resolvers, `IMSemantic`,
  `controlForeground` precedence, `IMOverlayActivePreferenceKey` OR-reduce;
  what VoiceOver reads (`AccessibilityTests`: a view hosted in
  swift-snapshot-testing's off-screen window exposes SwiftUI's accessibility
  nodes through the hosting view's `accessibilityElements`; the tests collect
  the elements and check an `.imRow` toggle and a banner each read as one
  element with the label once, a banner speaks its severity ahead of the
  title (none for info), a tappable banner is a button whose
  `accessibilityActivate()` runs its `onTap`, a tap action that sets a new
  banner keeps it (the banner dismisses before the action runs), the three
  bridged fields are named by their placeholder once filled and an empty one
  takes no label, an `IMCalendar` day with `onLongPress` offers a "Preview"
  custom action that passes the day's start (and none without it), a
  sheet's `title:` is a heading read ahead of the sheet's content (an
  untitled sheet adds no heading), a sheet's discard guard holds (the escape
  gesture, performed on the sheet's tap-outside catcher — its one unlabeled
  element — closes an unchanged sheet at once; with changes it leaves the
  sheet up and asks "Discard Changes?" with Keep Editing and Discard Changes,
  a titled `.page` sheet included; Keep Editing takes the prompt away and
  keeps the sheet, and Discard Changes closes it), an `.imArtPanelChrome` back chip reads
  "Back" and its title is a heading, an `.imRow` date picker's pills read as
  the system pills do (side by side, buttons named by their text; alone,
  "Date Picker" / "Time Picker" valued with it), show the full date whatever
  today is ("Dec 31, 2027"), follow the locale ("18 Jun 2025", "09:41" in
  en_GB), and carry `.notEnabled` when disabled,
  `.imStatusBarEdge()` adds no element, an `IMSlider` row is the native
  slider alone (its label text and icon/text decorations add no element), an
  `IMStepper` whose custom label is hidden from VoiceOver is the native
  stepper alone (`testHiddenCustomLabelLeavesTheStepperAlone`) while the
  string form lists its title, then the stepper
  (`testStringStepperListsItsTitleThenTheStepper`), and
  an `IMCardStack` is its top card alone, read as one element (the peeks add
  no element, even when they are buttons or labeled images) — an event
  stack offers "Swipe Right" / "Swipe Left", or the names the caller gives
  ("Like" / "Pass"), and a named swipe flings, then reports its direction;
  a bound stack offers Next and
  Previous only where there is a card to move to (both when it wraps), and
  Previous steps the index back at once while Next moves it after the fling —
  UIKit's own `UITextField`, `UISlider` and `UIStepper` accessibility loads
  only while an assistive technology runs, so for a field they read the label
  the bridge sets and the field's text, and a slider or stepper is listed
  with no label or value);
  `.imFocused` (`FocusTests`: two `IMTextField`s bound to one focus value —
  setting the binding focuses the field it names and moving it moves focus,
  `nil` resigns, `becomeFirstResponder()` writes the binding at once and
  `resignFirstResponder()` clears it on the next main-actor turn, a handoff
  ends on the new field after that deferred write, a field re-focused before
  it keeps the binding, removing the focused field clears it, and Return's
  `onSubmit` advances it; the form stays in
  swift-snapshot-testing's off-screen window for the whole test: a
  `UIHostingController` subclass remembers the window from `viewDidAppear`
  during one harness render and goes back in as its root, since the harness
  takes the view out of the window after rendering);
  the card stack's commit rule (`CardStackCommitTests`: a plain fling
  commits to its side, a release that reverses short of its new side's
  thresholds snaps back and one thrown past them commits there, and a
  late-begun flick goes with its velocity); the horizontal-only pan
  (`HorizontalPanGestureTests`: it begins only when the travel and the
  velocity lean horizontal, and the projected end follows the velocity);
  the bound card stack's index math (`CardStackWindowTests`: the window at an
  index, steps stopping at the ends unless wrapping, how a change between two
  windows reads, and the identity rule — a card coming back or going round
  takes a fresh identity, and `testNoIdentityIsEverDrawnTwice` walks eight
  deck shapes through 300 steps with the stack's own bookkeeping replayed
  outside the view); the bound stack stepping in real time
  (`CardStackMotionTests`: solid-colour cards hosted in swift-snapshot-testing's
  off-screen window, the second hosted-window user after `FocusTests`, with
  real-time run-loop pumping so animations and completions play out — after
  Next then Previous at several timings, a fling then Previous, a
  three-card deck with and without wrapping, and a one-deep step right and
  back, the stack's centre shows the top card at rest; about 30 s of suite
  time);
  `.imStatusBarEdge()` adds no inset (`ScrollEdgeTests`: a scroll view's
  content starts at the 62 pt safe-area top with and without it, laid out in
  swift-snapshot-testing's off-screen window — the soft edge itself is drawn
  by the system, which the snapshot renderer doesn't capture);
  `IMReorderableCardList.Coordinator` diffable id rebuild, and the list's
  size in a `ScrollView` (`ReorderableCardListTests`, hosted in
  swift-snapshot-testing's off-screen window and re-rendered in place: with
  `.scrollDisabled(true)` its cards' height, following a removal, and at an
  accessibility text size the realized content height on every layout pass;
  otherwise its frame);
  `IMTabsBuilder`
  statement forms (`if`, `if`/`else`, `switch`, `for`, `if #available`);
  compile-level `IMListRow`/`IMToolbar` single-trailing-closure call shapes
  pinned by resolved generic type, and `IMReorderableRowList`'s (a lone
  trailing closure is the content, skipping the defaulted `actions:`, and a
  trailing closure after `actions:` is the content too)
  (`TrailingClosureSlotTests`); `IMCalendar`'s
  call shapes — `(month:selection:)`, a lone trailing closure as `markers`,
  and `(month:selection:markers:onLongPress:)` (`CalendarTests`); the row recipe
  (`RowPaddingTests`: 22 pt above and below the text of a custom row (64 pt for
  one headline line), one- and two-line `IMListRow`, `.imRow` `LabeledContent`,
  a menu picker, and `IMTextField`; stepper and toggle rows taller than a text
  row; text at 16 pt — the text field's `UIHostingController` is rendered
  once through swift-snapshot-testing's own off-screen window
  (`Snapshotting.image(on:).snapshot(host).run`), since its UIKit bridge lays
  out neither under `ImageRenderer` nor in a view with no window, hostless
  tests have no `UIWindowScene` for `UIWindow(windowScene:)`, and `UIWindow()`
  / `init(frame:)` are deprecated on iOS 26); harness self-checks.

**Preview structs are the snapshot subjects.** Every `*PreviewContent` struct
in `Sources/` is internal (never `private`) so tests render it through
`@testable import iOSMtrls`, wrapped exactly as its `#Preview` wraps it;
`@Previewable` state becomes `.constant(...)`. A new component's preview
content gets a light + dark snapshot test.

**Rendering contract** (`SnapshotSupport.swift`):

- iPhone 17 Pro portrait geometry: 402 × 874 pt, @3x, safe area 62 / 34; traits
  phone, compact/regular, content size `.large`, LTR. Variants: `light`,
  `dark`, `axXL` (accessibility XL, light), `rtl` (light).
- Environment pins: locale `en_US`, time zone `America/New_York` (also forced
  process-wide via `TZ` + `NSTimeZone.resetSystemTimeZone()` so preview code
  reading `Calendar.current` agrees), Gregorian calendar, animations disabled,
  `_accessibilityReduceMotion` false (true only for the skeleton, which is the
  only clock-free shimmer path).
- `OfflineURLProtocol` fails every request instantly; remote-image fixtures
  render their fallback. `Date()` in previews becomes `SnapshotClock.reference`
  (18 June 2025); calendar fixtures show past months, so the wall-clock
  "today" ring never renders (and is not covered).
- `SettlingHostingController` pumps the run loop after appearing until two
  consecutive 1x renders match, so `onGeometryChange` / preference / navigation
  state lands before capture; a fixture that never settles in 30 passes fails.
- Renders through swift-snapshot-testing's off-screen window with
  `CALayer.render(in:)` (`drawHierarchyInKeyWindow` needs a host app). That
  renderer does **not** rasterize `IMBackdropBlur` (modal backdrops show the
  page unblurred under the scrim) or iOS 26 Liquid Glass control parts
  (`Toggle` knobs, `Slider` thumbs, segmented selection). Everything iOSMtrls
  draws itself — fills, shadows, hairlines, text, layout — is captured.

**Comparison:** `precision 1.0`, `perceptualPrecision 0.995` (per-pixel
ΔE ≤ 0.5, below the ~1.0 just-noticeable difference). Identical code renders
byte-identical images on the pinned simulator, so references normally match on
the exact-bytes fast path; the ΔE budget only absorbs cross-machine
anti-aliasing noise. It catches a 1 pt padding shift, a missing 0.5 pt dark
hairline, and a one-point alpha change in a `.medium` shadow layer (0.98 would
miss the last).

**Recording:** a missing reference is recorded and the test fails. To
re-record on purpose, run the tests with `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all`
(or `failed`) and review every changed PNG. Never re-record to make a change
that is supposed to be pixel-identical pass. References were recorded with
Xcode 27.2 on the iPhone 17 Pro / iOS 26.5 simulator in the default `en_US`
region; another device type or runtime renders differently.

**CI:** `.github/workflows/ci.yml` (push + pull_request, `macos-26`, newest
installed Xcode 26+): pins an iPhone 17 Pro / iOS 26.5 simulator (downloads the
runtime if missing), builds the package, runs the tests with
`TEST_RUNNER_SNAPSHOT_TESTING_RECORD=never` (uploads the `.xcresult` with
snapshot diffs on failure), installs XcodeGen, generates and builds the Demo,
and fails if the motion-policy grep prints anything. All steps are inline
commands — no script files.

## See also
- `Demo.md` — catalog app structure (Pages/registry) and adding components to it.
- `DemoScenes.md` — the demo's realistic scenes (the motion lint gates their code).
