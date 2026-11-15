---
scope: The framework's opinions about how to compose its parts into a screen — the two surface layers and the surface setting, color under cards, the remote, folding, and press and hold. Patterns store taste; they are recipes over existing components, not new widgets.
globs: [Sources/DataDisplay/ArtBackdrop.swift, Sources/Actions/FloatingActionButton.swift, Sources/Overlays/ActionsOverlay.swift, Sources/Inputs/DatePicker.swift]
keywords: [surfaces, two layers, backdrop layer, surface layer, surface setting, surfaceFill, solid, frosted, the tint, tinted, Reduce Transparency, frosted sheet, sheets, empty state, imArtBackdrop, art tone, art follows the mode, pattern, patterns, opinion, taste, composition, complex widgets, blurred background, color under cards, row-level backdrop, light mode, dark mode, appearance, readable text over art, remote, TV remote, main navigation, tab bar, action overlay, folding, docked media, press and hold, peek, preview card, date and time overlay]
updated: 2026-11-14
---

# Patterns

How iOSMtrls wants a screen put together. A pattern is an opinion over existing parts: when you build an app, follow these before inventing a layout. Reference screens: kitkat (a vertical video app) and the Showcase scenes.

## Surfaces: two layers, one setting

A screen has two layers.

- **The backdrop layer** is what the screen stands on: the app's backdrop (the page color, a branded gradient, an art backdrop), a sheet's background, and the blurred screen behind the remote and the spotlight. It is always frosty or plain as the app made it, and the setting never changes it.
- **The surface layer** is everything on it: cards, sections, buttons, tabs, chips, tags, the segmented control, the + and the held item. The app's one surface setting, `IMTokens.surfaceFill`, decides how they fill, set once at the scene root with `.imTokens { $0.surfaceFill = .frosted }` as its outermost modifier so its sheets, overlays and the + read it.

| Setting | A surface on the backdrop | A piece sitting on frost (a field, row, button or chip in a frosted card or on a sheet) |
|---|---|---|
| `.solid` (the library default) | opaque `Surface.primary` | solid |
| `.frosted` | frosted: blur under a translucent fill, a light edge | the tint (`IMTheme.Frosted.embeddedFill`): the solid color made translucent, no blur, the same edge |

- **Text on frost and the tint takes the frosted colors** (`IMTheme.Frosted.secondaryText`, `IMTheme.Frosted.tint`), which a surface hands its content with no caller code.
- **Chips with a background** follow the setting: in a solid app an unselected chip is a quiet wash (`IMTheme.quietChipFill`), in a frosted app it is frosted on the backdrop and tinted on frost. A selected chip draws its accent over that.
- **Reduce Transparency turns every surface solid**, sheets included. Cards, buttons, tabs, rows, the + and a sheet's card are the opaque `Surface.primary`; the chip, tag and segmented-track washes stay light washes with no blur. The backdrop layer keeps its blur (`Foundations.md`).

## Color under cards

Any view with cards sits on heavily blurred pictures relevant to the app. The pictures supply the color variation.

