# iOSMtrls

A SwiftUI design system for iOS. It provides visual components (surfaces,
controls, content, and collections) and the design tokens behind them. It
contains no app logic or data.

Floating surfaces such as cards and pills render white in light mode and black
in dark mode. They sit on a page background that uses Apple's
`secondarySystemBackground` in light mode and a custom near-black in dark mode.
Lift comes from a two-layer drop shadow rather than a lighter surface fill.

## Requirements

- iOS 26+
- Xcode 26, Swift 6.2

## Adding it to a project

iOSMtrls is a Swift package. Add it in Xcode under File > Add Package
Dependencies, or list it in your `Package.swift`:

```swift
.package(url: "https://github.com/<owner>/iOSMtrls.git", branch: "main")
```

Then add `iOSMtrls` to your target's dependencies.

## Using it

Components are prefixed `IM`. Design tokens are defined on `IMTheme`. Surface
treatments are applied as view modifiers, and the button, toggle, picker, and
similar styles conform to the matching SwiftUI style protocols.

```swift
import SwiftUI
import iOSMtrls

struct ProfileCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            Text("Jane Appleseed")
            Text("Designer").foregroundStyle(IMTheme.Text.secondary)
            Button("Follow") {}.buttonStyle(.imPrimary)
        }
        .imCard()
    }
}
```

## Theming

Tokens come in two tiers. The signature look — the inverted white/black
floating surfaces, the two-layer shadow recipe, hairlines, the selection
ring — is locked on `IMTheme` and not themable; it is the point of the
library. Everything else (semantic tints, the spacing scale, corner radii,
input metrics, motion) lives on `IMTokens` and flows through the SwiftUI
environment, so apps can re-tune it globally or per subtree:

```swift
// Tweak one token for a subtree:
FeedView().imTokens { $0.semantic.info = .teal }

// Or install a custom set at the app root:
var brand = IMTokens.standard
brand.radius = .init(sm: 4, md: 6, lg: 10)
RootView().imTokens(brand)
```

Components that display strings or SF Symbols also accept custom content:
every string init (`IMTag("Active", ...)`, `IMSectionHeader("Recents")`,
tab labels, chip labels, list-row titles) has a `@ViewBuilder` counterpart
that keeps the component's visual treatment while you supply the content.

## Components

**Tokens.** `IMTheme` defines the locked signature tokens; `IMTokens` carries
the overridable layer (spacing on a 4pt grid, corner radii, semantic tints,
motion) through the environment. `IMElevation` and a hairline border modifier
apply the shadow and stroke recipes.

**Surfaces, Frames.** Static surfaces that frame content: the `.imCard`
modifier, `IMPanel`, `IMSection`, `IMListRow`, `IMList`, `IMToolbar`, and a card
`DisclosureGroupStyle`.

**Surfaces, Overlays.** Transient layers driven by state: `.imSheet`,
`.imBanner`, `.imToast`, `IMActionsOverlay`, `.imLoadingOverlay`, and
`IMBackdropBlur`.

**Controls, Buttons.** The `.imPrimary`, `.imSecondary`, and `.imGhost` button
styles, plus `IMCardButton`, `IMActionGridButton`, and `IMFloatingActionButton`.

**Controls, Inputs.** `IMTextField`, `IMSecureField`, `IMTextEditor`, and
`IMSearchField`.

**Controls, Pickers.** `IMSegmentedControl`, `IMMenuPicker`, `IMSlider`,
`IMStepper`, and row styles for `DatePicker` and `Toggle` (place inside
`.imCard()` to surface them).

**Content.** `IMSectionHeader`, `IMTag`, `IMAvatar`, `IMRemoteImage`,
`IMEmptyState`, `IMDivider`, `IMSkeleton`, plus `ProgressView` and
`LabeledContent` styles.

**Collections.** `IMCardStack`, `IMCarousel`, `IMChipGroup`,
`IMReorderableList`, and `IMTabs`.

## What's where

```
Sources/
  Tokens/        theme, elevation, hairlines
  Surfaces/      Frames/ (cards, panels, lists) and Overlays/ (sheets, toasts, banners)
  Controls/      Buttons/, Inputs/, Pickers/
  Content/       avatars, tags, dividers, empty states, skeletons
  Collections/   carousels, card stacks, chip groups, tabs
```

## Documentation

Every component file carries `#Preview` blocks (light and dark) so the Xcode
canvas doubles as a component reference, and every public symbol has a doc
comment for inline Quick Help.

## Demo app

`Demo/` is a catalog app. Five **Scenes** lead — realistic screens (Social
feed, Auth flow, Gallery, Planner, Now Playing) composed entirely from the
library, showing how the parts fit together. Below them, every component gets
a page with state variants, collapsible code snippets, interactive
playgrounds for the most configurable components, and a light/dark toggle in
the navigation bar.

The Xcode project is not checked in. Generate it from `Demo/project.yml` with
[XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
brew install xcodegen      # if you don't already have it

cd Demo
xcodegen generate
open Demo.xcodeproj
```

Then run the Demo scheme on an iOS 26 simulator.
