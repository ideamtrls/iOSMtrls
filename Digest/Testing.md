---
scope: The XCTest unit suite and the Demo UI tests — running them, what each test file covers, the shared pins and fixtures, the layout, pixel and contrast probes, and the hostless window, Reduce Transparency and accessibility techniques.
globs: [Tests/iOSMtrlsTests/Support/Fixtures.swift, Tests/iOSMtrlsTests/Support/LayoutProbe.swift, Tests/iOSMtrlsTests/Support/SnapshotSupport.swift, Tests/iOSMtrlsTests/Support/StyleProbe.swift, Tests/iOSMtrlsTests/Unit/ContentBackgroundTests.swift, Tests/iOSMtrlsTests/Unit/AccessibilityTests.swift, Tests/iOSMtrlsTests/Unit/ArtWashTests.swift, Tests/iOSMtrlsTests/Unit/AvatarTests.swift, Tests/iOSMtrlsTests/Unit/BackdropBlurTests.swift, Tests/iOSMtrlsTests/Unit/BadgeTests.swift, Tests/iOSMtrlsTests/Unit/BannerTests.swift, Tests/iOSMtrlsTests/Unit/ButtonPairTests.swift, Tests/iOSMtrlsTests/Unit/CalendarMonthTests.swift, Tests/iOSMtrlsTests/Unit/CalendarTests.swift, Tests/iOSMtrlsTests/Unit/CardStackCommitTests.swift, Tests/iOSMtrlsTests/Unit/CardStackMotionTests.swift, Tests/iOSMtrlsTests/Unit/CardStackWindowTests.swift, Tests/iOSMtrlsTests/Unit/ChipTests.swift, Tests/iOSMtrlsTests/Unit/ColorPickerTests.swift, Tests/iOSMtrlsTests/Unit/FloatingActionButtonTests.swift, Tests/iOSMtrlsTests/Unit/FlowLayoutTests.swift, Tests/iOSMtrlsTests/Unit/FocusTests.swift, Tests/iOSMtrlsTests/Unit/HorizontalPanGestureTests.swift, Tests/iOSMtrlsTests/Unit/IconButtonTests.swift, Tests/iOSMtrlsTests/Unit/ImagePipelineTests.swift, Tests/iOSMtrlsTests/Unit/IndexClampTests.swift, Tests/iOSMtrlsTests/Unit/LazyArtRowsTests.swift, Tests/iOSMtrlsTests/Unit/PanelChromeTests.swift, Tests/iOSMtrlsTests/Unit/ReorderableCardListTests.swift, Tests/iOSMtrlsTests/Unit/ReorderableRowListTests.swift, Tests/iOSMtrlsTests/Unit/RowPaddingTests.swift, Tests/iOSMtrlsTests/Unit/ScrollEdgeTests.swift, Tests/iOSMtrlsTests/Unit/SegmentedControlTests.swift, Tests/iOSMtrlsTests/Unit/SheetTests.swift, Tests/iOSMtrlsTests/Unit/SnapshotHarnessTests.swift, Tests/iOSMtrlsTests/Unit/OverlayExitTests.swift, Tests/iOSMtrlsTests/Unit/SpotlightTests.swift, Tests/iOSMtrlsTests/Unit/SurfaceFillTests.swift, Tests/iOSMtrlsTests/Unit/SurfaceLookTests.swift, Tests/iOSMtrlsTests/Unit/SurfaceStateTests.swift, Tests/iOSMtrlsTests/Unit/TabsBuilderTests.swift, Tests/iOSMtrlsTests/Unit/TabsSurfaceTests.swift, Tests/iOSMtrlsTests/Unit/TagTests.swift, Tests/iOSMtrlsTests/Unit/ToastTests.swift, Tests/iOSMtrlsTests/Unit/TokensTests.swift, Tests/iOSMtrlsTests/Unit/TrailingClosureSlotTests.swift, Tests/iOSMtrlsTests/Unit/TypographyTests.swift, Demo/UITests/PanelSwipeBackTests.swift, Demo/UITests/ReorderPageDragTests.swift]
keywords: [tests, XCTest, unit tests, UI tests, XCUITest, DemoUITests, xcodebuild test, -only-testing, axe describe-ui, real touches, hostless, swift-snapshot-testing, off-screen window, WindowKeepingHost, layer.render, ImageRenderer, SnapshotDevice, SnapshotClock, SnapshotProcess, OfflineURLProtocol, ImageStubURLProtocol, SampleItem, GeometryRecorder, performLayout, LayoutProbe, BackgroundProbe, LookProbe, renderedColor, renderedPixel, referencePixel, assertPixel, column(of:_:), luminance, contrast, _accessibilityReduceTransparency, Reduce Transparency, PanelSwipeBackTests, ReorderPageDragTests]
updated: 2026-11-17
---

