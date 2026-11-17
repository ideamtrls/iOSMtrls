---
scope: The framework's opinions on composing a screen or an app from its parts — the two layers and the one surface setting, color under cards, readable text over art, the remote as main navigation, folding, press and hold and the picker spotlight, and where the Demo scenes stand. Recipes over existing components, not new widgets.
globs: [Sources/DataDisplay/ArtBackdrop.swift, Sources/Actions/FloatingActionButton.swift, Sources/Overlays/ActionsOverlay.swift, Sources/Inputs/DatePicker.swift]
keywords: [pattern, patterns, opinion, taste, composition, compose a screen, build an app, two layers, backdrop layer, surface layer, surface setting, surfaceFill, solid app, frosted app, the tint, Reduce Transparency, sheets, color under cards, row-level color, imArtRows, imArtBackdrop, branded backdrop, blurred background, empty state, readable text over art, art tone, art follows the mode, light mode, dark mode, status bar, remote, TV remote, main navigation, tab bar, imFloatingActions, IMActionGrid, imKeepsPlace, shortcut, folding, disclosure, docked media, press and hold, imHoldable, imSpotlight, peek, preview card, picker spotlight, date and time overlay, where the scenes stand]
updated: 2026-11-16
---

# Patterns

How iOSMtrls wants a screen put together. A pattern is an opinion over existing parts: when you build an app, follow these before inventing a layout. The Showcase scenes are the reference (Where the scenes stand, below).

## Where things live

- The surface setting: `IMTokens.surfaceFill` (`Sources/Foundations/Tokens.swift`) and `IMSurfaceFill` (`Sources/Foundations/SurfaceFill.swift`), set with `.imTokens { $0.surfaceFill = .frosted }`; the frosted colors are `IMTheme.Frosted` (`Sources/Foundations/Theme.swift`).
- Color and art: `imArtBackdrop(…)`, `imArtRow(…)`, `imArtRows(…)` and `imArtText()` in `Sources/DataDisplay/ArtBackdrop.swift`; `IMArtTone` in `Sources/Foundations/ContentBackground.swift`; `imStatusBar(_:)` and `imStatusBarTone(_:)` in `Sources/Foundations/StatusBar.swift`.
- The remote: `.imFloatingActions(isPresented:offset:…)` and `.imFloatingActionsClearance()` in `Sources/Actions/FloatingActionButton.swift`; `IMActionGrid` and `IMActionGridRow` in `Sources/Actions/ActionGrid.swift`; `IMActionGridButton(…, active:)` in `Sources/Actions/ActionGridButton.swift`; `.imActionsOverlay` in `Sources/Overlays/ActionsOverlay.swift`; `.imKeepsPlace(isShowing:)` in `Sources/Navigation/KeepsPlace.swift`; `imInstantSwitch` in `Sources/Foundations/Motion.swift`.
- Folding: `.disclosureGroupStyle(.imCard)` (`IMCardDisclosureGroupStyle`) in `Sources/Layout/Disclosure.swift`.
- Press and hold and the pickers: `.imSpotlight(item:title:content:actions:)`, `.imHoldable(_:)` and `.imPickerSpotlight(isPresented:title:content:)` in `Sources/Overlays/Spotlight.swift`; the picker rows `.datePickerStyle(.imRow)` with `.imDatePickerTitle(_:)` (`Sources/Inputs/DatePicker.swift`), `IMColorPicker` (`Sources/Inputs/ColorPicker.swift`), `IMMenuPicker` and `IMPickerOptions` (`Sources/Selection/MenuPicker.swift`).
- The scenes, under `Demo/Sources/Catalog/Scenes/`: each root sets the setting in `<Name>/<Name>Scene.swift`; the backdrops are `SocialBackdrop` (`Social/SocialPostViews.swift`), `shopBackdrop()` (`Shop/ShopViews.swift`), `photosBackdrop(photo:)` (`Photos/PhotosLibrary.swift`), `calendarBackdrop(month:)` (`Calendar/CalendarViews.swift`) and `accountBackdrop()` (`Account/AccountScene.swift`).

## Surfaces: two layers, one setting

A screen has two layers.

- **The backdrop layer** is what the screen stands on: the page color, a branded gradient, an art backdrop, and the blurred screen under the remote and the spotlight. The setting never changes it, and Reduce Transparency leaves its blur.
- **The surface layer** is everything on it: cards, sections, sheets, buttons, tabs, chips, tags, the segmented control, the + and the held item. The app's one surface setting, `IMTokens.surfaceFill`, decides how they fill, sheets and the + aside (below). Set it once, at the scene root, as the root's outermost modifier (`.imTokens { $0.surfaceFill = .frosted }`), so its sheets and overlays read it too.

| Setting | A surface on the backdrop | A piece sitting on frost (a field, row, button or chip in a frosted card or on a sheet) |
|---|---|---|
| `.solid` (the library default) | opaque `Surface.primary` | solid |
| `.frosted` | frosted: blur under a translucent fill, a light edge | the tint (`IMTheme.Frosted.embeddedFill`): the solid color made translucent, no blur, the same edge |

