---
scope: The XCTest unit suite and the Demo UI tests — running tests, what each test file covers, the shared pins and fixtures, layout probes, and the hostless window and accessibility techniques.
globs: [Tests/iOSMtrlsTests/Support/Fixtures.swift, Tests/iOSMtrlsTests/Support/LayoutProbe.swift, Tests/iOSMtrlsTests/Support/SnapshotSupport.swift, Tests/iOSMtrlsTests/Support/StyleProbe.swift, Tests/iOSMtrlsTests/Unit/ContentBackgroundTests.swift, Tests/iOSMtrlsTests/Unit/AccessibilityTests.swift, Tests/iOSMtrlsTests/Unit/ArtWashTests.swift, Tests/iOSMtrlsTests/Unit/AvatarTests.swift, Tests/iOSMtrlsTests/Unit/BadgeTests.swift, Tests/iOSMtrlsTests/Unit/BannerTests.swift, Tests/iOSMtrlsTests/Unit/ButtonPairTests.swift, Tests/iOSMtrlsTests/Unit/CalendarMonthTests.swift, Tests/iOSMtrlsTests/Unit/CalendarTests.swift, Tests/iOSMtrlsTests/Unit/CardStackCommitTests.swift, Tests/iOSMtrlsTests/Unit/CardStackMotionTests.swift, Tests/iOSMtrlsTests/Unit/CardStackWindowTests.swift, Tests/iOSMtrlsTests/Unit/ChipTests.swift, Tests/iOSMtrlsTests/Unit/ColorPickerTests.swift, Tests/iOSMtrlsTests/Unit/FloatingActionButtonTests.swift, Tests/iOSMtrlsTests/Unit/FlowLayoutTests.swift, Tests/iOSMtrlsTests/Unit/FocusTests.swift, Tests/iOSMtrlsTests/Unit/HorizontalPanGestureTests.swift, Tests/iOSMtrlsTests/Unit/IconButtonTests.swift, Tests/iOSMtrlsTests/Unit/ImagePipelineTests.swift, Tests/iOSMtrlsTests/Unit/IndexClampTests.swift, Tests/iOSMtrlsTests/Unit/LazyArtRowsTests.swift, Tests/iOSMtrlsTests/Unit/PanelChromeTests.swift, Tests/iOSMtrlsTests/Unit/ReorderableCardListTests.swift, Tests/iOSMtrlsTests/Unit/ReorderableRowListTests.swift, Tests/iOSMtrlsTests/Unit/RowPaddingTests.swift, Tests/iOSMtrlsTests/Unit/ScrollEdgeTests.swift, Tests/iOSMtrlsTests/Unit/SegmentedControlTests.swift, Tests/iOSMtrlsTests/Unit/SheetTests.swift, Tests/iOSMtrlsTests/Unit/SnapshotHarnessTests.swift, Tests/iOSMtrlsTests/Unit/OverlayExitTests.swift, Tests/iOSMtrlsTests/Unit/SpotlightTests.swift, Tests/iOSMtrlsTests/Unit/SurfaceFillTests.swift, Tests/iOSMtrlsTests/Unit/SurfaceLookTests.swift, Tests/iOSMtrlsTests/Unit/SurfaceStateTests.swift, Tests/iOSMtrlsTests/Unit/TabsBuilderTests.swift, Tests/iOSMtrlsTests/Unit/TabsSurfaceTests.swift, Tests/iOSMtrlsTests/Unit/TagTests.swift, Tests/iOSMtrlsTests/Unit/ToastTests.swift, Tests/iOSMtrlsTests/Unit/TokensTests.swift, Tests/iOSMtrlsTests/Unit/TrailingClosureSlotTests.swift, Tests/iOSMtrlsTests/Unit/TypographyTests.swift, Demo/UITests/PanelSwipeBackTests.swift, Demo/UITests/ReorderPageDragTests.swift]
keywords: [contrast, luminance, column(of:_:), _accessibilityReduceTransparency, Reduce Transparency, layer.render, tests, XCTest, unit tests, UI tests, XCUITest, DemoUITests, PanelSwipeBackTests, ReorderPageDragTests, real touches, hostless, swift-snapshot-testing, off-screen window, SnapshotDevice, SnapshotClock, SnapshotProcess, OfflineURLProtocol, WindowKeepingHost, GeometryRecorder, LayoutProbe, LookProbe, renderedPixel, referencePixel, assertPixel, SampleItem, xcodebuild test]
updated: 2026-11-14
---