# Testing

How the XCTest unit suite and the Demo UI tests work and what each test file covers; the behavior a test pins is described in that component's digest.

## Where things live
- Shared pins: `Tests/iOSMtrlsTests/Support/SnapshotSupport.swift` — `SnapshotDevice`, `SnapshotClock`, `SnapshotProcess`, `OfflineURLProtocol` (below).
- Style, pixel and contrast probes: `Tests/iOSMtrlsTests/Support/StyleProbe.swift`.
  - `renderedColor(of:scheme:background:tokens:)` — the premultiplied sRGB `[r, g, b, a]` a shape style paints on a 4 × 4 square at 1x, so styles, which have no equality, can be compared.
  - `BackgroundProbe`/`BackgroundProbeView` (records the `imContentBackground` a view sits on) and `LookProbe`/`LookProbeView` (records the `imSurfaceLook` it resolves).
  - `renderedPixel(of:at:scheme:width:)` — the sRGB `[r, g, b]` of the 2x pixel at a point (in points) of a view laid out `width` wide, 402 by default; premultiplied, so give the view an opaque background; a point outside the render throws `PixelOutsideImage`. `referencePixel(of:scheme:over:)` — what a shape style composites to over a color, the pin to compare a surface against instead of a literal. `assertPixel(_:_:within:_:)` — each channel within a tolerance, 2 by default.
  - `column(of:_:)` (the sRGB bytes down a view's middle column at 1x, everything text there would sit on), `luminance(_:)` (relative luminance) and `contrast(_:_:)` (the ratio of two luminances), which `ArtWashTests` and `TagTests` share.
- Layout probes: `Tests/iOSMtrlsTests/Support/LayoutProbe.swift` — `GeometryRecorder` (the latest `size`, every size in order as `sizes`, `frames` by id), `.recordSize(into:)`, `.recordFrame(into:id:in:)`, and `performLayout(of:width:)` (one 1x `ImageRenderer` pass with no window, which rounds a line of text up to a whole point).
- Shared fixture: `Tests/iOSMtrlsTests/Support/Fixtures.swift` — `SampleItem` (`stories`, four items), which the sheet, reorderable-list and trailing-closure tests build from.
- Window hosts are private to their test files; `Support/` has none: `WindowKeepingHost` (a copy in each kept-window file), `HostedScreen` (`OverlayExitTests`, `SheetTests`), `KeptScreen` (`SurfaceStateTests`), `HostedStack` (`CardStackMotionTests`), `HostedForm` (`FocusTests`), `HostedList` (`ReorderableCardListTests`).
- The hostless accessibility collector: `AccessibilityTests`' private `hosted(_:)`, `accessibilityElements(of:)`, `accessibilityElements(in:)` and `accessibilityElements(in:until:)`.
- The image stub: `ImageStubURLProtocol` in `ImagePipelineTests.swift`.
- Unit tests: `Tests/iOSMtrlsTests/Unit/`. UI tests: `Demo/UITests/`, the Demo project's `DemoUITests` target.

## Running the tests

`xcodebuild -scheme iOSMtrls -destination 'platform=iOS Simulator,id=<udid>' test`,
with `<udid>` an iPhone 17 Pro on iOS 26.5 (`xcrun simctl list devices available`).
`iOSMtrls` is the
package's scheme and runs the `iOSMtrlsTests` target. Add
`-only-testing:iOSMtrlsTests/<TestClass>` (or `…/<TestClass>/<testMethod>`,
repeated for several) to run less. XCTest throughout; every test class is
`@MainActor` except the pure-math ones (`CardStackCommitTests`,
`CardStackWindowTests`, `HorizontalPanGestureTests`, `IndexClampTests`).
Tests run **hostless** — the `xctest` process has no `UIApplication`,
`UIWindowScene`, or key window.

**Boot the simulator and connect an accessibility client first.** On a freshly
booted simulator (the state `xcodebuild` boots one in) SwiftUI builds no
accessibility nodes for the hostless hosting views, so every test that reads
elements (`AccessibilityTests`, `CardStackMotionTests`, `OverlayExitTests`) finds
none and fails, on any commit. Once a client has connected they pass:
`xcrun simctl boot <udid> && axe describe-ui --udid <udid>` before `xcodebuild test`.

## Unit tests

Their exact expectations live in each component's digest file:

- `AccessibilityTests` — what VoiceOver reads: the `.imRow` toggle (a multi-line
  label once), banners (one element, severity ahead of the title, the tap action
  as the button's activation, which can present another banner), the three
  bridged fields' names (an empty field takes none; the secure field's "Show
  password"), `IMTextEditor`'s placeholder, `IMCalendar` days (selected, event
  count, today, the "Preview" action), `.imRow` date-picker pills (readings, full
  date, locale, time zone, calendar, disabled), `.imKeepsPlace` roots (only the
  showing one has elements, scrolling or not), `.imStatusBarEdge()`, sheet titles
  and the discard guard (escape, Keep Editing, Discard Changes),
  `.imArtPanelChrome`, `IMChipGroup` selection, `IMSegmentedControl` segments
  (buttons, only the chosen one selected; a tap chooses its value and keeps it),
  `IMCardStack` (the top card only, as one element, and its swipe actions),
  `IMRemoteImage` labels, `IMSlider` and `IMStepper` rows, `IMIconButton`'s text
  form (named by `accessibilityLabel`) and on state (the button-style `Toggle`'s
  traits and value), a held reorderable swipeable row's action order, and the
  page-form `IMReorderableRowList` rows' Move Up / Move Down, which write the
  order back.
- `ArtWashTests` — the art recipe's guarantee on rendered pixels, in both modes:
  the art backdrop over a black and a white cover, and art rows scanned down the
  middle through every band blend (white/black, black/white and two saturated
  sets) — the art's primary text ≥ 8.5:1 and secondary ≥ 5.5:1 everywhere, and the
  backdrop's destructive reds ≥ 4.7:1; no rows and a clear picture render the page
  color exactly, and a row with no picture among others is the page color, its
  neighbors fading into it with no step over 3; art rows of which only some report
  (what a lazy stack hands the layer) draw those rows' bands as the whole stack
  does and run on past them with no step over 3; `IMArtWash.holdsSecondary(in:)`
  thresholds; and on frost over the backdrop on a black and a white cover:
  `Frosted.tint` ≥ 4.5:1 on the frosted fill and highlight, `Frosted.secondaryText`
  and `Frosted.tint` ≥ 4.5:1 on the tint (`Frosted.embeddedFill` over the frosted
  fill), and the destructive role in the stock red on `.frosted` ≥ 4.5:1 on the
  fill and on the tint (`testDestructiveHoldsOnFrostOverArt`).
- `AvatarTests` — `IMAvatar.extractInitials` (first two words, uppercased, any
  whitespace, whole graphemes, none for a blank name), the djb2 `hue(for:)`
  against precomputed values (Unicode scalars, wrapping on overflow, in `0..<1`),
  the size presets' diameters.
- `BackdropBlurTests` — `IMBackdropBlur` is a bare blur in either appearance
  and after any switch between them, read in a kept window over black, where
  the render draws nothing for the blur and a tint would read gray (about 20 in
  dark, 77 in light): drawn in light, then turned dark, then light again; drawn
  in dark, then turned light; the window turns by its host's
  `overrideUserInterfaceStyle`, as `preferredColorScheme` turns an app's. The
  `.page` paused backdrop turned dark shows the same pixel as one drawn in dark
  (`Overlays.md`).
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
  laid-out height (one row pitch, 44 + `spacing.xs`, per week): month length and
  leading blanks, `firstWeekday`, any date within the month, and the month resolved
  in the environment calendar's time zone.
- `CalendarTests` — `IMCalendar` call shapes: `(month:selection:)`, a lone trailing
  closure as `markers`, `(month:selection:markers:onLongPress:)`.
- `CardStackCommitTests` — the release rule, `IMCardStackCommit.side(dx:predictedDX:width:)`,
  on a 370 pt card with `IMHorizontalPanGesture.projectedDistance` as the prediction.
- `CardStackMotionTests` — a bound stack stepping in real time: solid-colour cards
  in a kept window, with run-loop pumping so animations and completions play out,
  then the stack's centre pixel must show the top card — Previous at several
  delays after Next or a fling, three-card decks with and without wrapping, a
  one-deep stack. It pumps about 30 s of real time, far more than any other class.
- `CardStackWindowTests` — the bound stack's index math (`IMCardStackWindow`,
  `IMCardStackStep`) and identity rule (`IMCardStackPass`);
  `testNoIdentityIsEverDrawnTwice` replays the stack's bookkeeping outside the view.
