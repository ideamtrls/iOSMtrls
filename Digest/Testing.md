---
scope: The XCTest and snapshot suite and CI — running and re-recording tests, the rendering contract, what each test file covers, hostless window and accessibility techniques, and the GitHub Actions workflow.
globs: [.github/workflows/ci.yml, Tests/iOSMtrlsTests/Snapshots/AdaptiveLayoutSnapshotTests.swift, Tests/iOSMtrlsTests/Snapshots/CollectionsSnapshotTests.swift, Tests/iOSMtrlsTests/Snapshots/ContentSnapshotTests.swift, Tests/iOSMtrlsTests/Snapshots/ControlsSnapshotTests.swift, Tests/iOSMtrlsTests/Snapshots/FoundationsSnapshotTests.swift, Tests/iOSMtrlsTests/Snapshots/ListsSnapshotTests.swift, Tests/iOSMtrlsTests/Snapshots/SurfacesSnapshotTests.swift, Tests/iOSMtrlsTests/Support/Fixtures.swift, Tests/iOSMtrlsTests/Support/LayoutProbe.swift, Tests/iOSMtrlsTests/Support/SnapshotSupport.swift, Tests/iOSMtrlsTests/Unit/AccessibilityTests.swift, Tests/iOSMtrlsTests/Unit/AvatarTests.swift, Tests/iOSMtrlsTests/Unit/BadgeTests.swift, Tests/iOSMtrlsTests/Unit/BannerTests.swift, Tests/iOSMtrlsTests/Unit/CalendarMonthTests.swift, Tests/iOSMtrlsTests/Unit/CalendarTests.swift, Tests/iOSMtrlsTests/Unit/CardStackCommitTests.swift, Tests/iOSMtrlsTests/Unit/CardStackMotionTests.swift, Tests/iOSMtrlsTests/Unit/CardStackWindowTests.swift, Tests/iOSMtrlsTests/Unit/FloatingActionButtonTests.swift, Tests/iOSMtrlsTests/Unit/FlowLayoutTests.swift, Tests/iOSMtrlsTests/Unit/FocusTests.swift, Tests/iOSMtrlsTests/Unit/HorizontalPanGestureTests.swift, Tests/iOSMtrlsTests/Unit/ImagePipelineTests.swift, Tests/iOSMtrlsTests/Unit/IndexClampTests.swift, Tests/iOSMtrlsTests/Unit/PanelChromeTests.swift, Tests/iOSMtrlsTests/Unit/ReorderableCardListTests.swift, Tests/iOSMtrlsTests/Unit/RowPaddingTests.swift, Tests/iOSMtrlsTests/Unit/ScrollEdgeTests.swift, Tests/iOSMtrlsTests/Unit/SheetTests.swift, Tests/iOSMtrlsTests/Unit/SnapshotHarnessTests.swift, Tests/iOSMtrlsTests/Unit/SurfaceFillTests.swift, Tests/iOSMtrlsTests/Unit/TabsBuilderTests.swift, Tests/iOSMtrlsTests/Unit/TokensTests.swift, Tests/iOSMtrlsTests/Unit/TrailingClosureSlotTests.swift, Tests/iOSMtrlsTests/Unit/TypographyTests.swift]
keywords: [tests, XCTest, hostless, snapshot, swift-snapshot-testing, assertComponentSnapshots, PreviewContent, rendering contract, reference images, __Snapshots__, re-record, TEST_RUNNER_SNAPSHOT_TESTING_RECORD, IM_SNAPSHOT_EXACT, GeometryRecorder, off-screen window, ci, github actions]
updated: 2026-11-05
---

# Testing

How the XCTest and snapshot suite and CI work, and what each test file covers; the behavior a test pins is described in that component's digest.

## Where things live
- CI: `.github/workflows/ci.yml`.
- Snapshot harness: `Tests/iOSMtrlsTests/Support/SnapshotSupport.swift` — the rendering contract (below) and `assertComponentSnapshots(_ variants:reduceMotion:of:)`, the one assertion every snapshot test calls; `SnapshotDevice`, `SnapshotVariant`, `SnapshotClock`, `SnapshotProcess`, `OfflineURLProtocol`, `SettlingHostingController`.
- Layout probes: `Tests/iOSMtrlsTests/Support/LayoutProbe.swift` — `GeometryRecorder` (the latest size, every size in order as `sizes`, frames by id), `.recordSize(into:)`, `.recordFrame(into:id:in:)`, and `performLayout(of:width:)` (a 1x `ImageRenderer` pass, which rounds a line of text up to a whole point), for asserting on geometry from layout code.
- Shared fixtures: `Tests/iOSMtrlsTests/Support/Fixtures.swift` — `PlaceholderScene`, `SampleItem`, and `SampleCard`.
- Snapshot tests: `Tests/iOSMtrlsTests/Snapshots/*SnapshotTests.swift`. References: `Tests/iOSMtrlsTests/Snapshots/__Snapshots__/<TestClass>/<test>.<variant>.png`, excluded from the target in `Package.swift`.
- Unit tests: `Tests/iOSMtrlsTests/Unit/`.
- Snapshot subjects: the internal `*PreviewContent` structs beside each component under `Sources/`.