# Testing

How the XCTest unit suite and the Demo UI tests work and what each test file covers; the behavior a test pins is described in that component's digest.

## Where things live
- Shared pins: `Tests/iOSMtrlsTests/Support/SnapshotSupport.swift` (below) — `SnapshotDevice`, `SnapshotClock`, `SnapshotProcess`, `OfflineURLProtocol`.
- Style probes: `Tests/iOSMtrlsTests/Support/StyleProbe.swift` — `renderedColor(of:scheme:background:tokens:)` (the premultiplied sRGB bytes a shape style paints, so styles can be compared), `BackgroundProbe`/`BackgroundProbeView` (records the `imContentBackground` a view sits on), `LookProbe`/`LookProbeView` (records the `imSurfaceLook` a view resolves), and the pixel pins: `renderedPixel(of:at:scheme:width:)` (the sRGB red, green and blue of the 2x pixel at a point, in points, of a view laid out `width` wide, 402 by default; premultiplied, so give the view an opaque background; a point outside the render throws), `referencePixel(of:scheme:over:)` (what a shape style composites to over a color, for comparing a surface against the constant it should draw rather than a literal) and `assertPixel(_:_:within:_:)` (each channel within a tolerance, 2 by default); and the contrast measures: `column(of:_:)` (the sRGB bytes down a view's middle column at 1x, everything text there would sit on), `luminance(_:)` (relative luminance of sRGB bytes) and `contrast(_:_:)` (the ratio between two luminances), which `ArtWashTests` and `TagTests` share.
- Layout probes: `Tests/iOSMtrlsTests/Support/LayoutProbe.swift` — `GeometryRecorder` (the latest size, every size in order as `sizes`, frames by id), `.recordSize(into:)`, `.recordFrame(into:id:in:)`, and `performLayout(of:width:)` (a 1x `ImageRenderer` pass, which rounds a line of text up to a whole point), for asserting on geometry from layout code.
- Shared fixtures: `Tests/iOSMtrlsTests/Support/Fixtures.swift` — `SampleItem` (`stories`), which the sheet and reorderable-list tests build from.
- Unit tests: `Tests/iOSMtrlsTests/Unit/`.
- UI tests: `Demo/UITests/`, the Demo project's `DemoUITests` target.

## Running the tests

`xcodebuild -scheme iOSMtrls -destination 'platform=iOS Simulator,id=<iPhone 17 Pro, iOS 26.5>' -derivedDataPath <dd> test`
(add `-only-testing:iOSMtrlsTests/<TestClass>` to run one class). XCTest
throughout; every test class is `@MainActor` except the pure-math ones
(`CardStackCommitTests`, `CardStackWindowTests`, `HorizontalPanGestureTests`,
`IndexClampTests`). Tests run **hostless** — the `xctest` process has no
`UIApplication`, `UIWindowScene`, or key window.

**Boot the simulator and connect an accessibility client first.** On a freshly
booted simulator (the state `xcodebuild` boots one in) SwiftUI builds no
accessibility nodes for the hostless hosting views, so every test that reads
elements (`AccessibilityTests`, `CardStackMotionTests`, `OverlayExitTests`) finds
none and fails, on any commit. Once a client has connected they pass:
`xcrun simctl boot <sim> && axe describe-ui --udid <sim>` before `xcodebuild test`.

## Unit tests

Their exact expectations live in each component's digest file:

- `AccessibilityTests` — what VoiceOver reads: the `.imRow` toggle, banners (one
  element, severity, tap action), the three bridged fields' names, `IMTextEditor`'s
  placeholder, `IMCalendar` days (selected, event count, today, the "Preview"
  action), `.imRow` date-picker pills (readings, full date, locale, time zone,
  calendar, disabled), `.imStatusBarEdge()`, sheet titles and the discard guard, a held reorderable swipeable row's action order,
  `.imArtPanelChrome`, `IMChipGroup` selection, `IMSegmentedControl` segments (buttons, only the
  chosen one selected; a tap chooses its value and keeps it), `IMCardStack` (top card only, its
  swipe actions), `IMRemoteImage` labels, `IMSlider` and `IMStepper` rows, `IMIconButton`'s text form (named by
  `accessibilityLabel`) and on state (the button-style `Toggle`'s traits and value), and
  `.imKeepsPlace` roots (only the showing one has elements, scrolling or not).
- `ArtWashTests` — the art recipe's guarantee on rendered pixels: the art backdrop over
  a black and a white cover, and art rows scanned down the middle through every band
  blend (white/black, black/white and two saturated sets), in both modes — the art's
  primary text ≥ 8.5:1 and secondary ≥ 5.5:1 everywhere; no rows and a clear picture
  render the page color exactly; the art's destructive reds ≥ 4.7:1 over a black and a
  white cover; `Frosted.tint` ≥ 4.5:1 on the frosted fill and highlight over the
  backdrop on a black and a white cover; `Frosted.secondaryText` and `Frosted.tint`
  ≥ 4.5:1 on the tint (`Frosted.embeddedFill` over the frosted fill) over the
  backdrop on a black and a white cover; the destructive role in the stock red on
  `.frosted` ≥ 4.5:1 on the frosted fill and on the tint over it, over a black and a
  white cover (`testDestructiveHoldsOnFrostOverArt`); `IMArtWash.holdsSecondary(in:)` thresholds;
  art rows of which only some report (what a lazy stack hands the layer) draw those
  rows' bands as the whole stack does, and run on past them with no step over 3.
- `AvatarTests` — `IMAvatar.extractInitials`, the djb2 `hue(for:)` against values
  from an independent implementation, the size presets' diameters.
- `BadgeTests` — the count number's luminance rule (`IMBadge.numberColor(on:)`,
  `relativeLuminance(of:)`).