- `ChipTests` — an unselected `IMChipGroup` chip draws `quietChipFill` in a solid
  app (light and dark) and the tint on frost in a frosted app, and a selected one
  the accent in either setting (`renderedPixel` 6 pt into the first chip against
  `referencePixel` of the constant).
- `ColorPickerTests` — the embedded system color picker's height: `IMColorPickerHeights`
  (the estimate before any report, a report taken by the reporting picker and then by
  pickers that haven't reported at its width, a later report replacing it, a report
  holding only at its width and opacity setting), and `IMSystemColorPicker` laid out
  in the off-screen window at the height the shared memory holds for its width, with
  opacity and without. The picker draws in another process and never reports while
  hostless, so a test hands the memory the report.
- `ContentBackgroundTests` — `IMTheme.Text.primary`/`.secondary` resolved on each
  `IMContentBackground` in both modes (`renderedColor`: system labels on `.surface`,
  the frosted secondary on `.frosted`, the fixed tone colors on `.art`, primary for
  secondary where the art's washes don't hold it, the destructive token off art
  and the art's reds on it); what elevated cards (solid, frosted, tinted, and
  solid on frost or art in a solid app), a button in a frosted app, nested cards
  and flat rows tell their content (a flat row in a frosted app puts it on frost
  over art and on frost, and draws exactly the tint on frost, out to its edge:
  `renderedPixel` against `referencePixel` of the constant; in a container that
  fills its rows it draws nothing and passes the background on); the tone the art
  reports up the tree (and `.imStatusBarTone`, and none from a hidden kept-place
  root); the status bar style each choice resolves to; and an empty state on dark
  art drawing light text in light mode.
