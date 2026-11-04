---
scope: The framework's opinions about how to compose its parts into a screen — color under frosted cards, the remote, folding, and press and hold. Patterns store taste; they are recipes over existing components, not new widgets.
globs: [Sources/DataDisplay/ArtBackdrop.swift, Sources/Actions/FloatingActionButton.swift, Sources/Overlays/ActionsOverlay.swift, Sources/Inputs/DatePicker.swift]
keywords: [pattern, patterns, opinion, taste, composition, complex widgets, blurred background, color under cards, frosted, row-level backdrop, remote, TV remote, main navigation, tab bar, action overlay, folding, docked media, press and hold, peek, preview card, date and time overlay]
updated: 2026-11-03
---

# Patterns

How iOSMtrls wants a screen put together. A pattern is an opinion over existing parts: when you build an app, follow these before inventing a layout. Reference screens: kitkat (a vertical video app) and the Showcase scenes.

## Color under frosted cards

Any view with cards sits on heavily blurred pictures relevant to the app. The pictures supply the color variation.

- **Color lives at the row level.** Each row has its own picture behind it, and that picture scrolls with the row. Nothing behind the page swaps as you scroll.
- **Colors blur into each other.** There is never a visible line between two rows' colors, so the pictures are laid out as one layer and blurred together.
- **Cards on the backdrop are frosted** (`fill: .frosted`), so the color comes through. Their buttons are frosted too.
- **What floats above the page stays solid:** remote tiles, the + button, the back button, a press-and-hold preview.
- **Rows go inside a frosted card** on these views. Full-width flat rows would cut the color into strips.
- **Views with no pictures of their own still get color.** Decoration is not a substitute: use real pictures, never drawn shapes.
- **Text is white art text** (`imArtText()`) on darkened pictures.

## The remote

The action overlay (`.imFloatingActions`, `IMActionGrid`) IS the app's main navigation, like a TV remote with big buttons for the views and actions the app needs. An app has as many views as it needs, not as many as fit on a tab bar.

- Every view stays mounted (`.imRemoteView(isShowing:)`) with its own navigation path.
- It sits on top and goes away. Opening and closing it changes nothing underneath.
- A view tile switches to that view and closes the remote. A view you leave stays as you left it, page and scroll position included, for when you come back.
- Views and actions share the remote, and the current view's tile is ringed (`active:`).
- It can hold live controls that work without closing it, in the same place they sit on the page (Music's transport).
- The same buttons stay in the same places wherever you are. Rows hold 2, 3 or 4 tiles.
- A page may carry a shortcut to a view (Social's bell) as long as the remote reaches that view too.

## Folding

Secondary content folds into single rows that open in place, so you never leave what you were looking at (`.imCard` disclosure). Any page can use it. Kitkat's Transcript and Thread rows, under a docked video, are the reference.

## Press and hold

The remote for one specific thing. Holding an item blurs the screen and shows a solid preview card of it with 2 or 3 tiles of things to do with it, low on the screen where the remote's tiles sit.

- A tap still does the item's main thing, and a vertical drag that starts on it still scrolls.
- The hold gives a light haptic. VoiceOver users get the same actions directly on the item.
- Nothing underneath changes unless you pick a tile.
- A visible button opens it only where people wouldn't otherwise find it.

**Dates and times work the same way.** Tapping a date or time blurs the whole screen and shows the field's name as a header above its widget. Date and time sit together, as Apple's do, so it stays open until you tap away and changes apply as you make them. A date-only field shows just the calendar.

## Where the scenes stand

- **Music** follows color (Artists and Artist pages at the row level) and the remote.
- **Social** follows color (Feed and Alerts at the row level, frosted cards) and the remote. Most of its portraits are black and white, so its color is weaker than Music's. The Catch up deck stays solid, because its peeks would show through frost, and the Profile's `IMTabs` strip is solid too.
- **Photos, Shop and Social** keep each view's place. Calendar and Account still swap their root views out, so a view there loses its scroll position.
- **Social's post menu** opens from a hold, and its "More" button stays because a hold on a text post is hard to discover.
- **Known gaps on art backdrops:** Social has no light status bar (Music has its own private one), so a dark clock can sit on dark art in light mode, and frosted cards scrolled under the status bar stay partly legible behind the clock.
- **Folding** under docked media exists only in the kitkat mockups.

## See also
- `DemoScenes.md` — the scene rules these patterns shape
- `Overlays.md` — the blur, the scrim and the overlay rules
- `DataDisplay.md` — the art backdrop and art text
