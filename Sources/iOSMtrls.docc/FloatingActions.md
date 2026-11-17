# Floating Actions

Give a scene one floating hub that opens a grid of its actions, in place of a tab bar or a
crowded toolbar.

## Overview

A scene built with iOSMtrls usually has no tab bar and very little toolbar chrome. Instead, one
``IMFloatingActionButton`` floats at the bottom of the screen. Tapping it blurs the scene and
raises an ``IMActionGrid``: bottom-anchored rows of large tiles that hold everything the user
can do from that scene. Those actions include composing, searching, switching the scene's
top-level view, and leaving. The pattern keeps the content full-bleed and puts every action
within thumb reach.

### Attach the hub

``SwiftUICore/View/imFloatingActions(isPresented:offset:alignment:bottomInset:accessibilityLabel:menu:)``
does the whole job: it places the button, presents the menu through
``SwiftUICore/View/imActionsOverlay(isPresented:content:)``, and coordinates both with every other
overlay. Attach it to the scene root, after the scene's other presentation modifiers, so the
whole scene sits inside it.

```swift
struct FeedScene: View {
    enum Root { case feed, alerts }

    @State private var root: Root = .feed
    @State private var showsActions = false
    @State private var fabOffset: CGSize = .zero
    @State private var showsCompose = false
    @State private var toast: IMToast.Item?

    var body: some View {
        NavigationStack {
            Group {
                switch root {
                case .feed: Text("Feed")
                case .alerts: Text("Alerts")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(IMTheme.Surface.page.ignoresSafeArea())
        }
        .imSheet(isPresented: $showsCompose, height: .content) {
            Text("New post").padding(IMTheme.Spacing.lg)
        }
        .imToast(item: $toast)
        .imFloatingActions(isPresented: $showsActions, offset: $fabOffset) {
            IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "square.and.pencil", title: "Compose") {
                        showsActions = false
                        showsCompose = true
                    },
                    IMActionGridButton(systemImage: "link", title: "Copy Link") {
                        showsActions = false
                        toast = IMToast.Item(text: "Link copied", systemImage: "link")
                    }
                )
                IMActionGridRow(
                    IMActionGridButton(
                        systemImage: "list.bullet.rectangle",
                        title: "Feed",
                        active: root == .feed
                    ) {
                        imInstantSwitch { root = .feed }
                        showsActions = false
                    },
                    IMActionGridButton(
                        systemImage: "bell",
                        title: "Alerts",
                        active: root == .alerts
                    ) {
                        imInstantSwitch { root = .alerts }
                        showsActions = false
                    },
                    IMActionGridButton(systemImage: "gearshape", title: "Settings") {
                        showsActions = false
                    }
                )
            }
        }
    }
}
```

The menu dismisses when the user taps outside it, drags it down, or uses the VoiceOver escape
gesture. Tiles do not dismiss it on their own. Set `isPresented` back to `false` in each tile's
action, as shown above.

### Lay out the grid

``IMActionGrid`` is a fixed recipe. A spacer pushes its rows to the bottom of the screen, the
rows are spaced and inset by the spacing tokens, and the last row clears the home indicator.

``IMActionGridRow`` holds exactly two, three, or four tiles. It has one initializer for each of
those counts and no initializer for a single tile or an array, so a row with the wrong number
of tiles is a compile error, not a layout bug. The tiles split the row into equal columns.

``IMActionGridButton`` is the tile: an SF Symbol over a caption on a card surface
``IMTheme/ActionGrid/tileHeight`` (76 pt) tall, tappable across the whole tile. In the menu the
tiles are always solid, whatever the app's surface setting, so they never show the blurred screen
through them. Pass `active: true` to mark the current choice in a mode-switching row with an
accent ring. Pass `role: .destructive` for an exit or delete tile. Apply `.disabled(_:)` to grey
a tile out, exactly as you would on a `Button`.

### Overlays always beat the FAB

The floating button stays above the scene's content and above pushed panels, because panels are
navigation. It is never drawn on top of an overlay. ``SwiftUICore/View/imSheet(isPresented:height:title:content:)``,
``SwiftUICore/View/imBanner(item:onTap:)``, ``SwiftUICore/View/imToast(item:anchor:)``,
``SwiftUICore/View/imAlert(item:)``, ``SwiftUICore/View/imActionsOverlay(isPresented:content:)``, and
``SwiftUICore/View/imLoadingOverlay(isPresented:message:)`` each report their presentation up the
view tree through ``IMOverlayActivePreferenceKey``, and the hub fades its button out while any
of them is up. The report travels as a preference, from child to parent, so it works wherever
inside the hub the overlay is attached and in any modifier order.

### Position and disable the button

- **Moveable.** A tap opens the menu. A long press (300 ms) lifts the button with a haptic, and
  the user can then drag it anywhere. The position lives in the `offset` binding. Keep that
  state in the scene root, because the button is removed and re-created whenever an overlay
  hides it.
- **Placement.** The button rests centered and flush with the bottom edge. Pass `alignment` to
  move it to a side, and `bottomInset` to lift it above a bottom bar such as a batch-selection
  toolbar.
- **Disabled.** Apply `.disabled(_:)` after the hub, for example while the scene's content is
  loading. That disables the wrapped scene as well. A `.disabled(_:)` inside the scene does not
  reach the button.
- **Fixed glyph.** The button always shows `plus` and is 56 pt across
  (``IMFloatingActionButton/diameter``). For any other icon, use ``IMIconButton``.
- **Always solid.** Like the menu's tiles, the button is solid whatever the app's surface
  setting, so the way into the scene's actions is always easy to see.

``IMFloatingActionButton`` is public so that you can measure around it, but it is visual only.
Present it through the hub rather than placing it by hand, which would lose the overlay
coordination.
