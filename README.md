# iOSMtrls

iOSMtrls is a SwiftUI design system for iOS 26. It provides the design tokens and the visual
components that make up an app's interface: actions, inputs, selection, navigation, layout,
lists, feedback, overlays, and data display. It contains no app logic and no data
layer. Components compose like stock SwiftUI views, and they extend SwiftUI's own style
protocols wherever those protocols can be conformed to.

**The look.** In the default solid setting, floating surfaces such as cards and buttons are
pure white in light mode and pure black in dark mode, and chips and tags are quiet washes. The
surfaces sit on a page tuned to be a step away from them: `secondarySystemBackground` in light
mode and a custom near-black in dark mode. Surfaces lift with a two-layer drop shadow (a tight
near cast plus a soft far one) instead of a lighter fill, and a 0.5 pt hairline defines their
edges where a shadow alone can't. Each scene's actions live behind a single floating action
button that opens a blurred grid of action tiles, in place of a tab bar.

**One surface setting.** A screen has a backdrop (the page, or artwork) and surfaces floating on
it. `IMTokens.surfaceFill` decides how every surface fills: `.solid` (the default) or `.frosted`,
which blurs the backdrop behind it. Set it once with `.imTokens { $0.surfaceFill = .frosted }`.
Sheets are frosted in either setting, the remote's tiles and the floating action button that
opens it are solid in either setting, and Reduce Transparency turns every surface solid.

## Requirements

- iOS 26+
- Xcode 26+
- Swift 6.2 (the package builds in the Swift 6 language mode with strict concurrency)

## Installation

Add the package with Swift Package Manager. In Xcode, choose **File > Add Package
Dependencies…** and enter the repository URL, or declare it in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/ideamtrls/iOSMtrls.git", branch: "main"),
],
targets: [
    .target(name: "MyApp", dependencies: ["iOSMtrls"]),
]
```

The library has no dependencies of its own. The
[swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing) package in
`Package.swift` is used only by this repository's tests, and SwiftPM never fetches it for
consumers.

## Quick start

```swift
import SwiftUI
import iOSMtrls