- `FloatingActionButtonTests` — the lift's animation with and without Reduce Motion
  (`liftAnimation`); the clearance `.imFloatingActionsClearance()` leaves, alone, in
  a hub with a raised `bottomInset`, and under a `spacing.xl` override; and a
  frosted app drawing the same solid +: 8 pt in from its leading edge, halfway down,
  on white, the button is opaque white in a solid app and in a frosted one.
- `FlowLayoutTests` — `IMFlowLayout` laid out directly over fixed-size boxes
  (default `spacing.sm`, `spacing`, `lineSpacing`, line height, the oversize clamp,
  the measured lines holding around a rigid oversized item)
  and through `IMChipGroup` with fixed-size labels.
- `FocusTests` — `.imFocused`: two `IMTextField`s bound to one focus value in a kept
  window, through setting, clearing, handoff, removal, the end-editing write
  deferred a turn, and Return's `onSubmit`; and `IMTextFieldBridge.applyFocusBinding`
  with a request cleared before it lands.
- `HorizontalPanGestureTests` — `IMHorizontalPanGesture.leansHorizontal` and
  `projectedDistance`.
- `IconButtonTests` — `IMIconButton`'s text form in a 10 pt row: one line at
  its ideal width, as tall as each size's frame; the on state's foreground the
  accent on `.surface` and `Frosted.tint` on `.frosted` in both modes, greyed when
  disabled, `Text.primary` when off.