- **One look per app.** Cards, tabs, buttons, Back and a held item's preview are all solid or all frosted, never mixed. The + is the exception: it is always solid, in either setting, like the remote's tiles it opens, so the button to the app's main navigation is always easy to see.
- **Every sheet is frosted, in either setting.** The setting doesn't change it, so `.imSheet` takes no surface. What it holds sits on its frost and follows the setting: solid in a solid app, tinted in a frosted one.
- **Buttons on an overlay are always solid**, in either setting: the remote's tiles and the spotlight's tiles under a held item are never transparent, so nothing of the blurred screen shows through them.
- **The spotlight's card stands on the blurred screen**, the backdrop layer, so in a frosted app it is frosted, never tinted, even opened from a sheet.
- **Secondary text on frost and the tint needs no caller code**: `IMTheme.Text.secondary` resolves to `IMTheme.Frosted.secondaryText` there. An app's own accent-colored text and glyphs on frost use `IMTheme.Frosted.tint`, because the stock accent fails contrast there; the library's own controls take it by themselves. (`Frosted.tint` is a text color; "the tint" is the fill, `embeddedFill`.)
- **Chips with a background follow the setting** like any surface: a quiet wash in a solid app, frosted on the backdrop and tinted on frost in a frosted one, with a selected chip's accent drawn over that.
- **Reduce Transparency turns every surface solid**, sheets included; the chip, tag and segmented-track washes stay light washes with no blur (`Foundations.md`).

## Color under cards

Any view with cards sits on heavily blurred pictures relevant to the app. The pictures supply the color variation.