struct ProfileScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Profile")

                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Jane Appleseed")
                        VStack(alignment: .leading) {
                            Text("Jane Appleseed").font(.headline)
                            Text("Product designer")
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                        Spacer()
                        IMTag("Pro", systemImage: "star.fill", tint: .info)
                    }
                    Button("Follow") {
                        toast = IMToast.Item(text: "Following Jane", systemImage: "checkmark")
                    }
                    .buttonStyle(.imPrimary)
                }
                .imCard(padding: .imBlock)

                IMSection("Settings", style: .rows, inset: false) {
                    Toggle("Notifications", isOn: .constant(true))
                        .toggleStyle(.imRow)
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page.ignoresSafeArea())
        // Overlays attach to the scene root so they span the whole screen.
        .imToast(item: $toast)
    }
}
```

Every public symbol carries the `IM` / `im` prefix, so nothing collides with SwiftUI. Overlays
are modifiers driven by a binding, the same way `.sheet(item:)` is. Attach them to the
scene-root view, not to a sub-component.

## Components

| Category | Component | Purpose |
| --- | --- | --- |
| Foundations | `IMTheme` | Locked signature tokens: surface and page colors, shadows, hairlines, text and icon colors. |
| | `IMTokens`, `.imTokens(_:)` | Overridable style tokens (spacing, radii, semantic tints, type roles, motion), carried by the environment. |
| | `IMElevation`, `.imElevation(_:)` | The two-layer drop-shadow levels: `none`, `low`, `medium`, and `text`. |
| | `.imHairline(_:color:width:)` | The 0.5 pt outline stroke shared by every surface. |
| | `IMSurfaceStyle`, `.imSurfaceStyle(_:)` | Elevated or flat surface treatment, so nested surfaces never stack shadows. |
| | `IMSurfaceFill`, `IMTheme.Frosted` | The app's surface setting, solid or frosted: frosted surfaces blur the page or artwork behind them, with their own edge, highlight, secondary-text, and tint colors. |
| | `IMSemantic` | The shared info, success, warning, and destructive axis. |
| | `IMPageHeader`, `IMSectionHeader` | Screen titles and sentence-case section headers that stay legible over blur. |
| | `.imStatusBarEdge()` | The system's soft scroll edge under the status bar, for a screen with no top bar. |
| | `imInstantSwitch(_:)`, `.imCrossfade(value:)` | The two app-facing motion primitives: an instant root swap and a Reduce Motion-aware crossfade. |
| Actions | `.imPrimary`, `.imSecondary`, `.imGhost` | Button styles: filled surface buttons that follow the surface setting, and a label-only ghost. |
| | `IMIconButton` | Bare SF Symbol button with a full-size tap target and an optional badge. |
| | `IMCardButton`, `IMCardActionRow` | Icon-and-count actions inside a card, and the row that lays them out. |
| | `IMFloatingActionButton`, `.imFloatingActions` | The draggable floating action button and the scene hub that presents its menu. |
| | `IMActionGrid`, `IMActionGridRow`, `IMActionGridButton` | The bottom-anchored menu of action tiles, in rows of 2, 3, or 4, each tile `IMTheme.ActionGrid.tileHeight` tall. |
| | `IMFormActions` | The Save and Delete button row that closes a form sheet. |
| | `IMButtonPair` | Two page buttons that share a row at equal widths, or stack when a label won't fit in half of it. |
| Inputs | `IMTextField`, `IMSecureField`, `IMSearchField`, `IMTextEditor` | Single-line, password, search, and multiline text inputs. |
| | `IMFieldLabel` | Micro-label above an input that can't label itself. |
| | `IMSlider`, `IMStepper`, `IMColorPicker` | Flat row widgets for values and colors; the color row opens Apple's picker in the spotlight. |
| | `.toggleStyle(.imRow)`, `.datePickerStyle(.imRow)` | Row styles for stock `Toggle` and `DatePicker`. A date picker opens over the blurred screen, named by `.imDatePickerTitle`. |
| Selection | `IMSegmentedControl`, `IMMenuPicker`, `IMPickerOptions` | Single choice from a segmented strip, or from options the row, or any control, brings into the spotlight. |
| | `IMChipGroup` | Wrapping flow of multi-select chips. |
| | `IMFlowLayout` | Wrapping row layout for tags, chips, and other pills. |
| | `IMCalendar` | Month grid with today, selection, and event markers. |
| | `IMSelectionMark`, `.imSelectionCheck(_:)` | Corner checkmark for a selectable photo or album tile. |
| Navigation | `.imPanel`, `.imPanelChrome` | Styled native navigation pushes with a floating title bar. |
| | `.imKeepsPlace` | Keeps a root view where it was while another shows. |
| | `.imArtPanelChrome` | Panel chrome over art: the back chip beside a title and subtitle, on a dark frosted strip once scrolled. |
| | `IMToolbar`, `IMToolbarButton` | Top action strip of round surface chips. |
| | `IMTabs` | In-page tab strip that switches content. |
| | `IMPageIndicator` | Dot strip for paged content. |
| Layout | `.imCard()` | The floating surface: fill, radius, two-layer shadow, solid or frosted with the surface setting. |
| | `.imRowPadding()` | The one row recipe every row uses: 16 pt sides, 22 pt above and below the content. One line of text makes a 64 pt row; taller content makes a taller row. |
| | `IMSection` | Titled group — a card of rows, a padded card block, or a flat block — with an optional footer. |
| | `.disclosureGroupStyle(.imCard)` | Expandable card. |
| | `IMDivider` | Hairline separator with an optional leading inset. |
| Lists | `IMListRow`, `IMListCard` | Full-bleed row and card-shaped row for vertical lists. |
| | `IMReorderableRowList`, `IMReorderableCardList` | Drag-to-reorder lists of rows or cards. |
| | `IMSwipeableRow`, `IMSwipeAction` | Row with trailing swipe actions. |
| | `.labeledContentStyle(.imRow)` | Label and value row. |
| Feedback | `.imBanner(item:onTap:)` | Top banner that dismisses itself after a delay, with an optional tap action. |
| | `.imToast(item:anchor:)` | Short bottom confirmation pill. |
| | `.imLoadingOverlay(isPresented:message:)` | Full-screen blocking progress. |
| | `IMEmptyState` | Icon, title, description, and an optional call to action. |
| | `IMSkeleton`, `.imShimmer()` | Shimmering loading placeholders. |
| | `.progressViewStyle(.imSpinner)`, `.imBar` | Spinner and linear progress styles. |
| Overlays | `.imSheet(isPresented:)`, `.imSheet(item:)` | Bottom sheet card, full height or sized to its content, with an optional title that content scrolls under. |
| | `.imDiscardGuard(_:)` | Inside a sheet's content: while there are unsaved changes, a drag, a tap outside, or escape asks "Discard Changes?" before closing. |
| | `.imAlert(item:)` | Blocking confirmation dialog. |
| | `.imActionsOverlay(isPresented:)` | Blurred full-screen layer for a menu of actions. |
| | `.imSpotlight(item:)`, `.imHoldable(_:)` | One element up close on a card over the blur, with optional title and tiles; opened by a press and hold or a tap. |
| | `.imPickerSpotlight(isPresented:title:)` | A titled card of options over the blur, opened from any control, above everything. |
| | `IMBlur`, `IMBackdropBlur`, `.imPausedBackdrop` | The two blurs (frost, under frosted surfaces, and the lighter mist, behind modal overlays), the Gaussian backdrop blur that draws them, and the paused-world blur-plus-scrim. |
| Data Display | `IMAvatar` | Photo or initials in a circle or rounded square. |
| | `IMBadge`, `.imBadge` | Dot or count badge. |
| | `IMTag` | Tinted status or category pill. |
| | `IMRemoteImage` | Cached async image with a fallback. |
| | `IMArtThumbnail`, `IMArtCard` | Art as a row's square thumbnail, with a placeholder glyph, or as an elevated card. |
| | `IMImagePipeline` | Loads every image at the size it's drawn, from the network or the app's own store; local files are opt-in. |
| | `.imArtBackdrop`, `.imArtText` | Art behind a screen, blurred and washed light in light mode and dark in dark mode, with adjustable blur and washes, and the text that sits on it. |
| | `.imArtRow`, `.imArtRows` | The same color at the row level: it scrolls with each row and blends into its neighbors. |
| | `IMTimeline` | Vertical rail of timeline entries. |
| | `IMCardStack` | Stack of swipeable cards. |
| | `IMCarousel` | Horizontal pager that shows the neighboring cards. |

Components that display a string or an SF Symbol also take custom content. Each string
initializer, such as `IMTag("Active", …)`, `IMSectionHeader("Recents")`, or
`IMListRow(title:subtitle:)`, has a `@ViewBuilder` counterpart that keeps the component's
treatment and lets you supply the content.

## Theming

The tokens come in two tiers. The signature look is locked on `IMTheme` and can't be themed:
the inverted surfaces, the shadow recipe, the hairlines, and the selection ring. Everything
else lives on `IMTokens` and flows through the environment, so you can re-tune it for a whole
app or for one subtree:

```swift
// Tweak one token for a subtree.
FeedView().imTokens { $0.semantic.info = .teal }

// Or install a custom set at the app root.
var brand = IMTokens.standard
brand.radius = .init(sm: 4, md: 6, lg: 10)
RootView().imTokens(brand)
```

Custom views that should follow overrides read `@Environment(\.imTokens)` instead of the
`IMTheme` statics.

## Testing

The unit tests cover tokens, layout math, accessibility, and component logic. Some of them lay
out views on an iPhone 17 Pro sized screen, using the off-screen window from
swift-snapshot-testing. The tests need an iOS 26 simulator.

In Xcode, open the package, pick an iOS 26 simulator, and choose **Product > Test**. From the
command line:

```bash
xcodebuild test -scheme iOSMtrls \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'
```

To run one test class, add `-only-testing:iOSMtrlsTests/<TestClass>`.

## Documentation

The package ships a DocC catalog (`Sources/iOSMtrls.docc`) with a categorized symbol index and
articles on getting started, theming, the floating-actions pattern, and motion. Every public
symbol has a doc comment. Build the documentation in Xcode with **Product > Build
Documentation**, or from the command line:

```bash
xcodebuild docbuild -scheme iOSMtrls -destination 'generic/platform=iOS Simulator'
```

Each component file also carries light and dark `#Preview` blocks, so the Xcode canvas works as
a live reference.