- `ImagePipelineTests` — `IMImagePipeline`'s memory cache, in-flight dedupe and
  failures (a 404 and undecodable bytes, never cached); its routing (file URLs off
  by default, `.shared` included, and loaded when allowed; regular files only; other
  schemes `unsupportedURL`; the `loader` ahead of the network for any scheme, and a
  `nil` from it falling through); and the decoded size (`IMImageRequest` rounding up
  into pixel buckets and waiting for a finite size, never upscaling, one cache entry
  per display size). Each pipeline gets its own session whose only protocol is
  `ImageStubURLProtocol` (a 1 × 1 PNG under `/ok/`, junk bytes under `/garbage/`, a
  404 otherwise, after 0.1 s so loads overlap; it counts requests per URL), leaving
  `OfflineURLProtocol` on `URLSession.shared` untouched.
- `IndexClampTests` — `imClampIndex`.
- `LazyArtRowsTests` — 200 art rows in a `LazyVStack`, scrolled in the off-screen
  window (a kept window, like `FocusTests`): only the rows on screen report to
  `imArtRows()` (read through the internal `IMArtRowsKey`), in page order and scroll
  content coordinates, each keeping its id while laid out, and again after scrolling
  away and back.
- `OverlayExitTests` — `.imSpotlight`, `.imActionsOverlay`, `.imSheet(isPresented:)`
  and `.imSheet(item:)` each leaving over picker rows whose checked row moves with the
  pick, in a kept window with run-loop pumping: as the overlay closes the surface
  leaves VoiceOver while its rows stay drawn, once the exit ends they leave the tree,
  and a reopened overlay shows the new pick. The thread the exit lays the surface out
  on isn't covered: SwiftUI's async render thread runs only in an app (`Overlays.md`).
  And `.imActionsOverlay`'s content always solid: presented on frost in a frosted app,
  a `LookProbeView` in it resolves `.solid`. The file's private
  `HostedScreen` is generic over its root view, so it hosts either screen.
- `PanelChromeTests` — `.imPanelChrome` content starts one bar height below the safe
  area, with and without a trailing accessory; a toolbar chip in a bar whose scheme
  the system flipped draws in the page's scheme (`imChipColorScheme`), solid and as
  the tint on frost in a frosted app (its fill held between 0.4 and 0.9, so a solid
  white chip fails).
- `ReorderableCardListTests` — `IMReorderableCardList.Coordinator`'s diffable id
  rebuild (reorder, insert and remove, a field edit), and the list's size in a
  `ScrollView` in the off-screen window: with scrolling off its cards' height,
  re-rendered in place after a removal, at an accessibility text size from its
  first layout pass, under a token override and an inherited surface style;
  scrolling, its frame. And a realized card reads the list's content background
  and the setting from around it. The drop write-back is not covered: it fires only
  from a real drag session and takes an `NSDiffableDataSourceTransaction`, which has
  no public initializer.
- `ReorderableRowListTests` — what `IMReorderableRowList` tells its rows' content,
  the rows realized in the off-screen window over dark art: scrolling, a frosted or
  solid list's rows sit on its row background (`.frosted` or `.surface`) and carry
  `imContainerFillsRows`, so a flat row draws no second fill; with scrolling off they
  keep the art and the flag is off.
