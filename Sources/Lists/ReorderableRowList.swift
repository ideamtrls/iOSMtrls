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
/// Pass an `editMode:` binding to drive the list's edit state from an
/// external Edit/Done button; omit it to keep edit state internal (reorder
/// then works via long-press anywhere on a row, no visible handles).
///
/// Like `ForEach`, `Identifiable` items need no `id:`; pass an `id:` key path
/// for anything else.
///
/// ```
/// @State private var editMode: EditMode = .inactive
///
/// IMReorderableRowList($queue, editMode: $editMode) { track in
///     IMListRow(title: track.title, subtitle: track.artist)
/// }
/// ```
public struct IMReorderableRowList<Item, ID, Content>: View where ID: Hashable, Content: View {
    @Binding private var items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    private let externalEditMode: Binding<EditMode>?
    private let rowInsets: EdgeInsets
    private let content: (Item) -> Content

    @State private var internalEditMode: EditMode = .inactive

    /// `items` is a binding because reorder writes the new order back; `id`
    /// must be stable across reorders. `rowInsets` defaults to zero so
    /// full-bleed rows (`IMListRow`) touch the list edges; pass insets to
    /// float card-shaped content instead.
    public init(
        _ items: Binding<[Item]>,
        id: KeyPath<Item, ID>,
        editMode: Binding<EditMode>? = nil,
        rowInsets: EdgeInsets = EdgeInsets(),
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self._items = items
        self.idKeyPath = id
        self.externalEditMode = editMode
        self.rowInsets = rowInsets
        self.content = content
    }

    public var body: some View {
        List {
            ForEach(items, id: idKeyPath) { item in
                content(item)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(rowInsets)
            }
            .onMove { from, to in
                items.move(fromOffsets: from, toOffset: to)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.editMode, externalEditMode ?? $internalEditMode)
    }
}

extension IMReorderableRowList where Item: Identifiable, ID == Item.ID {
    /// Creates a reorderable list keyed on each item's `Identifiable` id —
    /// the `ForEach(_:content:)` shape. `items`, `editMode`, and `rowInsets`
    /// behave as in `init(_:id:editMode:rowInsets:content:)`.
    public init(
        _ items: Binding<[Item]>,
        editMode: Binding<EditMode>? = nil,
        rowInsets: EdgeInsets = EdgeInsets(),
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items, id: \.id, editMode: editMode, rowInsets: rowInsets, content: content)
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
    @State private var editMode: EditMode = .active

    var body: some View {
        IMReorderableRowList($queue, editMode: $editMode) { track in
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