- `BannerTests` — `.imBanner(item:onTap:)` call shapes: the one-argument form
  through the defaulted `onTap`, a trailing closure as the tap action, the labeled
  `onTap:`; and the scrim under Reduce Transparency: in a frosted app over a black
  screen in light mode, the pixel 4 pt in from the top leading corner (the scrim's
  opaque top, beside the card) is `referencePixel` of `Surface.primary`, and isn't
  without Reduce Transparency.
- `ButtonPairTests` — `IMButtonPair` laid out at a phone's page width (370 pt): short
  labels share the row at equal widths, a label too long for half the row stacks the
  pair at full width, and short labels stack at an accessibility text size.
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
- `ChipTests` — an unselected `IMChipGroup` chip draws `quietChipFill` in a solid
  app (light and dark) and the tint on frost, and a selected one the accent in
  either setting (`renderedPixel` 6 pt into the first chip against
  `referencePixel` of the constant).
- `ColorPickerTests` — the embedded system color picker's height: `IMColorPickerHeights`
  (the estimate before any report, a report taken by the reporting picker and then by
  pickers that haven't reported at its width, a later report replacing it, a report
  holding only at its width and opacity setting), and `IMSystemColorPicker` laid out
  in the off-screen window at the height the shared memory holds for its width, with
  opacity and without. The picker draws in another process and never reports while
  hostless, so a test hands the memory the report.
- `ContentBackgroundTests` — `IMTheme.Text.primary`/`.secondary` resolved on each
  `IMContentBackground` in both modes (rendered pixels: system labels on `.surface`,
  the frosted secondary on `.frosted`, the fixed tone colors on `.art`, primary for
  secondary where the art's washes don't hold it, the destructive token off art
  and the art's reds on it), what elevated cards (solid, frosted, tinted, and
  solid on frost or art in a solid app), a button in a frosted app, nested cards
  and flat rows tell their content (a flat row in a frosted app puts it on frost
  over art and on frost, and draws exactly the tint on frost, out to its edge:
  `renderedPixel` against `referencePixel` of the constant; in a container that
  fills its rows it draws nothing and passes the background on), the tone the art
  reports up the tree (and
  `.imStatusBarTone`, and none from a hidden kept-place root), the status bar
  style each choice resolves to, and an empty state on dark art drawing light
  text in light mode.
