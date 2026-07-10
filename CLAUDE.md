# iOSMtrls

A SwiftUI design system for iOS — visual components (surfaces, controls, content,
collections) and the design tokens behind them. No app logic, no data. Targets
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
| `Memory/Foundations.md` | touching design tokens, colors, spacing, radii, the two-layer shadow/elevation, hairlines, the inverted-layering look, or `IMTheme`/`IMTokens` theming — anything under `Sources/Tokens/` |
| `Memory/Surfaces.md` | working on cards, panels, sections, toolbars, or disclosures (Frames) and on overlays — sheets, banners, toasts, alerts, action/loading overlays, backdrop blur — plus the scene-root attachment rule |
| `Memory/Controls.md` | working on buttons & button styles, the FAB, icon/card buttons, text inputs (and the UIKit text bridge), or pickers/sliders/steppers/toggles |
| `Memory/Lists.md` | working on list rows/cards, drag-to-reorder lists (`IMListRow`, `IMListCard`, the card-vs-row reorderable variants), or swipeable rows with trailing actions |
| `Memory/Content.md` | working on read-only display — avatars, tags, badges, dividers, timelines, calendars, page/section headers, empty states, skeletons, selection marks, remote images, or the ProgressView/LabeledContent styles |
| `Memory/Collections.md` | working on card stacks, carousels, chip groups, page indicators, or tabs — the gesture/paging/flow-layout math |
| `Memory/Demo.md` | adding a component to the catalog app, editing Pages, `ComponentEntry`/registry plumbing, the ComponentPage scaffold or catalog helpers, or regenerating the Demo Xcode project (XcodeGen, `project.yml`, app icon) |
| `Memory/DemoScenes.md` | working on the demo's Auth, Calendar, Gallery, Music/NowPlaying, or Social scenes — shared scene rules, FAB action grids, scene navigation/state, bundled `Resources/Audio` (anything under `Demo/Sources/Catalog/Scenes/`) |
| `Memory/Build.md` | building or running the package or Demo, XcodeGen, simulators, documentation policy, or setting up tests/CI |

<!-- memorymtrls:end -->