- `RowPaddingTests` — the row recipe (22 pt above and below, text at the 16 pt side
  inset, a one-line headline row 64 pt within a point) across custom rows,
  `IMListRow`, `.imRow` `LabeledContent`, the menu picker, `IMStepper`, the `.imRow`
  toggle, and `IMTextField` (in the off-screen window, since its bridge lays out
  only there); and the side inset following a `spacing.lg` override.
- `ScrollEdgeTests` — `.imStatusBarEdge()` adds no inset.
- `SegmentedControlTests` — what `IMSegmentedControl` draws 6 pt in from an end of a
  300 pt Day / Week / Month control, halfway down (`renderedPixel` against
  `referencePixel` of the constant): in a solid app the `neutralFill` track and the
  opaque `segmentThumbFill` thumb in both modes, drawn over the opposite color, and
  the first option at the trailing end right to left; the chosen label on that thumb
  over dark art in light mode drawing the mode's dark text (the darkest pixel across
  the middle of the chosen segment); in a frosted app the tint on frost
  (`Frosted.embeddedFill`), something other than the solid track on the backdrop
  layer, and the accent for the choice on the backdrop and on frost in both modes;
  under Reduce Transparency in a frosted app, on the backdrop and on frost in both
  modes, the solid control (the `neutralFill` track, the `segmentThumbFill` thumb);
  the same laid-out size in every look; taller at an accessibility text size, and
  taller again when a label wraps.
- `SheetTests` — `.imSheet` `title:` call shapes in both forms; a presented sheet's
  content sitting on frost (`.frosted`) in a solid and a frosted app and resolving the
  next look (solid, tinted), and a bottom `safeAreaBar` in its content tinted in a
  frosted app (`BackgroundProbeView`, `LookProbeView`, in a kept window); under
  Reduce Transparency, in either setting, the content on `.surface` with the solid
  look and the title's backing and the card white over a black screen in light mode,
  and without it the card not white (the private `HostedScreen.pixel(at:)`, below);
  and `.imDiscardGuard(_:)` resolving inside either form's content and outside a
  sheet.
- `SnapshotHarnessTests` — the shared pins themselves: the process time zone, fixture
  dates in past months, an offline `URLSession.shared`.
- `SpotlightTests` — `.imPickerSpotlight` reports `IMOverlayActivePreferenceKey` from
  its control while presented, and not while closed, read as the hub reads it; one
  `.imSpotlight` whose `actions` builds a tile row only for held items lays a picker
  item's card out where the tile-less overload does, and a held item's card above its
  tiles (layout probes on a 402 × 874 screen); and `IMSpotlightLayout`'s tiles always
  solid: laid out on frost in a frosted app, what sits in its tile row resolves
  `.solid`, neither `.frosted` nor `.tinted` (`LookProbeView`).