- `FloatingActionButtonTests` — the lift's animation with and without Reduce Motion;
  the clearance `.imFloatingActionsClearance()` leaves, alone, in a hub with a raised
  `bottomInset`, and under a `spacing.xl` override; and a frosted app drawing the +
  frosted: 8 pt in from its leading edge, halfway down, on white, the solid button is
  opaque white and the frosted one isn't (`ImageRenderer` draws the blur as a
  placeholder, so only the difference from solid is pinned).
- `FlowLayoutTests` — `IMFlowLayout` laid out directly over fixed-size boxes
  (default `spacing.sm`, `spacing`, `lineSpacing`, line height, the oversize clamp,
  the measured lines holding around a rigid oversized item)
  and through `IMChipGroup` with fixed-size labels.
- `FocusTests` — `.imFocused`: two `IMTextField`s bound to one focus value in a kept
  window, through setting, clearing, handoff, removal, and Return's `onSubmit`.
- `HorizontalPanGestureTests` — `IMHorizontalPanGesture.leansHorizontal` and
  `projectedDistance`.
- `IconButtonTests` — `IMIconButton`'s text form in a 10 pt row: one line at
  its ideal width, as tall as each size's frame; the on state's accent on solid
  surfaces and `Frosted.tint` on frosted ones in both modes, greyed when disabled.
- `ImagePipelineTests` — `IMImagePipeline`'s memory cache, in-flight dedupe, and
  failures. Each pipeline gets its own session with `ImageStubURLProtocol`, leaving
  `OfflineURLProtocol` on `URLSession.shared` untouched.
- `IndexClampTests` — `imClampIndex`.
- `LazyArtRowsTests` — 200 art rows in a `LazyVStack`, scrolled in the off-screen
  window (a kept window, like `FocusTests`): only the rows on screen report to
  `imArtRows()` (read through the internal `IMArtRowsKey`), in page order and scroll
  content coordinates, each keeping its id while laid out, and again after scrolling
  away and back.
- `PanelChromeTests` — `.imPanelChrome` content starts one bar height below the safe
  area, with and without a trailing accessory; a toolbar chip in a bar whose scheme
  the system flipped draws in the page's scheme, solid and as the tint on frost in a
  frosted app (its fill held between 0.4 and 0.9, so a solid white chip fails).
- `ReorderableCardListTests` — `IMReorderableCardList.Coordinator`'s diffable id
  rebuild, and the list's size in a `ScrollView`, re-rendered in place, including
  under a token override and an inherited surface style; and that a realized card
  reads the list's content background and the setting from around it. The drop
  write-back is not covered: it fires only from a real drag session and takes an
  `NSDiffableDataSourceTransaction`, which has no public initializer.
- `ReorderableRowListTests` — what `IMReorderableRowList` tells its rows' content,
  the rows realized in the off-screen window over dark art: scrolling, a frosted or
  solid list's rows sit on its row background (`.frosted` or `.surface`) and carry
  `imContainerFillsRows`, so a flat row draws no second fill; with scrolling off,
  neither.
- `RowPaddingTests` — the row recipe across custom rows, `IMListRow`, `.imRow`
  `LabeledContent`, the menu picker, `IMStepper`, the `.imRow` toggle, and
  `IMTextField`.
