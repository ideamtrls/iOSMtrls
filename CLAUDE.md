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
| `Digest/Conventions.md` | adding or changing ANY public API — naming, the `IM`/`im` prefix, init parameter order, string-convenience slots, style protocol vs wrapper view, `Sendable`/`nonisolated`, flat-widget rules, 44 pt hit areas, UIKit bridges, or the motion policy |
| `Digest/Patterns.md` | composing screens or building an app or scene — the framework's opinions: color under cards, the remote as main navigation, folding, press and hold |
| `Digest/Foundations.md` | touching tokens, colors, spacing, radii, typography, elevation, hairlines, the surface setting (`surfaceFill`, solid or frosted), the frosted fill and the tint, `IMTheme`/`IMTokens`, `IMSemantic`, the Reduce Motion resolvers, `.imStatusBarEdge`, or the page and section headers — anything under `Sources/Foundations/` |
| `Digest/Actions.md` | working on buttons & button styles, the FAB (`.imFloatingActions`), icon/card/action-grid buttons, or `IMActionGrid`/`IMFormActions`/`IMCardActionRow` — anything under `Sources/Actions/` |
| `Digest/Inputs.md` | working on text inputs, the UIKit text bridge, `.imFocused`, or the flat-row date/color pickers, toggles, sliders, and steppers and their `imPickerRow` recipe — `Sources/Inputs/` |
| `Digest/Selection.md` | working on choosing among options — segmented control, menu picker, chip groups and `IMFlowLayout`, how the segmented control and chips follow the surface setting, the month calendar, or selection marks — anything under `Sources/Selection/` |
| `Digest/Navigation.md` | working on panels (`.imPanel`, `.imPanelChrome`, `.imArtPanelChrome`), toolbars, page indicators, or tabs — anything under `Sources/Navigation/` |
| `Digest/Layout.md` | working on `.imCard()`, the `.imRowPadding()` row recipe, `IMSection`, the card disclosure, `IMDivider`, nested surfaces (`imSurfaceStyle`), or row stacking at accessibility text sizes — anything under `Sources/Layout/` |
| `Digest/Lists.md` | working on list rows/cards, the card-vs-row reorderable lists, swipeable rows, or the `LabeledContent` row style — anything under `Sources/Lists/` |
| `Digest/Feedback.md` | working on banners, toasts, the loading overlay, empty states, skeletons/shimmer, or the ProgressView styles — anything under `Sources/Feedback/` |
| `Digest/Overlays.md` | working on sheets, alerts, the actions overlay, backdrop blur/paused backdrop, or any shared overlay rule — scene-root attachment, `IMOverlayActivePreferenceKey`, drag-dismiss, `IMModalBackdrop`, Reduce Motion for presentations |
| `Digest/DataDisplay.md` | working on avatars, tags, badges, timelines, remote images and the image pipeline, or the art backdrop and art text |
| `Digest/Collections.md` | working on card stacks or carousels, their gesture/paging math, `imClampIndex`, `IMHorizontalPanGesture`, or the shared collection contract |
| `Digest/Demo.md` | adding a component page to the catalog (the exact recipe), or working on the split-view browser, the registry, the `ComponentPage` scaffold, stage layouts, `OverlayDemoLauncher`, inspection controls, debug launch arguments, or the app icon |
| `Digest/DemoScenes.md` | working on any of the demo's six scenes — the rules they share; read it alongside that scene's file |
| `Digest/SceneSocial.md` | working on the Social scene — feed, Catch up deck, alerts, profiles, compose, search |
| `Digest/SceneMusic.md` | working on the Music scene — streamed catalog, playback, covers, queue, Player, art backdrops |
| `Digest/ScenePhotos.md` | working on the Photos scene — library, filters, select mode, albums, detail, Info sheet |
| `Digest/SceneCalendar.md` | working on the Calendar scene — events and repeats, agenda, day peek, event form, months view |
| `Digest/SceneShop.md` | working on the Shop scene — catalog, quick add, bag, checkout, order tracking |
| `Digest/SceneAccount.md` | working on the Account scene — onboarding, sign-in, two-factor, profile, settings |
| `Digest/Build.md` | building or running the package or Demo, XcodeGen and `project.yml`, simulators, the motion-policy grep, or the DocC catalog and README |
| `Digest/Testing.md` | writing or running tests, the hostless window, the shared test pins, layout probes, or the Demo UI tests |
| `Digest/Notes.md` | writing a plan, spec, or scratch notes (these go in `.notes/`, which is gitignored) |

<!-- digestmtrls:end -->