- `SurfaceFillTests` — `IMBlur.frost.radius` 24 and `IMBlur.mist.radius` 20, `IMTheme.ActionGrid.tileHeight`
  76, an `IMActionGridButton` laid out exactly that tall, a disabled tile keeping its
  opaque card (white over black in light mode, black over white in dark), a disabled
  `IMToolbarButton` keeping its opaque chip the same way, and `IMActionGrid`'s rows
  landing where `IMTokens.actionGrid` (`rowBottom`, `rowTop`, `sideInset`) puts them
  under a spacing override; a card and a button in a frosted app the size of their
  solid forms; a card in a frosted app nested in a solid card drawing nothing (the
  outer card's `ImageRenderer` bytes match its bare content's, light and dark); the
  card disclosure following the setting (frosted, its content isn't on a solid
  surface and its header isn't opaque white); a card on frost drawing exactly the
  tint over black (light) and white (dark) in a frosted app and opaque
  `Surface.primary` in a solid one (`renderedPixel` against `referencePixel` of
  `Frosted.embeddedFill`); what sits on a card resolving the next look: solid in a
  solid app, tinted on a frosted or a tinted card; `.imSolidOutline` drawing its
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
  `referencePixel` of `Frosted.embeddedFill` over black; and under Reduce
  Transparency, attached on the page or on frost, the pill is `referencePixel` of
  `Surface.primary`, and isn't without it.
- `TokensTests` — `IMTokens` defaults matching the `IMTheme` statics (`surfaceFill`
  `.solid`), `.imTokens` overrides and their composition (the inner one wins; a
  `surfaceFill` override reaching descendants), derived insets, the Reduce Motion
  resolvers, `IMSemantic`, `controlForeground` precedence (compared with
  `renderedColor`, since it returns a shape style), `IMOverlayActivePreferenceKey`'s
  OR-reduce.
- `TrailingClosureSlotTests` — compile-level `IMListRow`, `IMToolbar`, `IMSlider`,
  `IMReorderableRowList` and `IMSection` (title and `header:`) trailing-closure call
  shapes, pinned by resolved generic type.
- `TypographyTests` — `IMTheme.Typography` defaults, and an override reaching
  `IMSectionHeader`, `IMFieldLabel`, `IMPageHeader`, `IMListRow`, and `IMTag` layout.

## Demo UI tests

Behavior only a real touch shows is tested through the Demo app, since the
unit tests run hostless. `Demo/project.yml` declares a `DemoUITests`
UI-test bundle (sources `Demo/UITests/`, `TEST_TARGET_NAME: Demo`) that the
`Demo` scheme's test action runs:

`cd Demo && xcodegen generate && xcodebuild -project Demo.xcodeproj -scheme Demo -destination 'platform=iOS Simulator,id=<udid>' test`
(add `-only-testing:DemoUITests/<TestClass>` to run one class).

The tests open what they need with the Demo's debug launch argument
`-catalogEntry <id>` (`panel`, `socialScene`, `reorderableRowList`; `Demo.md`),
which Release builds ignore and the scheme's Debug test configuration honors,
and find elements by their accessibility labels (the Social scene's are listed
in `SceneSocial.md`). Both classes are `@MainActor`, like the unit tests, and
stop at the first failure (`continueAfterFailure = false`).

- `PanelSwipeBackTests` — the system's swipe back under the panel chromes'
  hidden bar (`Navigation.md`): a drag from 2 pt inside the leading edge to
  90 % across pops the Panel page's `.imPanel(item:)` panels (each of the
  three projects in turn) and its `.imArtPanelChrome` album; the back chip
  pops too; in the Social scene the swipe pops a post and two profiles one
  level at a time, and at the stack's root it does nothing and the feed still
  pushes afterwards.
- `ReorderPageDragTests` — `IMReorderableRowList`'s page form (`Lists.md`)
  on the catalog's Reorderable Row List page, in the Loaded demo's card of
  every episode, by titles only that card shows: once drags that come to rest
  before lifting bring the card's last row on screen, a 1 s press on the
  fifth row's grip (43 pt in from the trailing edge), dragged to the seventh
  row and held, moves it below the sixth.

## Shared pins

`SnapshotSupport.swift` holds what the tests that host a view share:

- `SnapshotDevice` — iPhone 17 Pro portrait geometry: `config` (a
  `ViewImageConfig`, 402 × 874 pt) and `safeArea` (62 / 34), which
  `PanelChromeTests` and `ScrollEdgeTests` measure against.
- `SnapshotClock` — locale `en_US`, time zone `America/New_York`, a Gregorian
  `calendar`, `date(_:_:_:hour:minute:)` for fixed wall-clock dates (noon unless
  given), and `reference` (18 June 2025, 9:41), so date and month math never
  depends on the machine. Fixture dates sit in past months, so `IMCalendar`'s
  wall-clock "today" ring never appears.
- `SnapshotProcess.pin()` — once per process: sets the process time zone (`TZ`,
  `tzset()`, `NSTimeZone.resetSystemTimeZone()` and `NSTimeZone.default`, so
  `Calendar.current` agrees with `SnapshotClock`) and registers
  `OfflineURLProtocol`. Only `SnapshotHarnessTests` calls it, so a test that
  relies on the process time zone or an offline `URLSession.shared` calls it
  itself.