- `ScrollEdgeTests` — `.imStatusBarEdge()` adds no inset.
- `SegmentedControlTests` — what `IMSegmentedControl` draws 6 pt in from an end of a
  300 pt Day / Week / Month control, halfway down (`renderedPixel` against
  `referencePixel` of the constant): in a solid app the `neutralFill` track and the
  opaque `segmentThumbFill` thumb in both modes, drawn over the opposite color; the
  chosen label on that thumb over dark art in light mode drawing the mode's dark text
  (the darkest pixel across the middle of the chosen segment); in a frosted app the
  tint on frost (`Frosted.embeddedFill`) and something other than the solid track on
  the backdrop layer (`ImageRenderer` draws the blur as a placeholder), the accent for
  the choice on the backdrop and on frost in both modes, and the first option at the
  trailing end right to left; under Reduce Transparency in a frosted app, on the
  backdrop and on frost in both modes, the solid control: the `neutralFill` track and
  the `segmentThumbFill` thumb (gray in dark); the same laid-out size in every look;
  taller at an accessibility text size, and taller again when a label wraps.
- `SheetTests` — `.imSheet` `title:` call shapes in both forms; a presented sheet's
  content sitting on frost (`.frosted`) in a solid and a frosted app and resolving the
  next look (solid, tinted), and a bottom `safeAreaBar` in its content tinted in a
  frosted app (`BackgroundProbeView`, `LookProbeView`, in a kept window); under
  Reduce Transparency, in either setting, the content on `.surface` with the solid
  look and the title's backing and the card white over a black screen in light mode,
  and without it the card not white (the private `HostedScreen.pixel(at:)` reads the
  kept window's view through `layer.render(in:)`, which draws the frost's fill over
  black); and `.imDiscardGuard(_:)` resolving inside either form's content and
  outside a sheet.
- `SpotlightTests` — `.imPickerSpotlight` reports `IMOverlayActivePreferenceKey` from its control while presented, and not while closed, read as the hub reads it; one `.imSpotlight` whose `actions` builds a tile row only for held items lays a picker item's card out where the tile-less overload does, and a held item's card above its tiles (layout probes on a 402 × 874 screen); and `IMSpotlightLayout` standing on the backdrop layer: laid out on frost in a frosted app, what sits in its tile row resolves `.frosted`, not `.tinted` (`LookProbeView`).
- `OverlayExitTests` — `.imSpotlight`, `.imActionsOverlay`, `.imSheet(isPresented:)`
  and `.imSheet(item:)` each leaving over picker rows whose checked row moves with the
  pick, in a kept window with run-loop pumping: as the overlay closes the surface
  leaves VoiceOver while its rows stay drawn, once the exit ends they leave the tree,
  and a reopened overlay shows the new pick. The thread the exit lays the surface out
  on isn't covered: SwiftUI's async render thread runs only in an app (`Overlays.md`).
  And `.imActionsOverlay`'s content standing on the backdrop layer: presented on frost
  in a frosted app, a `LookProbeView` in it resolves `.frosted`. The file's private
  `HostedScreen` is generic over its root view, so it hosts either screen.
- `SnapshotHarnessTests` — the shared pins themselves: the process time zone, fixture
  dates in past months, an offline `URLSession.shared`.
- `SurfaceFillTests` — `IMTheme.Frosted.blurRadius` 24, `IMTheme.ActionGrid.tileHeight`
  76, an `IMActionGridButton` laid out exactly that tall, a card and a button in a
  frosted app the size of their solid forms, a card in a frosted app nested in a
  solid card drawing nothing (the outer card's `ImageRenderer` pixels match its bare
  content's, light and dark), the card disclosure following the setting (frosted,
  its content isn't on a solid surface and its header isn't opaque white), a card on
  frost drawing exactly the tint over black (light) and white (dark) in a frosted
  app and opaque `Surface.primary` in a solid one (`renderedPixel` against
  `referencePixel` of `Frosted.embeddedFill`), and what sits on a card resolving the
  next look (`look { LookProbeView(probe: $0)… }`, a probe-taking helper): solid in a
  solid app, tinted on a frosted or a tinted card; and `.imSolidOutline` drawing its
  ring only while solid (the edge pixel of a ringed white square is `referencePixel`
  of `selectionRing` over white in a solid app, white in a frosted one); and under
  Reduce Transparency in a frosted app, the ring back and a card on frost opaque
  `Surface.primary` (white light, black dark).
