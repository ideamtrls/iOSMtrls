# Task 7 report

## Built
- PhotosLibrary: select-mode header (`HStack { IMPageHeader(selectionTitle); Spacer(); IMToolbarButton("checkmark","Done") }`); tiles already toggled in select mode; filter prunes the selection (Task 6).
- PhotosMenu: Library root `[Select, Library, Albums, Exit]`; batch rows `[Add to Album, Favorite(active)]` / `[Select All|Deselect All, Delete]` / nav. Greying: Select (nothing shown), Add to Album (no selection or no album), Favorite/Delete (no selection), Select All (nothing shown). Each matches its model guard (toggleFavorite/confirmDelete/presentAddToAlbum need a non-empty selection; toggleSelectAll needs select mode), so no guard failure is reachable from a tile.
- PhotosSheets: rebuilt `PhotosAlbumSheet(model:)` (ScrollView, bare VStack, plain Buttons, IMListRow with 44 pt cover, trailing tint checkmark hidden from VoiceOver + `.isSelected`, guarded by `!targets.isEmpty`). Scene presents with `.imSheet(isPresented:height:.content,title:"Add to Album")`.
- PhotosModel: `PhotosMenuState` + `menuState` frozen in `showingMenu.didSet` on open.

## Menu-fade finding
The simulator capture could not catch the fade (probe screenshot 22 shows the post-fade state). From code: `beginSelecting` and the batch actions change `menuContext`/selection in the same update that sets `showingMenu = false`, so the fading menu would have swapped rows (and flipped Favorite's glyph/disabled states). Fix: the menu draws a `menuState` snapshot captured when it opens (scene-side, model + PhotosMenu, no library change).

## Step 3 (screenshots in scratchpad/photos/task7/)
- Select 3: 03-three-selected.png: "3 Selected", three checks, Done chip. OK.
- Kyoto chip: 04-kyoto-chip.png: only the pine cones pick remains, "1 Selected" (Review Focus 2). OK.
- Batch menu 05; sheet 06 (Trips 2026 shows checkmark since it holds the pick); add to Coast and Water: 07 toast "Added to Coast and Water", count 9 -> 10.
- Second add: 08 sheet shows checkmarks on Trips and Coast and Water (10 photos), 09 toast "Already in Coast and Water", count stays 10. OK.
- Batch Favorite 3: 11 toast "Added 3 photos to Favorites". Favorites chip, Select All (14: "9 Selected"), menu 15 shows Deselect All and filled active Favorite, Favorite: 16 "No favorites" empty state, count line hidden, toast "Removed 9 photos from Favorites" (Review Focus 5). OK.
- Greyed tiles: 13 (nothing selected), 17 (Select greyed on empty Favorites). OK.
- Delete 2: 18 alert "Delete 2 photos?", 19 toast "2 photos deleted", "28 photos", grid shrank. OK.
- Select All / Deselect All: 20-21 (Select Photos, no checks after Deselect). OK.

## Checks
Demo build: 0 warnings, BUILD SUCCEEDED. Motion grep: no output.

## Files
Demo/Sources/Catalog/Scenes/Photos/{PhotosLibrary,PhotosMenu,PhotosModel,PhotosScene,PhotosSheets}.swift; Memory/DemoScenes.md (Photos section, scene rules).

## Self-review / concerns
- The Done chip (36 pt) makes the select header ~2 pt taller than the plain header, so content shifts 2 pt entering select mode. Not fixed (no library change); cosmetic.
- Dark mode not checked for the new surfaces. Appearance left on light.
- The sheet fallback cover for an empty album is a plain `Surface.page` square.
