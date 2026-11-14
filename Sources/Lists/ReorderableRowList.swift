import SwiftUI

/// Reorderable list of row-style content. Pair with `IMListRow`. Wraps a
/// SwiftUI `List` with `.onMove` so reorder runs through UIKit's native
/// machinery — scroll, lift, and drop are all UIKit-smooth, and edit mode
/// produces the standard iOS drag-handle UI on the trailing edge.
///
/// Do NOT use `IMListCard` here — rows shift horizontally when edit mode
/// activates (the native iOS drag-handle pattern), which looks wrong on
/// cards. Use `IMReorderableCardList` for card-shaped content.
///
/// Use this for traditional row content where it's acceptable for the row to
/// shift horizontally when edit mode activates (the native iOS pattern).
///
/// Every row carries the reorder grip — the handle's three lines — at its
/// trailing edge, so a reorderable list always reads as one. It's a cue, not
/// a control: the row lifts on a long press anywhere on it, and its swipe
/// actions keep working. Pass an `editMode:` binding only when edit state has
/// to be driven from outside; in edit mode the system's own handles replace
/// the grip, and rows don't swipe.
///
/// Pass `actions:` to give each row trailing swipe actions. They are always
/// `IMSwipeableRow`'s tray — full-height, square-edged tiles that fill the
/// space the row slides away from, the last against the trailing edge — never
/// the List's own `.swipeActions`, whose round buttons don't fit the system.
/// A destructive action that removes its item from `items` animates the row
/// out with the List.
///
/// VoiceOver can't drag or swipe, so each row offers Move Up and Move Down
/// (each left off at its end of the list), then its swipe actions, as custom
/// actions; a row held with `.imHoldable(_:)` offers the hold's tiles first.
///
/// Like `ForEach`, `Identifiable` items need no `id:`; pass an `id:` key path
/// for anything else.
///
/// ```
/// IMReorderableRowList($queue, actions: { track in
///     [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
///         queue.removeAll { $0.id == track.id }
///     }]
/// }) { track in
///     IMListRow(title: track.title, subtitle: track.artist)
/// }
/// ```
public struct IMReorderableRowList<Item, ID, Content>: View where ID: Hashable, Content: View {
    @Binding private var items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    private let externalEditMode: Binding<EditMode>?
    private let rowInsets: EdgeInsets
    private let actions: (Item) -> [IMSwipeAction]
    private let content: (Item) -> Content

    @Environment(\.imTokens) private var tokens
    @Environment(\.imCardCornerRadius) private var cardCornerRadius
    @State private var internalEditMode: EditMode = .inactive

    /// `items` is a binding because reorder writes the new order back; `id`
    /// must be stable across reorders. `rowInsets` defaults to zero so
    /// full-bleed rows (`IMListRow`) touch the list edges; pass insets to
    /// float card-shaped content instead. `actions` gives each item's row its
    /// trailing swipe actions, in `IMSwipeableRow`'s visual order; the default
    /// gives none, and a row with none doesn't swipe.
    public init(
        _ items: Binding<[Item]>,
        id: KeyPath<Item, ID>,
        editMode: Binding<EditMode>? = nil,
        rowInsets: EdgeInsets = EdgeInsets(),
        actions: @escaping (Item) -> [IMSwipeAction] = { _ in [] },
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self._items = items
        self.idKeyPath = id
        self.externalEditMode = editMode
        self.rowInsets = rowInsets
        self.actions = actions
        self.content = content
    }

    public var body: some View {
        // In edit mode the system's own handles take the grip's place.
        let isEditing = (externalEditMode?.wrappedValue ?? internalEditMode).isEditing
        // Each row's place, for its moves; first wins on a duplicate id.
        let positions = Dictionary(
            items.indices.map { (items[$0][keyPath: idKeyPath], $0) },
            uniquingKeysWith: { first, _ in first }
        )
        List {
            ForEach(items, id: idKeyPath) { item in
                // The framework's square tray, never the List's round
                // swipe buttons; no swiping in edit mode.
                IMSwipeableRow(
                    moves: moves(at: positions[item[keyPath: idKeyPath]]),
                    actions: isEditing ? [] : actions(item)
                ) {
                    HStack(spacing: 0) {
                        content(item)
                        if !isEditing {
                            IMReorderGrip()
                                .padding(.trailing, tokens.spacing.lg)
                        }
                    }
                }
                // Solid, so a lifted row hides what it leaves behind (its
                // own text, a neighbour, the swipe actions) instead of
                // showing it through.
                .listRowBackground(IMTheme.Surface.primary)
                // A lifted row is shaped like the card it came from.
                .contentShape(.dragPreview, RoundedRectangle(cornerRadius: cardCornerRadius ?? tokens.radius.lg, style: .continuous))
                .listRowSeparator(.hidden)
                .listRowInsets(rowInsets)
            }
            .onMove { from, to in
                items.move(fromOffsets: from, toOffset: to)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // In a card, the solid rows keep to its rounded corners.
        .clipShape(RoundedRectangle(cornerRadius: cardCornerRadius ?? 0, style: .continuous))
        .environment(\.editMode, externalEditMode ?? $internalEditMode)
    }

    /// VoiceOver's stand-in for the drag: Move Up and Move Down for the row
    /// at `index`, each left off at its end of the list.
    private func moves(at index: Int?) -> [IMRowAction] {
        guard let index else { return [] }
        var moves: [IMRowAction] = []
        if index > 0 {
            moves.append(IMRowAction("Move Up") { items.move(fromOffsets: [index], toOffset: index - 1) })
        }
        if index < items.count - 1 {
            moves.append(IMRowAction("Move Down") { items.move(fromOffsets: [index], toOffset: index + 2) })
        }
        return moves
    }
}

extension IMReorderableRowList where Item: Identifiable, ID == Item.ID {
    /// Creates a reorderable list keyed on each item's `Identifiable` id —
    /// the `ForEach(_:content:)` shape. `items`, `editMode`, `rowInsets`, and
    /// `actions` behave as in `init(_:id:editMode:rowInsets:actions:content:)`.
    public init(
        _ items: Binding<[Item]>,
        editMode: Binding<EditMode>? = nil,
        rowInsets: EdgeInsets = EdgeInsets(),
        actions: @escaping (Item) -> [IMSwipeAction] = { _ in [] },
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items, id: \.id, editMode: editMode, rowInsets: rowInsets, actions: actions, content: content)
    }
}

// MARK: - Previews

struct ReorderableRowListPreviewContent: View {
    struct Track: Identifiable {
        let id: Int
        let title: String
        let artist: String
    }

    @State private var queue: [Track] = [
        Track(id: 1, title: "Open Water", artist: "Harbor Lights"),
        Track(id: 2, title: "Glass Hours", artist: "Field Day"),
        Track(id: 3, title: "Northern Line", artist: "Paper Maps"),
        Track(id: 4, title: "Slow Static", artist: "Low Orbit"),
        Track(id: 5, title: "Afterglow", artist: "Harbor Lights")
    ]
    var body: some View {
        IMReorderableRowList($queue) { track in
            IMListRow(title: track.title, subtitle: track.artist)
        }
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMReorderableRowList") {
    ReorderableRowListPreviewContent()
}

#Preview("IMReorderableRowList · Dark") {
    ReorderableRowListPreviewContent()
        .preferredColorScheme(.dark)
}
