# iOSMtrls

A SwiftUI design system for iOS — visual components (actions, inputs, selection, navigation,
layout, lists, feedback, overlays, data display) and the design tokens behind them. No app logic, no data. Targets
**iOS 26 / Swift 6.2 strict concurrency**, the package is **pre-release** (breaking
parameter reorders are allowed), and **every public symbol iOSMtrls adds carries the
`IM`/`im` prefix**.

**Latest iOS only.** iOS 26 is the floor and is never lowered. No `#available` or
`@available` checks, no fallbacks or back-deployment for older releases; use the newest
SwiftUI and UIKit APIs the floor allows.

**Standalone.** iOSMtrls is complete in itself and knows of no other library. Its code, docs,
digests, tests and commit messages never name, compare with or follow another implementation;
every decision is argued from iOS and this library's own patterns.

<!-- digestmtrls:start -->

## Digest

This project's working context lives in `Digest/`, with one file per category of context. The table below maps task level concerns to the context file(s) that cover it.

**IMPORTANT: Before starting a task, scan this table. If any rows match the task, read the relevant digest files, and then start the task. If you're unsure about a row, read only the first 6 lines of its file, the frontmatter, and decide from those.** Read only the rows that match. Context window efficiency is gained by not reading irrelevant context; if nothing matches, proceed without reading any.

**IMPORTANT: Before finishing a task that changed how an area works or where its code lives, update that area's digest file.** Keep edits surgical and bump `updated`. Digest files describe the current state of the system — what *is*, never what *was*. Do not narrate the change ("previously", "no longer", "moved from…"); rewrite the affected text as if the current state had always been true. If the work created a new area with no matching file, tell the user rather than inventing a category.

| Digest file | Read this when… |
| ----------- | --------------- |
| `Digest/Conventions.md` | adding or changing ANY public API — naming, the `IM`/`im` prefix, init parameter order, string-convenience slots, `nonisolated` inits and `Sendable` action payloads, style protocol vs wrapper view, visual-only primitives, the enforcement ladder, 44 pt hit areas, the Large Content Viewer, UIKit bridges, or the motion policy |
| `Digest/Patterns.md` | composing a screen or building an app or scene — the framework's opinions: the two layers and the one surface setting, color under cards, readable text over art, the remote as main navigation, folding, press and hold and the picker spotlight, and where the Demo scenes stand |
| `Digest/Foundations.md` | touching tokens (`IMTheme`/`IMTokens`, colors, spacing, radii, typography roles), the surface look (elevation, hairlines, the surface setting — solid, frosted or tinted — and `IMSurfaceStyle` nesting), the two blurs (`IMBlur`: `frost` and `mist`), what text sits on (`IMContentBackground`, `IMTextStyle`), `IMSemantic`, the motion primitives and Reduce Motion resolvers, the status bar and `.imStatusBarEdge`, or the page and section headers — anything under `Sources/Foundations/` |
| `Digest/Actions.md` | working on button styles, the FAB and its scene hub (`.imFloatingActions`), icon/card/action-grid buttons, or the containers that lay buttons out (`IMActionGrid`, `IMFormActions`, `IMButtonPair`, `IMCardActionRow`) — anything under `Sources/Actions/` |
| `Digest/Inputs.md` | working on text inputs (the UIKit text bridge, `.imFocused`, `IMFieldLabel`), or the flat-row date/color pickers, toggles, sliders, and steppers and their shared `imPickerRow` recipe — `Sources/Inputs/` |
| `Digest/Selection.md` | working on choosing among options — the segmented control, the menu picker and its option rows, chip groups and `IMFlowLayout`, the month calendar, the selection mark, or how the segmented control and chips follow the surface setting — anything under `Sources/Selection/` |
| `Digest/Navigation.md` | working on panel pushes and their swipe back (`.imPanel`, `.imPanelChrome`, `.imArtPanelChrome`), toolbars and the round chip, page indicators, in-page tabs, or root views that keep their place (`.imKeepsPlace`) — anything under `Sources/Navigation/` |
| `Digest/Layout.md` | working on `.imCard()`, the `.imRowPadding()` row recipe, `IMSection`, the card disclosure, `IMDivider`, how they follow the surface setting, nested surfaces (`imSurfaceStyle`), or row stacking at accessibility text sizes — anything under `Sources/Layout/` |
| `Digest/Lists.md` | working on list rows and cards, the card-vs-row reorderable lists (and the row list's scrolling page form), swipeable rows, a row's VoiceOver custom actions, or the `LabeledContent` row style — anything under `Sources/Lists/` |
| `Digest/Feedback.md` | working on banners, toasts, the blocking loading overlay, empty states, skeletons/shimmer, or the spinner and bar ProgressView styles — anything under `Sources/Feedback/` |
| `Digest/Overlays.md` | working on sheets, alerts, the actions overlay, the spotlight and press and hold (`.imSpotlight`, `.imHoldable`, the picker spotlight), backdrop blur or the paused backdrop, or any shared overlay rule — scene-root attachment, `IMOverlayActivePreferenceKey`, drag-dismiss, `IMModalBackdrop`, leaving in the tree, Reduce Motion for presentations |
| `Digest/DataDisplay.md` | working on avatars, tags, badges, timelines, remote images and the image pipeline, art thumbnails and art cards, or the art backdrop, art rows and art text |
| `Digest/Collections.md` | working on card stacks or carousels, their gesture/paging math, `imClampIndex`, `IMHorizontalPanGesture`, or the collection contract they share with chips, tabs and page dots |
| `Digest/Demo.md` | adding a component page to the catalog (the exact recipe), or working on the split-view browser, the registry, the `ComponentPage` scaffold, stage layouts, frosted-over-art variants, the overlay demo host (`CatalogOverlay`), sample photos, inspection controls, debug launch arguments, or the app icon |
| `Digest/DemoScenes.md` | working on any of the demo's six scenes — the rules they share (cover and stacks, panels on the scene's backdrop, the frosted setting, scene-root overlays, the FAB hub and Exit tile, titles and casing, the discard guard, row stacks); read it alongside that scene's file |
| `Digest/SceneSocial.md` | working on the Social scene — feed and post menu, post detail, alerts, profiles, compose, search |
| `Digest/SceneMusic.md` | working on the Music scene — streamed catalog, embedded covers, Artist and Album pages, Player and controls card, queue and its sheet and menu |
| `Digest/ScenePhotos.md` | working on the Photos scene — library and filters, select mode, albums and album panels, detail carousel, Info and Add to Album sheets |
| `Digest/SceneCalendar.md` | working on the Calendar scene — events and repeats, agenda and now marker, day peek, event form, months view and month pictures |
| `Digest/SceneShop.md` | working on the Shop scene — catalog and search, quick add, bag, checkout, order tracking |
| `Digest/SceneAccount.md` | working on the Account scene — onboarding, sign-in, two-factor, profile setup, profile and settings, and its Help, Reset Password and Edit Profile sheets |
| `Digest/Build.md` | building or running the package or Demo, XcodeGen and `project.yml`, schemes and simulator destinations, the motion-policy grep, or the DocC catalog, its symbol links and the README |
| `Digest/Testing.md` | writing or running tests — the unit suite and the Demo UI tests, the shared test pins and fixtures, the hostless window, layout, pixel and contrast probes, and setting Reduce Transparency or reading accessibility in a test |

<!-- digestmtrls:end -->