- `OfflineURLProtocol` — fails every request instantly with `notConnectedToInternet`
  and records the URLs it intercepted (`interceptedURLs`).

## Getting a window while hostless

UIKit-bridged views, collection views and safe-area geometry need a window,
but there is no `UIWindowScene` for `UIWindow(windowScene:)`, and `UIWindow()`
and `init(frame:)` are deprecated on iOS 26. So a test renders its host once
through swift-snapshot-testing's own off-screen window,
`Snapshotting<UIViewController, UIImage>.image(on: SnapshotDevice.config).snapshot(host).run { _ in … }`,
and reads what that leaves behind (`AccessibilityTests`, `ColorPickerTests`,
`PanelChromeTests`, `ReorderableCardListTests`, `ReorderableRowListTests`,
`RowPaddingTests`, `ScrollEdgeTests`). swift-snapshot-testing takes the view out
of the window after rendering. A test that needs it to stay
(`BackdropBlurTests`, `CardStackMotionTests`, `FocusTests`, `LazyArtRowsTests`,
`OverlayExitTests`, `SheetTests`, `SurfaceStateTests`) declares a private `WindowKeepingHost`, a
`UIHostingController` subclass that remembers the window from `viewDidAppear`,
and sets it back as that window's `rootViewController`; the file's host then
pumps the run loop for real time (`run(_:)`) so animations, completions and
state changes play out. A test that needs no window lays out with
`performLayout` or renders with `ImageRenderer`.

**Reduce Transparency in a test.** `EnvironmentValues.accessibilityReduceTransparency`
is read-only; a test sets the underscored, writable
`.environment(\._accessibilityReduceTransparency, true)` around the view, and
`\.imSurfaceLook` and the sheet read it as they read the system setting
(`BannerTests`, `SegmentedControlTests`, `SheetTests`, `SurfaceFillTests`,
`SurfaceLookTests`, `SurfaceStateTests`, `ToastTests`).

## Reading pixels

- `ImageRenderer` (behind `renderedPixel`, `referencePixel` and `column`) draws
  the UIKit blur under frost (`IMBackdropBlur`) as a placeholder, so a frosted
  surface is pinned only against another case — it isn't the solid pixel, or it
  matches the same surface attached elsewhere — never against the frost's color
  (`SegmentedControlTests`, `SurfaceFillTests`, `ToastTests`). The tint
  (`Frosted.embeddedFill`) has no blur, so it pins exactly.
- A kept window's pixels come from `host.view.layer.render(in:)`
  (`SheetTests`' `HostedScreen.pixel(at:)`, `CardStackMotionTests`' `topColor()`,
  `BackdropBlurTests`' `BlurScreen.pixel(at:)`), which draws the frost's fill, over
  black where the blur would sample, and any tint the blur's effect shows;
  `drawHierarchy(in:afterScreenUpdates:)` draws nothing in that off-screen window.
- A contrast test scans `column(of:_:)` and takes the worst `contrast` between the
  text's `luminance` and every pixel under it (`ArtWashTests`, `TagTests`); each
  prints its worst ratios on tagged lines (`ART-WASH`, `FROSTED-TINT`, `TINT-TEXT`,
  `FROSTED-DESTRUCTIVE`, `TAG-INK`), so the test log shows the margin.

## Reading accessibility while hostless

A view hosted that way exposes SwiftUI's accessibility nodes through the
hosting view's `accessibilityElements`; `AccessibilityTests`'
`accessibilityElements(in:)` collects them in order, and
`accessibilityElements(in:until:)` re-renders for up to two seconds for a
presentation that state drives. UIKit's own `UITextField`, `UISlider`, and
`UIStepper` accessibility loads only while an assistive technology runs, so the
collector special-cases them: a field reads the label the bridge sets and its
text, and a slider or stepper is listed with no label or value. A test runs a
custom action through its `actionHandler` (or target and selector), the way
VoiceOver does, and a button through `accessibilityActivate()`.

## See also
- `Build.md` — building the package and Demo, the per-task derived-data folders, and the motion-policy grep.
