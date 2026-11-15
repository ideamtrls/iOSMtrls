# Getting Started

Add the package, build a first screen from floating cards and button styles, and attach
overlays at the scene root.

## Overview

iOSMtrls is a single SwiftPM library with no runtime dependencies. It targets iOS 26 and builds
in the Swift 6 language mode with strict concurrency.

### Add the package

In Xcode, choose **File > Add Package Dependencies…** and enter the repository URL:

```
https://github.com/ideamtrls/iOSMtrls.git
```

Or declare it in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/ideamtrls/iOSMtrls.git", branch: "main"),
],
targets: [
    .target(name: "MyApp", dependencies: ["iOSMtrls"]),
]
```

Then `import iOSMtrls` next to `import SwiftUI`.

### Build a first screen

A screen is a page background with floating surfaces on top of it. Paint the page with
``IMTheme/Surface/page``, then lift content onto it with
``SwiftUICore/View/imCard(padding:radius:elevation:)``. The card draws the white/black surface
fill, the two-layer shadow, and the dark-mode hairline. Buttons get the same treatment through
the ``SwiftUI/ButtonStyle/imPrimary``, ``SwiftUI/ButtonStyle/imSecondary``, and
``SwiftUI/ButtonStyle/imGhost`` styles. The surfaces are solid by default; set
``IMTokens/surfaceFill`` to ``IMSurfaceFill/frosted`` with `.imTokens { $0.surfaceFill = .frosted }`
and they frost the page or artwork behind them instead (see <doc:Theming>).

```swift
import SwiftUI
import iOSMtrls

struct ProfileScreen: View {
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
                    }
                    Button("Follow") {}
                        .buttonStyle(.imPrimary)
                    Button("Message") {}
                        .buttonStyle(.imSecondary)
                }
                .imCard(padding: .imBlock)
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page.ignoresSafeArea())
    }
}
```

Surfaces nest without stacking shadows. A card sets ``IMSurfaceStyle/flat`` on its content, so
a second `.imCard()` or an ``IMListCard`` placed inside it renders flat on the parent surface,
with no extra fill, shadow, or padding. Widgets such as ``IMTextField``, ``IMStepper``, and the
`.imRow` toggle and date-picker styles never draw a surface of their own. Put them inside a
card, an ``IMSection``, or a sheet.

### Attach overlays at the scene root

Banners, toasts, alerts, sheets, the actions overlay, and the loading overlay are view modifiers
that overlay their receiver. Attach them to the view that is the whole screen, usually the
`NavigationStack` or `ScrollView` at the root of the scene. Attached to a sub-component, an
overlay is clipped to that component's bounds, and its blur and tap catcher cover only part of
the screen.

Each modifier is driven by a binding, the same way `.sheet(item:)` is. Set the item to present
the overlay. The overlay clears the item when it dismisses.

```swift
struct InboxScene: View {
    @State private var toast: IMToast.Item?
    @State private var alert: IMAlert.Item?
    @State private var showsCompose = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IMTheme.Spacing.lg) {
                    Button("Compose") { showsCompose = true }
                        .buttonStyle(.imPrimary)
                    Button("Archive All", role: .destructive) {
                        alert = IMAlert.Item(
                            title: "Archive all messages?",
                            confirm: .init(label: "Archive", role: .destructive) {
                                toast = IMToast.Item(text: "Archived", systemImage: "archivebox")
                            },
                            cancel: .init(label: "Cancel")
                        )
                    }
                    .buttonStyle(.imSecondary)
                }
                .padding(IMTheme.Spacing.lg)
            }
            .background(IMTheme.Surface.page.ignoresSafeArea())
        }
        // Scene root: every overlay spans the full screen.
        .imSheet(isPresented: $showsCompose, height: .content) {
            Text("New message").padding(IMTheme.Spacing.lg)
        }
        .imAlert(item: $alert)
        .imToast(item: $toast)
    }
}
```

Pushed screens are navigation, not overlays. Use ``SwiftUICore/View/imPanel(item:title:content:)``
or ``SwiftUICore/View/imPanel(isPresented:title:content:)`` inside the `NavigationStack`. They are
styled native pushes, so the system provides the back-swipe and the Reduce Motion behavior.

### Next steps

- <doc:FloatingActions> adds the scene's floating action hub.
- <doc:Theming> covers re-tuning spacing, radii, tints, and motion.
- <doc:Motion> explains how screens change without hand-rolled animation.
