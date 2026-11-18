# iOSMtrls

A SwiftUI design system for iOS 26: the look and the components of an app, none of the logic.
Pre-release, so the API still moves.

## Six apps

Social, Music, Photos, Calendar, Shop and Account, built from nothing but the kit. They live in
the demo app.

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/social-01-feed-dark.jpg"><img src="Screenshots/social-01-feed.jpg" width="250" alt="Social: a feed of posts on frosted cards"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/music-03-album-dark.jpg"><img src="Screenshots/music-03-album.jpg" width="250" alt="Music: an album page standing on its cover art"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/photos-01-library-dark.jpg"><img src="Screenshots/photos-01-library.jpg" width="250" alt="Photos: the library grid under its filter chips"></picture>
</p>
<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/calendar-01-month-dark.jpg"><img src="Screenshots/calendar-01-month.jpg" width="250" alt="Calendar: the month grid above today's agenda"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/shop-01-home-dark.jpg"><img src="Screenshots/shop-01-home.jpg" width="250" alt="Shop: a coffee roaster's featured carousel and product cards"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/account-01-intro-dark.jpg"><img src="Screenshots/account-01-intro.jpg" width="250" alt="Account: the Scrollies intro over a blurred photo, with Sign In and Create Account"></picture>
</p>

## What's different

### One + instead of tab bars

Each app keeps its navigation behind a single + button. It opens a remote: big tiles that switch
views (the current one ringed) or do something, and in Music, a working player.

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/social-00-menu-dark.jpg"><img src="Screenshots/social-00-menu.jpg" width="250" alt="Social's remote: Compose and Search tiles over Feed, Alerts, Profile and Exit, with Feed ringed"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/music-05-menu-dark.jpg"><img src="Screenshots/music-05-menu.jpg" width="250" alt="Music's remote: the playing song's controls above Artists, Player, Queue and Exit tiles"></picture>
</p>

### Blur and frost, never see-through

The remote, sheets and press-and-hold menus blur the screen behind them. Flip one setting and every
surface over art turns frosted, a blur of what's behind it, while the + and the remote's tiles
always stay solid.

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/shop-02-quick-add-dark.jpg"><img src="Screenshots/shop-02-quick-add.jpg" width="250" alt="Shop: holding a coffee brings it up close over the blurred store, with solid 250 g, 500 g and 1 kg tiles"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/photos-07-detail-dark.jpg"><img src="Screenshots/photos-07-detail.jpg" width="250" alt="Photos: a photo over a blurred copy of itself, its date on a frosted card"></picture>
</p>

### Room to breathe

Rows run 64 pt where iOS usually uses 44, so forms breathe and every row is easy to hit.

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/calendar-05-new-event-scrolled-dark.jpg"><img src="Screenshots/calendar-05-new-event-scrolled.jpg" width="250" alt="Calendar: the New Event form, row after 64 pt row"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="Screenshots/account-06-settings-dark.jpg"><img src="Screenshots/account-06-settings.jpg" width="250" alt="Account: settings rows with toggles, 64 pt each"></picture>
</p>

## Requirements

- iOS 26+
- Xcode 26+
- Swift 6.2

## Install

Add it with Swift Package Manager, through **File > Add Package Dependencies…** in Xcode or in
`Package.swift`; it brings no dependencies of its own.

```swift
dependencies: [
    .package(url: "https://github.com/ideamtrls/iOSMtrls.git", branch: "main"),
],
targets: [
    .target(name: "MyApp", dependencies: ["iOSMtrls"]),
]
```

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
                Button("Follow") {
                    toast = IMToast.Item(text: "Following Jane", systemImage: "checkmark")
                }
                .buttonStyle(.imPrimary)
                .imCard(padding: .imBlock)
                IMSection("Settings", style: .rows, inset: false) {
                    Toggle("Notifications", isOn: .constant(true))
                        .toggleStyle(.imRow)
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page.ignoresSafeArea())
        .imToast(item: $toast)
    }
}
```

Everything the library adds starts with `IM` or `im`, so nothing collides with SwiftUI, and
overlays such as `.imToast` attach to the scene's root view so they cover the whole screen.

## Make it yours

```swift
// Tweak one token for a subtree.
FeedView().imTokens { $0.semantic.info = .teal }
```

Spacing, radii, tints, type and motion ride the environment, so an override reaches everything
below it, and the same call with `$0.surfaceFill = .frosted` frosts a whole app.

## Run the demo

Generate the demo's Xcode project, open it, and run the **Demo** scheme on an iOS 26 simulator;
the six apps sit under Showcase, at the bottom of its sidebar.

```bash
brew install xcodegen   # once
cd Demo
xcodegen generate
open Demo.xcodeproj
```

## Build and test

The package is iOS-only, so `swift build` on a Mac won't do; test it on an iOS 26 simulator:

```bash
xcodebuild test -scheme iOSMtrls \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'
```