- **Color lives at the row level.** Each row has its own picture behind it, and that picture scrolls with the row. Nothing behind the page swaps as you scroll.
- **Colors blur into each other.** There is never a visible line between two rows' colors, so the pictures are laid out as one layer and blurred together.
- **The cards follow the app's surface setting** (Surfaces, above): the cards, tabs, buttons, the + and Back, the remote's tiles and a press-and-hold preview are all one look, solid or frosted, never mixed.
- **Empty states sit on the page's own background**, never on a card: the icon, title, description and actions lie on the raw app background (the page color or the app's backdrop), and only their buttons float.
- **Controls under a carousel or card stack get no card.** Its buttons are flat (`elevation: .none`), set a little apart from the deck, so nothing pulls focus from the swipe, and its page indicator lies on the page (catalog Carousel, Shop's featured carousel). The catalog Card Stack carries no controls at all: the deck alone, swiped.
- **Every sheet is frosted.** A sheet's background is on the backdrop layer and frosted in either setting, so `.imSheet` takes no surface. What it holds follows the app's surface setting: solid in a solid app (its rows sit in a solid card, and its buttons and fields are solid), tinted in a frosted one. Under Reduce Transparency every surface is solid, the sheet's card included (`Foundations.md`).
- **It needs rows.** A screen built as a grid has no rows to carry color and doesn't use this pattern.
- **An app can use one branded backdrop instead.** Social puts the same gradient behind every screen, so it always looks like itself. Its surfaces follow the surface setting like any other.
- **A picture as a whole app's background** goes through `.imArtBackdrop`, like any art: light in light mode, dark in dark mode, with adjustable blur and washes. Text on it reads against it like any text on art (below). Calendar, Photos and Account use the default heavy blur, so a picture reads as its colors; Shop lowers it so its beans read as beans.
- **Rows go inside a card** on these views. Full-width flat rows would cut the color into strips.
- **Views with no pictures of their own still get color.** Decoration is not a substitute: use real pictures, never drawn shapes.
- **Text on the pictures reads against them**, light or dark (Readable text over art, below).

## Readable text over art

Art follows the mode, and text reads against the art.

- **The UI follows the system's mode entirely.** Cards, buttons, tiles, sheets, the spotlight, controls and the status bar are all light in light mode and all dark in dark mode. Nothing forces part of a screen into the other mode.
- **Art follows the mode too.** The art backdrop and art rows wash every picture toward the mode — white in light mode, black in dark mode — so a screen over art is light in light mode and dark in dark mode whatever the picture, a white or black cover included, and keeps the picture's color as a pastel or a deep shade (`DataDisplay.md`).
- **Text on art takes the art's tone.** Text lying directly on art, not on a card, frost or the tint, uses the art's colors: near-black on light art, white on dark art, each with a shadow in the other tone (`.imArtText()`), and a secondary color that holds on art (`IMTheme.Text.secondary` resolves it from the surface, `Foundations.md`). With the default washes the tone is the mode's, and the art's primary text holds 8.5:1 and its secondary 5.5:1 over any picture, where two rows' colors blend included.
- **A sharp picture or a lighter wash names its tone.** An app that lowers the washes or shows art the washes don't decide passes the art's `tone:`, and everything on that art follows it. Frost over art an app chose not to wash is the app's to check.
- **Everything on art reads it with no caller code.** Section headers and footers, page headers, empty states, the ghost button (a destructive one in a red that holds on art), the art panel's bar and strip, and the spotlight's title follow the art's tone; the spotlight washes the blurred screen toward the mode so its title holds over any art.
- **Text on cards follows the mode.** On a solid card the system's labels; on frost and the tint the frosted colors, which the surface hands its content.
- **The status bar follows what's under it.** `.imStatusBar()` at a scene root follows the tone the art at the top reports, else the mode; a sharp picture under the bar declares its tone with `.imStatusBarTone(_:)`. No scene forces light icons.
- **No art means the page color.** No rows, no picture yet, a page between pictures: the mode's page color (`IMTheme.Surface.page`) exactly, never a fixed dark color. A row's band keeps its last picture until its new one is ready (`imArtRow(url:)`).

## The remote

The action overlay (`.imFloatingActions`, `IMActionGrid`) IS the app's main navigation, like a TV remote with big buttons for the views and actions the app needs. An app has as many views as it needs, not as many as fit on a tab bar.

- Every view stays mounted (`.imKeepsPlace(isShowing:)`) with its own navigation path.
- It sits on top and goes away. Opening and closing it changes nothing underneath.
- A view tile switches to that view and closes the remote. A view you leave stays as you left it, page and scroll position included, for when you come back.
- Views and actions share the remote, and the current view's tile is ringed (`active:`).
- It can hold live controls that work without closing it, in the same place they sit on the page (Music's transport).
- The same buttons stay in the same places wherever you are. Rows hold 2, 3 or 4 tiles.
- A page may carry a shortcut to a view (Social's bell, Shop's bag) as long as the remote reaches that view too, and the shortcut pushes the view as a panel whose Back returns to where it was pressed; the remote's tile swaps the root instead.

## Folding

Secondary content folds into single rows that open in place, so you never leave what you were looking at (`.imCard` disclosure). Any page can use it. Kitkat's Transcript and Thread rows, under a docked video, are the reference.

## Press and hold

The remote for one specific thing. Holding an item blurs the screen and shows a preview card of it with 2 or 3 tiles of things to do with it, low on the screen where the remote's tiles sit.

- **The library owns it:** `.imHoldable(_:)` on the item is the hold and its haptic, `.imSpotlight(item:content:actions:)` at the scene root the presentation and the one definition of each item's tiles (`Overlays.md`). The held item is a surface on the backdrop layer, the blurred screen: frosted in a frosted app, solid in a solid one and under Reduce Transparency, whatever it was on the screen.

- A tap still does the item's main thing, and a vertical drag that starts on it still scrolls.
- The hold gives a light haptic. VoiceOver users get the same tiles directly on the item, as its custom actions in tile order, with no app code.
- Nothing underneath changes unless you pick a tile.
- A visible button opens it only where people wouldn't otherwise find it.

**Every picker works the same way** — the same spotlight, opened by a tap instead of a hold, titled, because a field needs naming where a held item doesn't, and with no tiles. Tapping a date, a color or a menu row blurs the whole screen and shows the field's name as a header above its widget: the calendar (date and time together, as Apple's do; a date-only field shows just the calendar), Apple's full color picker, or the menu's options with the current one checked. Dates and colors stay open until you tap away, and changes apply as you make them; picking a menu option closes it.

## Where the scenes stand

- **Music** follows color (Artists and Artist pages at the row level) and the remote.
- **Social** is a frosted app that follows the remote and uses one branded backdrop, `SocialBackdrop`. Its cards, the Profile's `IMTabs`, the Follow button, the + and Back are frosted, and everything on its sheets draws the tint.
- **Shop** is a frosted app on one branded backdrop, roasted coffee beans: everything on the beans is frosted — cards, Back, the +, buttons, chips and the held card — and everything on its sheets draws the tint. Its backdrop is lighter in light mode and darker in dark mode.
- **Photos** uses one backdrop at a time with frosted cards: the most recent photo behind the Library and Albums, and an album's first photo behind that album. Its backdrop is lighter in light mode and darker in dark mode.
- **Calendar** uses one backdrop at a time with frosted cards: the displayed month's weather picture behind the month view, and the current month's behind the Years view. Its backdrop is lighter in light mode and darker in dark mode.
- **Account** is a frosted app on one branded backdrop, a photo of books at the backdrop's default blur and washes: everything on the books is frosted, and everything on its sheets draws the tint. Its backdrop is lighter in light mode and darker in dark mode.
- **Every scene** is a frosted app: it sets the surface setting at its root, marks the current view and keeps each view's place.
- **Social's post menu** opens from a hold or its "More" button, since a hold on a text post is hard to discover.
- **Folding** under docked media exists only in the kitkat mockups.

## See also
- `DemoScenes.md` — the scene rules these patterns shape
- `Overlays.md` — the blur, the scrim and the overlay rules
- `DataDisplay.md` — the art backdrop and art text