- `SurfaceLookTests` — `IMSurfaceFill.look(on:reduceTransparency:)`: a solid app
  solid on every content background, a frosted app frosted on `.surface` and art and
  tinted on `.frosted`, and every look solid under Reduce Transparency; and
  `\.imSurfaceLook` read through a probe, following the innermost
  `.imTokens { $0.surfaceFill = … }` either way round, the content background
  around it and Reduce Transparency (solid in a frosted app under it).
- `SurfaceStateTests` — a surface keeps what it holds when its look changes: a
  `@State` token in a frosted card (Reduce Transparency turned on; the setting
  changed to solid), in a sheet (Reduce Transparency turned on) and in a frosted
  `IMTabs` tab (Reduce Transparency turned on) is the token it first drew with, in a
  kept window whose root reads an `@Observable` switch the test turns on (and
  records that the view drew with it on).
- `TabsBuilderTests` — `IMTabsBuilder` statement forms (`if`, `if`/`else`, `switch`,
  `for`, `if #available`).
- `TabsSurfaceTests` — what an `IMTabs` tab holds reads `.flat` from
  `\.imSurfaceStyle`, in a solid or a frosted app.
- `TagTests` — what `IMTag` draws behind its label, 4 pt into a "Floral" tag halfway
  down (light): its wash alone in a solid app, even on frost (`neutralFill` over
  white), and on frost in a frosted app its wash over the tint (`neutralFill` over
  `Frosted.embeddedFill` over black), against the constants; each charged tone's
  label ink (`IMTagTint.labelInk` in the stock semantic set) ≥ 4.5:1 over its own
  wash on the solid card, the page, frost on the backdrop over a black and a white
  cover and the tint over that frost, in both modes
  (`testEveryChargedTonesLabelHoldsItsContrast`); a charged tag's label draws in its
  ink (a solid block for the label); an overridden `semantic.info` labels the tag in
  that color.
- `ToastTests` — a toast attached on frost in a frosted app draws the same frosted pill
  as one attached on the page, not the tint: the pixel 5 pt above the pill's bottom
  edge, over black in light mode, matches the page case and isn't
  `referencePixel` of `Frosted.embeddedFill` over black (`ImageRenderer` draws a
  placeholder for the blur, so the page case is the pin, not the frost's color); and
  under Reduce Transparency, attached on the page or on frost, the pill is
  `referencePixel` of `Surface.primary`, and isn't without it.
- `TokensTests` — `IMTokens` defaults (`surfaceFill` `.solid`), `.imTokens` override
  and composition (a `surfaceFill` override reaching descendants), derived
  insets, the Reduce Motion resolvers, `IMSemantic`, `controlForeground` precedence
  (compared as rendered pixels, since it returns a shape style),
  `IMOverlayActivePreferenceKey`'s OR-reduce.
- `TrailingClosureSlotTests` — compile-level `IMListRow`, `IMToolbar`, `IMSlider`,
  `IMReorderableRowList` and `IMSection` (title and `header:`) trailing-closure call shapes, pinned by resolved generic
  type.
- `TypographyTests` — `IMTheme.Typography` defaults, and an override reaching
  `IMSectionHeader`, `IMFieldLabel`, `IMPageHeader`, `IMListRow`, and `IMTag` layout.

## Demo UI tests

Behavior only a real touch shows is tested through the Demo app, since the
unit tests run hostless. `Demo/project.yml` declares a `DemoUITests`
UI-test bundle (sources `Demo/UITests/`, `TEST_TARGET_NAME: Demo`) that the
`Demo` scheme's test action runs:

`cd Demo && xcodegen generate && xcodebuild -project Demo.xcodeproj -scheme Demo -destination 'platform=iOS Simulator,id=<iPhone 17 Pro, iOS 26.5>' -derivedDataPath <dd> test`

The tests open what they need with the Demo's debug launch arguments
(`-catalogEntry <id>`, `Demo.md`), which the scheme's Debug test
configuration honors, and find elements by their accessibility labels. The
class is `@MainActor`, like the unit tests.

- `PanelSwipeBackTests` — the system's swipe back under the panel chromes'
  hidden bar (`Navigation.md`): a drag from 2 pt inside the leading edge to
  90 % across pops the Panel page's `.imPanel(item:)` panels (each of the
  three projects in turn) and its `.imArtPanelChrome` album; the back chip
  pops too; in the Social scene the swipe pops a post and two profiles one
  level at a time, and at the stack's root it does nothing and the feed still
  pushes afterwards.
