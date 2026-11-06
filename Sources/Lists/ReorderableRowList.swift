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
/// Out of edit mode, reorder works via long-press anywhere on a row. Pass
/// `showsHandles: true` to mark each row as draggable with a trailing grip
/// (the reorder handle's three lines), drawn by the list itself: the row
/// still lifts on a long press, the grip included, and its swipe actions keep
/// working. Prefer it to an Edit button. Pass an `editMode:` binding only
/// when edit state has to be driven from outside; in edit mode the system's
/// own handles replace the grip, and the List turns swipe actions off.
///
/// Pass `actions:` to give each row trailing swipe actions — the List's own
/// `.swipeActions`, laid out and tinted like `IMSwipeableRow`'s tray: the last
/// action anchors the trailing edge, and a full swipe runs it when it is
/// destructive. A destructive action plays the List's delete animation, so its
/// closure must remove the item from `items`. VoiceOver offers each action in
/// its actions rotor.
///
/// Like `ForEach`, `Identifiable` items need no `id:`; pass an `id:` key path
/// for anything else.
///
/// ```
/// IMReorderableRowList($queue, showsHandles: true, actions: { track in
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
    private let showsHandles: Bool
    private let rowInsets: EdgeInsets
    private let actions: (Item) -> [IMSwipeAction]
    private let content: (Item) -> Content

    @Environment(\.imTokens) private var tokens
    @State private var internalEditMode: EditMode = .inactive

    /// `items` is a binding because reorder writes the new order back; `id`
    /// must be stable across reorders. `showsHandles` draws a grip at each
    /// row's trailing edge while the list isn't in edit mode. `rowInsets` defaults to zero so
    /// full-bleed rows (`IMListRow`) touch the list edges; pass insets to
    /// float card-shaped content instead. `actions` gives each item's row its
    /// trailing swipe actions, in `IMSwipeableRow`'s visual order; the default
    /// gives none, and a row with none doesn't swipe.
    public init(
        _ items: Binding<[Item]>,
        id: KeyPath<Item, ID>,
        editMode: Binding<EditMode>? = nil,
        showsHandles: Bool = false,
        rowInsets: EdgeInsets = EdgeInsets(),
        actions: @escaping (Item) -> [IMSwipeAction] = { _ in [] },
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self._items = items
        self.idKeyPath = id
        self.externalEditMode = editMode
        self.showsHandles = showsHandles
        self.rowInsets = rowInsets
        self.actions = actions
        self.content = content
    }

    public var body: some View {
        let showsGrip = showsHandles && !(externalEditMode?.wrappedValue ?? internalEditMode).isEditing
        List {
            ForEach(items, id: idKeyPath) { item in
                let rowActions = actions(item)
                HStack(spacing: 0) {
                    content(item)
                    if showsGrip {
                        grip
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(rowInsets)
                // The List lays trailing actions out from the edge
                // inward, so they go in reversed: the last anchors the
                // edge, as in `IMSwipeableRow`, and only a destructive
                // one there runs on a full swipe.
                .swipeActions(edge: .trailing, allowsFullSwipe: rowActions.last?.role == .destructive) {
                    ForEach(rowActions.indices.reversed(), id: \.self) { index in
                        swipeButton(rowActions[index])
                    }
                }
            }
            .onMove { from, to in
                items.move(fromOffsets: from, toOffset: to)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.editMode, externalEditMode ?? $internalEditMode)
    }

    /// The reorder handle's three lines, where the system draws its own in
    /// edit mode. A cue, not a control: the long press that lifts the row
    /// works anywhere on it, so VoiceOver skips the grip.
    private var grip: some View {
        Image(systemName: "line.3.horizontal")
            .font(.body)
            .foregroundStyle(IMTheme.Text.secondary)
            .padding(.trailing, tokens.spacing.lg)
            .accessibilityHidden(true)
    }

    private func swipeButton(_ action: IMSwipeAction) -> some View {
        Button(role: action.role == .destructive ? .destructive : nil, action: action.action) {
            Label(action.title, systemImage: action.systemImage)
        }
        .tint(action.fill(in: tokens))
    }
}

extension IMReorderableRowList where Item: Identifiable, ID == Item.ID {
    /// Creates a reorderable list keyed on each item's `Identifiable` id —
    /// the `ForEach(_:content:)` shape. `items`, `editMode`, `showsHandles`,
    /// `rowInsets`, and `actions` behave as in
    /// `init(_:id:editMode:showsHandles:rowInsets:actions:content:)`.
    public init(
        _ items: Binding<[Item]>,
        editMode: Binding<EditMode>? = nil,
        showsHandles: Bool = false,
        rowInsets: EdgeInsets = EdgeInsets(),
        actions: @escaping (Item) -> [IMSwipeAction] = { _ in [] },
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items, id: \.id, editMode: editMode, showsHandles: showsHandles, rowInsets: rowInsets, actions: actions, content: content)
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
        IMReorderableRowList($queue, showsHandles: true) { track in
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