## Running the tests

`xcodebuild -scheme iOSMtrls -destination 'platform=iOS Simulator,id=<iPhone 17 Pro, iOS 26.5>' -derivedDataPath <dd> test`
(add `-only-testing:iOSMtrlsTests/<TestClass>` to run one class). XCTest
throughout; every test class is `@MainActor` except the pure-math ones
(`CardStackCommitTests`, `CardStackWindowTests`, `HorizontalPanGestureTests`,
`IndexClampTests`). Tests run **hostless** — the `xctest` process has no
`UIApplication`, `UIWindowScene`, or key window.

## Snapshot tests

One file per area. The default variants are light + dark; a test
passes its own list where it needs another (`[.light]`, `[.accessibilityText]`,
`[.light, .dark, .rightToLeft]`):

- `FoundationsSnapshotTests` — elevation, hairline, the `.imTokens` override.
- `SurfacesSnapshotTests` — frames (card, frosted card, disclosure, panels,
  section, toolbar) and overlays (sheet, banner, toast, alert, actions and
  loading overlays, the spotlight, backdrops).
- `ControlsSnapshotTests` — buttons, the action grid, the floating action hub,
  text inputs, pickers.
- `ListsSnapshotTests` — list rows and cards, both reorderable lists, the
  swipeable row.
- `ContentSnapshotTests` — read-only display: avatar, badge, calendar, tag,
  timeline, remote image, art backdrop, skeleton, progress, empty state, headers,
  divider, labeled content, selection mark.
- `CollectionsSnapshotTests` — card stack, carousel, chip group, page indicator,
  tabs.
- `AdaptiveLayoutSnapshotTests` — `axXL` and `rtl` over a representative set, plus
  the rows that stack at accessibility sizes and the ones whose small controls
  stay trailing.

Inline fixtures in these files cover states the previews don't show, built on
`PlaceholderScene` where an overlay needs a page. Gesture-driven states (mid-drag,
fling) have no programmatic entry point, so they have no references.

The assertion's `testName:` (default `#function`, e.g. `"testSectionRows()"`)
picks the references, so a test can compare a second view against another test's
references and record none of its own:
`SurfacesSnapshotTests.testSectionRowsMatchTheRecipe` /
`testSectionRowsFlatMatchTheRecipe` render the hand-built row-card recipe against
`testSectionRows` / `testSectionRowsFlat` (`Layout.md`).

## Unit tests

Their exact expectations live in each component's digest file:

- `AccessibilityTests` — what VoiceOver reads: the `.imRow` toggle, banners (one
  element, severity, tap action), the three bridged fields' names, `IMTextEditor`'s
  placeholder, `IMCalendar` days (selected, event count, today, the "Preview"
  action), `.imRow` date-picker pills (readings, full date, locale, time zone,
  calendar, disabled), `.imStatusBarEdge()`, sheet titles and the discard guard,
  `.imArtPanelChrome`, `IMChipGroup` selection, `IMCardStack` (top card only, its
  swipe actions), `IMRemoteImage` labels, `IMSlider` and `IMStepper` rows.
- `AvatarTests` — `IMAvatar.extractInitials`, the djb2 `hue(for:)` against values
  from an independent implementation, the size presets' diameters.
- `BadgeTests` — the count number's luminance rule (`IMBadge.numberColor(on:)`,
  `relativeLuminance(of:)`).
- `BannerTests` — `.imBanner(item:onTap:)` call shapes: the one-argument form
  through the defaulted `onTap`, a trailing closure as the tap action, the labeled
  `onTap:`.
- `CalendarMonthTests` — `IMCalendar`'s private month-cell math, read from its
  laid-out height per week row.
- `CalendarTests` — `IMCalendar` call shapes: `(month:selection:)`, a lone trailing
  closure as `markers`, `(month:selection:markers:onLongPress:)`.
- `CardStackCommitTests` — the release rule, `IMCardStackCommit.side(dx:predictedDX:width:)`.
- `CardStackMotionTests` — a bound stack stepping in real time: solid-colour cards
  in a kept window, with run-loop pumping so animations and completions play out,
  then the stack's centre pixel must show the top card. It waits about 30 s of real
  time, far more than any other class.