- **Color lives at the row level.** Each row has its own picture behind it (`imArtRow` inside `imArtRows()`), and that picture scrolls with the row. Nothing behind the page swaps as you scroll.
- **Colors blur into each other.** There is never a visible line between two rows' colors, so the pictures are laid out as one layer and blurred together.
- **It needs rows.** A screen built as a grid has no rows to carry color and doesn't use this pattern.
- **Rows go inside a card** on these views. Full-width flat rows would cut the color into strips.
- **An app can use one branded backdrop instead.** Social puts the same gradient behind every screen, so it always looks like itself. Its surfaces follow the surface setting like any other.
- **A picture as a whole app's background** goes through `.imArtBackdrop`, like any art: washed toward the mode, with adjustable blur and washes. The default heavy blur makes a picture read as its colors; lower it when the subject itself should read (Shop's beans).
- **Views with no pictures of their own still get color.** Decoration is not a substitute: use real pictures, never drawn shapes.
- **Empty states sit on the page's own background**, never on a card: the icon, title, description and actions lie on the raw app background (the page color or the app's backdrop), and only their buttons float.
- **Controls under a carousel or card stack get no card.** Its page indicator lies on the page (catalog Carousel, Shop's featured carousel), and any buttons are flat (`elevation: .none`), set a little apart from the deck, so nothing pulls focus from the swipe. The catalog Card Stack carries no controls at all: the deck alone, swiped.

## Readable text over art

Art follows the mode, and text reads against the art.

- **The UI follows the system's mode entirely.** Cards, buttons, tiles, sheets, the spotlight, controls and the status bar are all light in light mode and all dark in dark mode. Nothing forces part of a screen into the other mode.
- **Art follows the mode too.** The art backdrop and art rows wash every picture toward the mode — white in light mode, black in dark mode — so a screen over art is light in light mode and dark in dark mode whatever the picture, a white or black cover included, and keeps the picture's color as a pastel or a deep shade.
- **Text on art takes the art's tone.** Text lying directly on art, not on a card, frost or the tint, uses `.imArtText()` (near-black on light art, white on dark art, each with a shadow in the other tone) and `IMTheme.Text.secondary`, which resolves a secondary that holds on art. At the default washes that holds over any picture, where two rows' colors blend included (the measured ratios are in `DataDisplay.md`).
- **A sharp picture or a lighter wash is the app's to check.** Below the default washes the art doesn't guarantee its text: pass the `tone:` the picture actually has, check the text, and check any frost over it. Everything on that art follows the tone it is given.
- **Everything on art reads it with no caller code.** Section headers and footers, page headers, empty states, the ghost button (a destructive one in a red that holds on art), the art panel's bar and strip, and the spotlight's title follow the art's tone; the spotlight washes the blurred screen toward the mode so its title holds over any art.
- **Text on cards follows the mode**: the system's labels on a solid card, the frosted colors on frost and the tint.
- **The status bar follows what's under it.** `.imStatusBar()` at a scene root follows the tone the art at the top reports, else the mode; a sharp picture under the bar declares its tone with `.imStatusBarTone(_:)`. No scene forces light icons.
- **No art means the page color.** No rows, no picture yet, a page between pictures: the mode's page color (`IMTheme.Surface.page`) exactly, never a fixed dark color. A row's band keeps its last picture until its new one is ready (`imArtRow(url:)`).

## The remote

The action overlay (`.imFloatingActions` at the scene root, filled with an `IMActionGrid`) IS the app's main navigation, like a TV remote with big buttons for the views and actions the app needs. The + opens it, the same on every screen. An app has as many views as it needs, not as many as fit on a tab bar.

- Every view stays mounted (`.imKeepsPlace(isShowing:)`, switched inside `imInstantSwitch`) with its own navigation path.
- It sits on top and goes away. Opening and closing it changes nothing underneath.
- A view tile switches to that view and closes the remote. A view you leave stays as you left it, page and scroll position included, for when you come back.
- Views and actions share the remote, and the current view's tile is ringed (`active:`).
- It can hold live controls that work without closing it, in the same place they sit on the page (Music's transport).
- The same buttons stay in the same places wherever you are. Rows hold 2, 3 or 4 tiles.
- A page may carry a shortcut to a view (Social's bell, Shop's bag) as long as the remote reaches that view too, and the shortcut pushes the view as a panel whose Back returns to where it was pressed; the remote's tile swaps the root instead.

## Folding

Secondary content folds into single rows that open in place, so you never leave what you were looking at: a `DisclosureGroup` in `.disclosureGroupStyle(.imCard)`. Any page can use it. Under docked media — a video or player held at the top of the page — folding is how the page shows more while the media stays in view.

## Press and hold

The remote for one specific thing. Holding an item blurs the screen and shows a preview card of it with a row of tiles of things to do with it (2 to 4; the scenes use 2 or 3), low on the screen where the remote's tiles sit.

- **The library owns it:** `.imHoldable(_:)` on the item is the hold and its haptic, `.imSpotlight(item:content:actions:)` at the scene root the presentation and the one definition of each item's tiles (`Overlays.md`). The held item is a surface on the blurred screen: frosted in a frosted app, solid in a solid one and under Reduce Transparency, whatever it was on the screen. Its tiles below are always solid.
- A tap still does the item's main thing, and a vertical drag that starts on it still scrolls.
- The hold gives a light haptic. VoiceOver users get the same tiles directly on the item, as its custom actions in tile order, with no app code.
- Nothing underneath changes unless you pick a tile.
- A visible button opens it only where people wouldn't otherwise find it.

**Every picker works the same way** — the same spotlight, opened by a tap instead of a hold, titled, because a field needs naming where a held item doesn't, and with no tiles. Tapping a date, a color or a menu row blurs the whole screen and shows the field's name as a header above its widget: the system calendar (with its time row when the field holds a time too; the wheel for a time alone), the system's full color picker, or the menu's options with the current one checked (a menu picker with a custom label goes untitled). Dates and colors stay open until you tap away, and changes apply as you make them; picking a menu option closes it. Any other control that picks among options — a playback speed, a sleep timer — opens the same spotlight with `.imPickerSpotlight(isPresented:title:content:)` over `IMPickerOptions`. A picker spotlight presents above everything, so it works from inside a sheet or the remote.

## Where the scenes stand

- **Every scene is a frosted app** that follows the remote: it sets the surface setting at its root, marks the current view and keeps each view's place (`DemoScenes.md`). Music keeps its Artists stack mounted under the Player by hand rather than through `.imKeepsPlace`.
- **Music** follows color at the row level (Artists, the Artist page and the Queue sheet's rows); the Album page and the Player stand on the cover as one art backdrop. Its remote holds the live transport.
- **Social** uses one branded backdrop, `SocialBackdrop`, a gradient. Its cards, the Profile's `IMTabs` and Back are frosted; the Follow button, inside the profile card, and everything on its sheets draw the tint.
- **Shop** stands on one branded backdrop, roasted coffee beans through `.imArtBackdrop` at a low blur and light washes, so the beans read as beans while the tone stays the mode's. Everything on the beans but the + is frosted — cards, Back, buttons, chips and the held card — and everything on its sheets draws the tint.
- **Photos** is a grid app, so it uses one backdrop at a time with frosted cards: the most recent photo behind the Library and Albums, an album's first photo behind that album, and the detail over a blurred copy of the photo it shows (`.imPausedBackdrop`).
- **Calendar** uses one backdrop at a time with frosted cards: the displayed month's weather picture behind the month view, and the current month's behind the Years view.
- **Account** stands on one branded backdrop, a photo of books at the backdrop's default blur and washes, so its many headers, footers and ghost links keep the text-on-art guarantees. Everything on the books but the + is frosted, and everything on its sheets draws the tint.
- **Press and hold** opens Music's queue menu (an artist, album or track), Shop's quick add, Social's post menu and Calendar's day peek. Photos and Account have none. Social's post menu also opens from the card's "More" button, since a hold on a text post is hard to discover.
- **Folding** folds Shop's brewing guide on the product panel and each answer in Account's Help sheet. No scene docks media over folded rows.

## See also
- `DemoScenes.md` — the scene rules these patterns shape
- `Overlays.md` — the blur, the spotlight, the sheet and the overlay rules
- `DataDisplay.md` — the art backdrop, art rows and art text
