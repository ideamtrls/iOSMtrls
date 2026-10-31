---
scope: List rows/cards and the two reorderable list variants (card vs row).
globs:
  - Sources/Lists/**
keywords: [LabeledContent, imRow, IMListCard, IMListRow, IMReorderableCardList, IMReorderableRowList, IMSwipeableRow, IMSwipeAction, isOpen, reorder, onMove, UICollectionView, diffable, selection ring, selectionRingWidth, strokeBorder, height pinning, swipe, trailing actions, swipeActions, rubber-band, overdragResistance, accessibilityActions, rotor, contextMenu, editMode, Sendable, MainActor closure, static list stacking, IMHorizontalPanGesture, nested ScrollView]
updated: 2026-10-30
---

# Lists

`Sources/Lists/` holds the list family. Five list types: two visual-only shape primitives (`IMListRow` flat, `IMListCard` card), their two matching reorderable containers (`IMReorderableRowList`, `IMReorderableCardList`), and a swipe-actions wrapper (`IMSwipeableRow`, below) that reveals trailing action buttons behind any row. There is **no static list container** — stack rows with a plain `VStack(spacing: 0)` + `ForEach`; `IMListRow` paints its own `Surface.primary` fill so no shared background is needed. The folder also holds the `LabeledContent` row style (`LabeledContent.swift`, below).

## IMListRow — visual only, height-pinned, ring-as-strokeBorder
`IMListRow<Leading, Trailing, Content>` is a full-bleed row: `Surface.primary` fill, no corners, no shadow, meant to sit flush against neighbors. HStack of `leading() / text-column / Spacer / trailing() / optional chevron`, padded with `tokens.listRowInsets` (composition in `Foundations.md`).

- **Visual only on purpose.** No `.onTapGesture` here — taps stay at the *list* level so callers keep `List`'s `.swipeActions` / `.contextMenu` / `.onTapGesture` plumbing intact.
- **Height-pinning trick.** The text column is a `ZStack(alignment: .leading)` containing a `.hidden()` two-line placeholder (`Text(" ").font(.headline)` over `Text(" ").font(.caption)`, spaced 2pt) with the real `content()` overlaid. This pins every row to a two-line height so subtitle-less (single-line) rows don't shrink; short content centers vertically. `titleSubtitleSpacing` is a hardcoded `2` (deliberately tighter than `spacing.xs` so title+subtitle read as one block).
- **Selection ring as `strokeBorder`, not `.stroke`.** When `isSelected`, an overlay draws `Rectangle().strokeBorder(IMTheme.selectionRing, lineWidth: IMTheme.selectionRingWidth)`. `strokeBorder` keeps the *entire* stroke inside the row bounds so selecting doesn't visually grow the row; a plain `.stroke` centers on the path, pushing half the line outside (and getting clipped/thinned by adjacent rows). Ring color and width are the `selectionRing` / `selectionRingWidth` (= `hairlineWidth * 3`, 1.5pt) signature tokens (`Foundations.md`).
- **`showsChevron`** renders a trailing `chevron.right` (`.caption.weight(.semibold)`, `Icon.muted`) that sits to the *right* of `trailing()`, so a row can pair a status tag with the drill-down glyph.
- **Generic slots + string conveniences.** Designated init takes `leading`/`trailing`/`content` ViewBuilders. There's a full matrix of `where Leading/Trailing == EmptyView` extensions plus `title:subtitle:` string inits (which fill `content` with the standard headline/caption VStack as `AnyView`).

## IMListCard
**`IMListCard<Content>`** — a *card*-shaped row (sibling to the flat `IMListRow`): wraps caller content in `.imCard(padding:)` chrome (`Surface.primary` + rounded corners + elevation) with a greedy width (`.frame(maxWidth: .infinity, alignment: .leading)`). Inner layout is `VStack(alignment: .leading, spacing: tokens.spacing.sm)`. `padding` defaults to `tokens.blockInsets` (uniform `lg`) when `nil`. Also pure-visual: taps stay at the caller layer so the same card works in `IMReorderableCardList`, a SwiftUI `List`, or a plain `VStack`.

So: `IMListRow` = flat full-bleed row, height-pinned, its own surface; stack with `VStack(spacing: 0)` (interleave `IMDivider` for separators). `IMListCard` = floating card with `.imCard` chrome; stack with `VStack(spacing: tokens.spacing.md)`.

## The TWO reorderable variants
Reorder is delegated to native UIKit/SwiftUI machinery in two distinct wrappers — **no custom reorder gesture stack**: the reorderable wrappers contain no `LongPressGesture`, `DragGesture`, `PreferenceKey`, `GeometryReader`, or manual lift/scale/dim code. (The one hand-rolled gesture in `Sources/Lists/` is `IMSwipeableRow`'s horizontal drag, below.) The two wrappers differ in their backing engine (a UIKit collection view vs a SwiftUI `List`), below.

Both take `items: Binding<[Item]>` (committed reorders write back) and `id: KeyPath<Item, ID>` (must be stable across reorders).

### `IMReorderableCardList` — for card content (`IMListCard`)
A `UIViewRepresentable` over a `UICollectionView` (compositional list layout, `.plain`, clear background, no separators), so reorder is UIKit-smooth and cards stay put — the lift sits over the card itself; cards do NOT shift horizontally to make room for edit chrome.

- **Backed by `UICollectionViewDiffableDataSource<Int, ID>`** keyed on the `ID` (the snapshot's identity is the id, not the item). Cells host SwiftUI via `UIHostingConfiguration { CellView(id:, model:) }` with `.margins(.horizontal, tokens.spacing.lg)` / `.margins(.vertical, tokens.spacing.xs)` and a clear background config. `CellView` is a tiny root that resolves its item by id from the coordinator's `@Observable` `CellModel` (`itemsByID: [ID: Item]` built first-wins on duplicate ids, plus the `content` closure) and renders `content(item)`.
- **Write-back path:** `reorderingHandlers.canReorderItem = { _ in true }`; `didReorder` reads `transaction.finalSnapshot.itemIdentifiers`, maps them through `itemsByID` (O(n)), then sets both the coordinator's `ids` and `itemsBinding.wrappedValue`. (No `.move(fromOffsets:toOffset:)` here — that's the *row* variant; the card variant reorders the diffable snapshot.) Drag/drop delegate methods exist mainly to let UIKit's pipeline accept the gesture: drag returns a single `UIDragItem` (empty `NSItemProvider`, `localObject = id`, in-list only); drop always proposes `.move` with `.insertAtDestinationIndexPath`; `performDropWith` is intentionally empty.
- **Coordinator owns a synchronous copy** of the ordered `ids`, the `CellModel`, and tokens. `update(...)` always assigns `model.itemsByID` / `model.content` — field edits (e.g. `task.done.toggle()`, including on surviving items of an add/remove) reach visible cells through observation, with no per-update reconfigure. Different ids → `applySnapshot(animated: true)` (animates add/remove/reorder). `ID` must be `Hashable & Sendable`.
- **Tokens are hand-carried** into UIKit-land: `coordinator.tokens = context.environment.imTokens`, refreshed every `updateUIView`, because the SwiftUI environment (and thus `.imTokens(_:)` overrides) doesn't flow implicitly into hosted cells. The margins sit on the hosting configuration, so a changed token set (`IMTokens` is `Equatable`) reconfigures every item.

### `IMReorderableRowList` — for row content (`IMListRow` & friends)
Pure SwiftUI: a `List { ForEach(items, id:).onMove { ... } }`. Native iOS edit-mode behavior, so rows *do* shift horizontally and show the standard trailing drag handle in edit mode (the accepted native pattern for row content).

- **Write-back:** `.onMove { from, to in items.move(fromOffsets: from, toOffset: to) }` — the binding mutates directly via `.move(fromOffsets:toOffset:)`. This is the *row* variant's path; the card variant reorders a diffable snapshot instead.
- Each row gets `.listRowBackground(Color.clear)`, `.listRowSeparator(.hidden)`, `.listRowInsets(rowInsets)`. List is `.listStyle(.plain)` + `.scrollContentBackground(.hidden)`.
- **`editMode:` binding is optional.** Pass one to drive edit state from an external Edit/Done button; omit it and edit state stays internal (`@State internalEditMode`), where reorder works via long-press anywhere on a row with no visible handles. Wired via `.environment(\.editMode, externalEditMode ?? $internalEditMode)`.
- **`rowInsets` defaults to `EdgeInsets()` (zero)** so full-bleed `IMListRow`s touch the list edges; pass insets to float card-shaped content instead.

**Pairing:** `IMReorderableCardList` ↔ `IMListCard` / arbitrary `.imCard` content (its doc comment + preview use `IMListCard`). `IMReorderableRowList` ↔ `IMListRow` — its doc comment warns NOT to put `IMListCard` in it (rows shift horizontally in edit mode, which looks wrong on cards).

## IMSwipeableRow + IMSwipeAction (`SwipeableRow.swift`)

Trailing swipe actions for stacked rows — the design system's rows live in plain `VStack`s, not `List`, so native `.swipeActions` is unavailable; this wrapper supplies the equivalent.

- **`IMSwipeAction`** — the action descriptor: `init(_ title:, systemImage:, role: Role = .normal, tint: Color? = nil, action:)` (unlabeled title first, closure last, per `Conventions.md`). It is a `public struct … : Sendable` whose `action` is a `public let action: @MainActor () -> Void` — the canonical action-payload stance (matching `IMAlert.Action` / `IMEmptyState.Action`; see `Conventions.md`). `Role` is `.normal` / `.destructive`; `.destructive` fills `tokens.semantic.destructive`, `.normal` uses `systemGray2` unless `tint` overrides it.
- **`IMSwipeableRow<Content>`** — `init(actions: [IMSwipeAction], isOpen: Binding<Bool>? = nil, @ViewBuilder content:)`; wrap the row: `IMSwipeableRow(actions: [...]) { IMListRow(...) }`. The action tray is the content's `.background(alignment: .trailing)` — so it is exactly the row's height and never stretches the row in a height-limited container — and the content offsets left with the drag. The tray mounts on first reveal (`hasRevealedTray`, set by the first drag or any open via `.onChange(of: isOpen, initial: true)`, never reset; `|| isOpen` covers an external open in the same transaction) with `.transition(.identity)` so an animated open doesn't fade it in. Actions lay out trailing-to-leading in array order — the FIRST action sits closest to the row, the LAST anchors the trailing edge (matching `.swipeActions(edge: .trailing)`, so Delete goes last). The optional **`isOpen:` binding** lets a caller drive/observe the open state externally (stored as `private let externalIsOpen`); omit it and open state stays internal — the same optional-external-binding pattern as `IMReorderableRowList`'s `editMode:`.
- **Gesture physics:** the drag tracks 1:1 within the open/closed range; overdrag *past* either rest point rubber-bands at `0.3` resistance (`overdragResistance`) — this rubber-band physical resist lives HERE, not in `IMCardStack` (which tracks its card 1:1 with no resistance until it flings off). Release commits open/closed via velocity-predicted position past 50% of the tray width; snaps with `tokens.motion.snapSpring` routed through `tokens.motion.resolved(...)` (softened to `overlayFade` under Reduce Motion — drag tracking stays 1:1). The drag is the shared internal `IMHorizontalPanGesture` (`Sources/Internal/HorizontalPanGesture.swift`; mechanics in `DataDisplay.md` → IMCarousel), not a SwiftUI `DragGesture`: it only begins when the movement leans horizontal, so a vertical swipe that starts on a row scrolls an enclosing `ScrollView` (UI-test probe on iOS 26: ~420pt), and a cancelled pan reports a zero-travel end, which snaps back to the committed state. Tapping an action closes the row, then fires its closure. An open row closes on a tap (a clear tap-catcher overlay swallows the row's own taps while open — attached *before* `.offset` so it travels with the row; `.offset` moves drawing, not the layout frame, so a catcher added after it would cover the revealed tray and swallow every action tap) or a right-swipe. Empty `actions` attaches no gesture, leaving parent scrolling unimpeded.
- **Accessibility:** the tray actions are exposed as VoiceOver rotor actions via `.accessibilityActions { ForEach … Button(title) }`, and the closed tray is hidden from VoiceOver with `.accessibilityHidden(!isOpen)` — so assistive tech reaches the actions without needing the swipe gesture, and the hidden tray doesn't clutter the reading order.

## LabeledContent style — `LabeledContent.swift`
`.imRow` (`IMRowLabeledContentStyle`) — full-bleed label/value row, the label/value cousin of `IMListRow` (both non-tappable — interaction is the caller's job). Headline `Text.primary` label (fills width, leading) + body `Text.secondary` content trailing, `tokens.listRowInsets` padding on `Surface.primary`. Idiomatic because `LabeledContent` is the SwiftUI stock label/value primitive. Stack rows with `IMDivider(inset: 14)` between.

## See also
- `Foundations.md` — `listRowInsets`, `blockInsets`, `selectionRing`, `hairlineWidth`
- `Layout.md` — the `.imCard` modifier that `IMListCard` composes
- `DataDisplay.md` — `IMCardStack`, whose card drag tracks 1:1 with no rubber-band (the resistance is `IMSwipeableRow`'s, not shared)