- `CardStackWindowTests` — the bound stack's index math (`IMCardStackWindow`,
  `IMCardStackStep`) and identity rule (`IMCardStackPass`);
  `testNoIdentityIsEverDrawnTwice` replays the stack's bookkeeping outside the view.
- `FloatingActionButtonTests` — the lift's animation with and without Reduce Motion.
- `FlowLayoutTests` — `IMFlowLayout` laid out directly over fixed-size boxes
  (default `spacing.sm`, `spacing`, `lineSpacing`, line height, the oversize clamp,
  the measured lines holding around a rigid oversized item)
  and through `IMChipGroup` with fixed-size labels.
- `FocusTests` — `.imFocused`: two `IMTextField`s bound to one focus value in a kept
  window, through setting, clearing, handoff, removal, and Return's `onSubmit`.
- `HorizontalPanGestureTests` — `IMHorizontalPanGesture.leansHorizontal` and
  `projectedDistance`.
- `ImagePipelineTests` — `IMImagePipeline`'s memory cache, in-flight dedupe, and
  failures. Each pipeline gets its own session with `ImageStubURLProtocol`, leaving
  `OfflineURLProtocol` on `URLSession.shared` untouched.
- `IndexClampTests` — `imClampIndex`.
- `PanelChromeTests` — `.imPanelChrome` content starts one bar height below the safe
  area, with and without a trailing accessory.
- `ReorderableCardListTests` — `IMReorderableCardList.Coordinator`'s diffable id
  rebuild, and the list's size in a `ScrollView`, re-rendered in place, including
  under a token override and an inherited surface style. The drop
  write-back is not covered: it fires only from a real drag session and takes an
  `NSDiffableDataSourceTransaction`, which has no public initializer.
- `RowPaddingTests` — the row recipe across custom rows, `IMListRow`, `.imRow`
  `LabeledContent`, the menu picker, `IMStepper`, the `.imRow` toggle, and
  `IMTextField`.
- `ScrollEdgeTests` — `.imStatusBarEdge()` adds no inset.
- `SheetTests` — `.imSheet` `title:` call shapes in both forms, and `.imDiscardGuard(_:)`
  resolving inside either form's content and outside a sheet.
- `SnapshotHarnessTests` — the harness's own pins: the process time zone, fixture
  dates in past months, an offline `URLSession.shared`.
- `SurfaceFillTests` — `IMTheme.Frosted.blurRadius` 24, `IMTheme.ActionGrid.tileHeight`
  76, an `IMActionGridButton` laid out exactly that tall, a frosted card and button
  the size of their solid forms, and a frosted card nested in a solid card drawing
  nothing (the outer card's `ImageRenderer` pixels match its bare content's, light
  and dark).
- `TabsBuilderTests` — `IMTabsBuilder` statement forms (`if`, `if`/`else`, `switch`,
  `for`, `if #available`).
- `TokensTests` — `IMTokens` defaults, `.imTokens` override and composition, derived
  insets, the Reduce Motion resolvers, `IMSemantic`, `controlForeground` precedence,
  `IMOverlayActivePreferenceKey`'s OR-reduce.
- `TrailingClosureSlotTests` — compile-level `IMListRow`, `IMToolbar`, `IMSlider`, and
  `IMReorderableRowList` trailing-closure call shapes, pinned by resolved generic
  type.
- `TypographyTests` — `IMTheme.Typography` defaults, and an override reaching
  `IMSectionHeader`, `IMFieldLabel`, `IMPageHeader`, `IMListRow`, and `IMTag` layout.

## Getting a window while hostless

UIKit-bridged views and safe-area geometry need
a window, but there is no `UIWindowScene` for `UIWindow(windowScene:)`, and `UIWindow()`
and `init(frame:)` are deprecated on iOS 26. So a test renders its host once through
swift-snapshot-testing's own off-screen window,
`Snapshotting<UIViewController, UIImage>.image(on: SnapshotDevice.config).snapshot(host).run { _ in … }`,
and reads what that leaves behind (`AccessibilityTests`, `PanelChromeTests`,
`ReorderableCardListTests`, `RowPaddingTests`, `ScrollEdgeTests`). The harness takes the
view out of the window after rendering. A test that needs it to stay (`FocusTests`,
`CardStackMotionTests`) uses a private `WindowKeepingHost`, a `UIHostingController`
subclass that remembers the window from `viewDidAppear` and goes back in as its root.

## Reading accessibility while hostless