- `ReorderPageDragTests` — `IMReorderableRowList`'s page form (`Lists.md`)
  on the catalog's Reorderable Row List page: after a drag scrolls the
  Loaded card on screen, a 1 s press on the first row's grip (43 pt in from
  the trailing edge), dragged to the third row and held, moves it below the
  second.

## Shared pins

`SnapshotSupport.swift` holds what the tests that host a view share:

- `SnapshotDevice` — iPhone 17 Pro portrait geometry: `config` (402 × 874 pt) and
  `safeArea` (62 / 34), which `PanelChromeTests` and `ScrollEdgeTests` measure against.
- `SnapshotClock` — locale `en_US`, time zone `America/New_York`, a Gregorian
  `calendar`, `date(_:_:_:hour:minute:)` for fixed wall-clock dates, and `reference`
  (18 June 2025, 9:41), so date and month math never depends on the machine. Fixture
  dates sit in past months, so `IMCalendar`'s wall-clock "today" ring never appears.
- `SnapshotProcess.pin()` — once per process: sets the process time zone (`TZ` +
  `NSTimeZone.resetSystemTimeZone()`, so `Calendar.current` agrees with
  `SnapshotClock`) and registers `OfflineURLProtocol`.
- `OfflineURLProtocol` — fails every request instantly with `notConnectedToInternet`
  and records the URLs it intercepted.

## Getting a window while hostless

UIKit-bridged views and safe-area geometry need
a window, but there is no `UIWindowScene` for `UIWindow(windowScene:)`, and `UIWindow()`
and `init(frame:)` are deprecated on iOS 26. So a test renders its host once through
swift-snapshot-testing's own off-screen window,
`Snapshotting<UIViewController, UIImage>.image(on: SnapshotDevice.config).snapshot(host).run { _ in … }`,
and reads what that leaves behind (`AccessibilityTests`, `PanelChromeTests`,
`ReorderableCardListTests`, `ReorderableRowListTests`, `RowPaddingTests`, `ScrollEdgeTests`). swift-snapshot-testing takes the
view out of the window after rendering. A test that needs it to stay (`FocusTests`,
`CardStackMotionTests`, `OverlayExitTests`, `SheetTests`, `SurfaceStateTests`, `LazyArtRowsTests`) uses a private `WindowKeepingHost`, a `UIHostingController`
subclass that remembers the window from `viewDidAppear` and goes back in as its root.
`SheetTests` also reads the kept window's pixels: `layer.render(in:)` draws it,
the frost's fill included (over black where the blur would sample), while
`drawHierarchy(in:afterScreenUpdates:)` draws nothing in that off-screen window.

**Reduce Transparency in a test.** `EnvironmentValues.accessibilityReduceTransparency`
is read-only; a test sets the underscored, writable
`.environment(\._accessibilityReduceTransparency, true)` around the view, and
`\.imSurfaceLook` and the sheet read it as they read the system setting
(`SurfaceLookTests`, `SurfaceFillTests`, `BannerTests`, `ToastTests`,
`SegmentedControlTests`, `SheetTests`).

## Reading accessibility while hostless

A view hosted that way exposes SwiftUI's
accessibility nodes through the hosting view's `accessibilityElements`;
`AccessibilityTests`' `accessibilityElements(in:)` collects them in order, and
`accessibilityElements(in:until:)` re-renders for up to two seconds for a presentation
that state drives. UIKit's own `UITextField`, `UISlider`, and `UIStepper` accessibility
loads only while an assistive technology runs, so the collector special-cases them: a
field reads the label the bridge sets and its text, and a slider or stepper is listed
with no label or value.

## See also
- `Build.md` — building the package and Demo, and the motion-policy grep.
