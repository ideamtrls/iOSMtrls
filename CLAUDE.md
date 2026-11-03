# iOSMtrls

A SwiftUI design system for iOS — visual components (actions, inputs, selection, navigation,
layout, lists, feedback, overlays, data display) and the design tokens behind them. No app logic, no data. Targets
**iOS 26 / Swift 6.2 strict concurrency**, the package is **pre-release** (breaking
parameter reorders are allowed), and **every public symbol iOSMtrls adds carries the
`IM`/`im` prefix**.

<!-- memorymtrls:start -->

## Memory

This project's working context lives in `Memory/`, with one file per category of context. The table below maps task level concerns to the context file(s) that cover it.

**IMPORTANT: Before starting a task, scan this table. If any rows match the task, read the relevant memory files, and then start the task.** Read only the rows that match. Context window efficiency is gained by not reading irrelevant context; if nothing matches, proceed without reading any.

**IMPORTANT: Before finishing a task that changed how an area works, update that area's memory file.** Keep edits surgical and bump `updated`. Memory files describe the current state of the system — what *is*, never what *was*. Do not narrate the change ("previously", "no longer", "moved from…"); rewrite the affected text as if the current state had always been true. If the work created a new area with no matching file, tell the user rather than inventing a category.

| Memory file | Read this when… |
| ----------- | --------------- |
| `Memory/Conventions.md` | adding or changing ANY public API — naming, `public init` parameter order, the `IM`/`im` prefix rule, string-convenience content slots, choosing a style protocol vs a wrapper view, `Sendable`/strict-concurrency expectations, or the motion policy (`withAnimation`, Reduce Motion) and its enforcement doctrine |
| `Memory/Foundations.md` | touching design tokens, colors, spacing, radii, the two-layer shadow/elevation, hairlines, the inverted-layering look, `IMTheme`/`IMTokens` theming, or `IMPageHeader`/`IMSectionHeader` — anything under `Sources/Foundations/` |
| `Memory/Actions.md` | working on buttons & button styles, the FAB (`IMFloatingActionButton`, `.imFloatingActions`), icon/card/action-grid buttons, or the action-menu containers (`IMActionGrid`, `IMFormActions`, `IMCardActionRow`) — anything under `Sources/Actions/` |
| `Memory/Inputs.md` | working on text inputs (`IMTextField`, `IMSecureField`, `IMSearchField`, `IMTextEditor`, the UIKit text bridge), or the flat-row date/color pickers, toggles, sliders, and steppers and their shared `imPickerRow` recipe — `Sources/Inputs/` plus `TextFieldBridge`/`PickerRow` |
| `Memory/Selection.md` | working on choosing among options — segmented control, menu picker, chip groups, the month calendar, or selection marks/rings — anything under `Sources/Selection/` |
| `Memory/Navigation.md` | working on panels (`.imPanel`, `.imPanelChrome`), toolbars and `IMToolbarButton`, page indicators, or tabs — anything under `Sources/Navigation/` |
| `Memory/Layout.md` | working on the static frames — `.imCard()`, `IMSection`, the card disclosure style, or `IMDivider` — and nested-surface (`imSurfaceStyle`) behavior — anything under `Sources/Layout/` |
| `Memory/Lists.md` | working on list rows/cards, drag-to-reorder lists (`IMListRow`, `IMListCard`, the card-vs-row reorderable variants), swipeable rows with trailing actions, or the `LabeledContent` row style |
| `Memory/Feedback.md` | working on banners, toasts, the loading overlay, empty states, skeletons/shimmer, or the ProgressView styles (`imSpinner`, `imBar`) — anything under `Sources/Feedback/` |
| `Memory/Overlays.md` | working on sheets, alerts, the actions overlay, backdrop blur/paused backdrop, or any shared overlay rule — the scene-root attachment rule, `IMOverlayActivePreferenceKey`, drag-dismiss, `IMModalBackdrop`, Reduce Motion for presentations |
| `Memory/DataDisplay.md` | working on read-only display — avatars, tags, badges, timelines, remote images and the image pipeline — or card stacks and carousels (the gesture/paging math, `IndexClamp`, `HorizontalPanGesture`) and the shared collection contract |
| `Memory/Demo.md` | adding or porting a component page in the catalog app (the exact recipe), the sidebar/split-view browser, `CatalogCategory`/`ComponentEntry` registry, the `ComponentPage` scaffold (examples + code regions, playground, parameters, accessibility, related), stage layouts, the overlay demo host (`OverlayDemoLauncher`), inspection controls, debug launch arguments, or regenerating the Demo Xcode project (XcodeGen, `project.yml`, app icon) |
| `Memory/DemoScenes.md` | working on the demo's Account, Calendar, Photos, Music, Shop, or Social scenes — shared scene rules, FAB action grids, scene navigation/state, the Music scene's streamed jmsdnns.com catalog (anything under `Demo/Sources/Catalog/Scenes/`) |
| `Memory/Build.md` | building or running the package or Demo, XcodeGen, simulators, documentation policy, or setting up tests/CI |

<!-- memorymtrls:end -->