A view hosted that way exposes SwiftUI's
accessibility nodes through the hosting view's `accessibilityElements`;
`AccessibilityTests`' `accessibilityElements(in:)` collects them in order, and
`accessibilityElements(in:until:)` re-renders for up to two seconds for a presentation
that state drives. UIKit's own `UITextField`, `UISlider`, and `UIStepper` accessibility
loads only while an assistive technology runs, so the collector special-cases them: a
field reads the label the bridge sets and its text, and a slider or stepper is listed
with no label or value.

## Preview structs are the snapshot subjects

Every `*PreviewContent` struct
in `Sources/` is internal (never `private`) so tests render it through
`@testable import iOSMtrls`, wrapped exactly as its `#Preview` wraps it;
`@Previewable` state becomes `.constant(...)`. A new component's preview
content gets a light + dark snapshot test.

## Rendering contract

In `SnapshotSupport.swift`:

- iPhone 17 Pro portrait geometry: 402 × 874 pt, @3x, safe area 62 / 34; traits
  phone, compact/regular, content size `.large`, LTR. Variants: `light`,
  `dark`, `axXL` (accessibility XL, light), `rtl` (light). The geometry holds on
  any simulator, but text and layer contents rasterize at the simulator screen's
  scale, so references match only on the pinned simulator.
- Environment pins: locale `en_US`, time zone `America/New_York` (also forced
  process-wide via `TZ` + `NSTimeZone.resetSystemTimeZone()` so preview code
  reading `Calendar.current` agrees), Gregorian calendar, animations disabled,
  `_accessibilityReduceMotion` false (true only for the skeleton, which is the
  only clock-free shimmer path).
- `OfflineURLProtocol` fails every request instantly; remote-image fixtures
  render their fallback. `Date()` in previews becomes `SnapshotClock.reference`
  (18 June 2025); calendar fixtures show past months, so the wall-clock
  "today" circle never renders (and is not covered).
- `SettlingHostingController` pumps the run loop after appearing until two
  consecutive 1x renders match, so `onGeometryChange` / preference / navigation
  state lands before capture; a fixture that never settles in 30 passes fails.
- Renders through swift-snapshot-testing's off-screen window with
  `CALayer.render(in:)` (`drawHierarchyInKeyWindow` needs a host app). That
  renderer does **not** rasterize `IMBackdropBlur` (modal backdrops show the
  page unblurred under the scrim) or iOS 26 Liquid Glass control parts
  (`Toggle` knobs, `Slider` thumbs, segmented selection). It also draws neither
  a scrolled scroll view nor the system's soft scroll edge, so a scrolled state
  comes from a preview parameter that offsets the content
  (`ArtPanelChromePreviewContent(isScrolled:)`,
  `TitledSheetPreviewContent(listOffset:)`). Everything iOSMtrls draws itself —
  fills, shadows, hairlines, text, layout — is captured.

## Comparison

`precision 1.0`, `perceptualPrecision 0.995` (per-pixel
ΔE ≤ 0.5, below the ~1.0 just-noticeable difference). Identical code renders
byte-identical images on the pinned simulator, so references normally match on
the exact-bytes fast path; the ΔE budget only absorbs cross-machine
anti-aliasing noise. It catches a 1 pt padding shift, a missing 0.5 pt dark
hairline, and a one-point alpha change in a `.medium` shadow layer (0.98 would
miss the last), but can forgive a one-point alpha change in a soft `.low` shadow.
For a change that claims to be pixel-identical, run with
`TEST_RUNNER_IM_SNAPSHOT_EXACT=1` (`IM_SNAPSHOT_EXACT=1` in the test
environment), which sets `perceptualPrecision` to 1 and demands byte-identical
output.

## Recording

A missing reference is recorded and the test fails. To
re-record on purpose, run the tests with `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all`
(or `failed`) and review every changed PNG. Never re-record to make a change
that is supposed to be pixel-identical pass. References are recorded with
Xcode 27.2 on the iPhone 17 Pro / iOS 26.5 simulator in the default `en_US`
region; another device type or runtime renders differently.

## CI

`.github/workflows/ci.yml` (push + pull_request, `macos-26`, newest
installed Xcode 26+): pins an iPhone 17 Pro / iOS 26.5 simulator (downloads the
runtime if missing), builds the package, runs the tests with
`TEST_RUNNER_SNAPSHOT_TESTING_RECORD=never` (uploads the `.xcresult` with
snapshot diffs on failure), installs XcodeGen, generates and builds the Demo,
and fails if the motion-policy grep prints anything. All steps are inline
commands.

## See also
- `Build.md` — building the package and Demo, and the motion-policy grep CI runs.
