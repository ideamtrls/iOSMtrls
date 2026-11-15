import SwiftUI
import UniformTypeIdentifiers

/// Reorderable list of row-style content. Pair with `IMListRow`. Wraps a
/// SwiftUI `List` with `.onMove` so reorder runs through UIKit's native
/// machinery — scroll, lift, and drop are all UIKit-smooth, and edit mode
/// produces the standard iOS drag-handle UI on the trailing edge. With
/// scrolling off it is a page's content instead (below).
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
/// Scrolling, the list fills each row itself, in the look the app's surface
/// setting (`IMTokens.surfaceFill`) gives it where the list sits: the opaque
/// `IMTheme.Surface.primary` in a solid app; in a frosted app frosted on the
/// page or over art, and the tint (`IMTheme.Frosted.embeddedFill`) in a
/// frosted card or on a sheet; solid under Reduce Transparency. A row's
/// content rides on that fill: an `IMListRow` draws none of its own there,
/// and text takes the colors of what it sits on.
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
/// With scrolling off (`.scrollDisabled(true)`) the list is content in the
/// page's own `ScrollView` instead of a `List` of its own: a stack of the
/// same rows, as tall as they are, painting no surface of its own, so it
/// sits in a frosted card and each row can carry `.imArtRow`. There the
/// grip is the drag handle: a press on it lifts the row, the rows make way
/// as it moves, and the row shows dimmed where it will land. A press
/// anywhere else on the row is the row's own (a `.imHoldable(_:)` hold
/// included), and a vertical swipe scrolls the page. Edit mode adds no
/// handles there; it only turns the swipe actions off.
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
///
/// In a page of a frosted app (`.imTokens { $0.surfaceFill = .frosted }` at
/// its root), on art rows, which show through the frosted card:
///
/// ```
/// ScrollView {
///     IMReorderableRowList($queue) { track in
///         IMListRow(title: track.title, subtitle: track.artist)
///             .imArtRow(url: track.coverURL)
///     }
///     .scrollDisabled(true)
///     .imCard(padding: EdgeInsets())
///     .padding(.horizontal, IMTheme.Spacing.lg)
///     .imArtRows()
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
    @Environment(\.isScrollEnabled) private var isScrollEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The look the list's rows take where the list sits.
    @Environment(\.imSurfaceLook) private var look
    @State private var internalEditMode: EditMode = .inactive
    /// The page form's drag in progress.
    @State private var drag = IMRowListDrag<ID>()

    /// How the page form shows the row being dragged, in the place it will land.
    private static var liftedOpacity: Double { 0.4 }
    /// The page form's grip takes the HIG's 44 pt across.
    private static var gripHitWidth: CGFloat { 44 }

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
        if isScrollEnabled {
            list(isEditing: isEditing, positions: positions)
        } else {
            page(isEditing: isEditing, positions: positions)
        }
    }

    /// The list form: a `List` that scrolls, its rows lifted by the
    /// system's long press.
    private func list(isEditing: Bool, positions: [ID: Int]) -> some View {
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
                    // The row background below is the row's surface: the
                    // content rides on it, so a flat row draws no second
                    // fill over it, and text takes the colors of what it is.
                    .environment(\.imContainerFillsRows, true)
                    .imContentBackground(look == .solid ? .surface : .frosted)
                }
                // A lifted row is the cell itself, and a clear cell shows
                // what it leaves behind straight through it (its own text,
                // a neighbour, the swipe actions). So each row draws its
                // look's fill, as any surface there does: opaque when solid,
                // which hides it; frost on the backdrop layer, which blurs
                // it; the tint on frost, which veils it as it veils
                // everything under a piece on frost.
                .listRowBackground(rowBackground)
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

    /// The list form's row fill, in the look the list's place gives it:
    /// `Surface.primary` when solid (a solid app, or under Reduce
    /// Transparency); in a frosted app the frost's blur under `Frosted.fill`
    /// on the backdrop layer, and the tint, `Frosted.embeddedFill`, on frost
    /// (the list in a frosted card or on a sheet). Full-bleed and square, so
    /// no edge in any look.
    @ViewBuilder private var rowBackground: some View {
        switch look {
        case .solid:
            IMTheme.Surface.primary
        case .frosted:
            ZStack {
                IMBackdropBlur(radius: IMTheme.Frosted.blurRadius)
                    .allowsHitTesting(false)
                IMTheme.Frosted.fill
            }
        case .tinted:
            IMTheme.Frosted.embeddedFill
        }
    }

    /// The page form: a stack of rows in the caller's `ScrollView`, clear,
    /// so the surface under them shows (and art rows reach the page). Each
    /// row's grip starts a drag; every row is a drop target that moves the
    /// dragged row into its place as the drag enters it.
    private func page(isEditing: Bool, positions: [ID: Int]) -> some View {
        VStack(spacing: 0) {
            ForEach(items, id: idKeyPath) { item in
                let id = item[keyPath: idKeyPath]
                IMSwipeableRow(
                    moves: moves(at: positions[id]),
                    actions: isEditing ? [] : actions(item)
                ) {
                    // Room for the grip where the list form draws it; the
                    // grip's strip lies over the row, its full height.
                    content(item)
                        .padding(.trailing, IMReorderGrip.width + tokens.spacing.lg)
                        .overlay(alignment: .trailing) { dragGrip(for: id) }
                }
                // The dragged row, dimmed, shows where it will land.
                .opacity(drag.isLifting(id) ? Self.liftedOpacity : 1)
                .padding(rowInsets)
                // The whole row takes the drop, gaps included.
                .contentShape(Rectangle())
                .onDrop(of: [.plainText], delegate: IMRowListDropDelegate(target: id, drag: $drag) { dragged, target in
                    move(dragged, into: target)
                })
            }
        }
        .environment(\.editMode, externalEditMode ?? $internalEditMode)
    }

    /// The page form's grip: the three lines where the list form draws them,
    /// on a 44 pt strip the row's height that starts the system's drag. The
    /// finger carries a small plate of the grip: the system shrinks a preview
    /// much wider than that and centers it on the grip, so the row itself
    /// would come out small and half off the screen. The plate is
    /// `Surface.primary` when solid and the tint, `Frosted.embeddedFill`,
    /// otherwise, with no blur: the system floats it in its own drag layer,
    /// apart from the screen it would blur.
    private func dragGrip(for id: ID) -> some View {
        let plate = look == .solid ? IMTheme.Surface.primary : IMTheme.Frosted.embeddedFill
        return IMReorderGrip()
            .frame(width: Self.gripHitWidth)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .onDrag {
                // Runs again after a drop, so the token, not this call,
                // tells a drag of this list's from any other.
                let token = UUID().uuidString
                drag = IMRowListDrag(id: id, token: token)
                let provider = NSItemProvider(object: token as NSString)
                provider.suggestedName = token
                return provider
            } preview: {
                IMReorderGrip()
                    .frame(width: Self.gripHitWidth, height: Self.gripHitWidth)
                    .background(plate, in: RoundedRectangle(cornerRadius: tokens.radius.md, style: .continuous))
            }
            .padding(.trailing, max(0, tokens.spacing.lg - (Self.gripHitWidth - IMReorderGrip.width) / 2))
    }

    /// Moves the dragged row into `target`'s place: below it when it comes
    /// from above, above it when it comes from below.
    private func move(_ dragged: ID, into target: ID) {
        guard let from = items.firstIndex(where: { $0[keyPath: idKeyPath] == dragged }),
              let to = items.firstIndex(where: { $0[keyPath: idKeyPath] == target }),
              from != to
        else { return }
        withAnimation(tokens.motion.resolved(tokens.motion.snapSpring, reduceMotion: reduceMotion)) {
            items.move(fromOffsets: [from], toOffset: to > from ? to + 1 : to)
        }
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

/// The page form's drag: the row lifted by its grip, the token its drag
/// carries, and whether the drag is over the rows right now. SwiftUI's
/// `onDrag` has no end callback and runs its closure again after a drop, so
/// the drop targets set `isActive` while the drag hovers and clear it when
/// it leaves or drops, and they act only on a drag carrying `token`.
private struct IMRowListDrag<ID: Hashable> {
    var id: ID?
    var token: String?
    var isActive = false

    func isLifting(_ row: ID) -> Bool { isActive && id == row }

    /// Whether the drag `info` describes is this list's.
    func owns(_ info: DropInfo) -> Bool {
        guard let token else { return false }
        return info.itemProviders(for: [.plainText]).contains { $0.suggestedName == token }
    }
}

/// One page-form row as a drop target: a drag of the list's entering it
/// moves the dragged row into its place, so the order changes as the finger
/// moves; the drop itself only ends the drag.
private struct IMRowListDropDelegate<ID: Hashable>: DropDelegate {
    let target: ID
    @Binding var drag: IMRowListDrag<ID>
    let move: (_ dragged: ID, _ target: ID) -> Void

    func validateDrop(info: DropInfo) -> Bool {
        drag.owns(info)
    }

    func dropEntered(info: DropInfo) {
        guard drag.owns(info), let dragged = drag.id else { return }
        drag.isActive = true
        if dragged != target { move(dragged, target) }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        guard drag.owns(info) else { return DropProposal(operation: .forbidden) }
        if !drag.isActive { drag.isActive = true }
        return DropProposal(operation: .move)
    }

    func dropExited(info: DropInfo) {
        drag.isActive = false
    }

    func performDrop(info: DropInfo) -> Bool {
        let owned = drag.owns(info)
        drag = IMRowListDrag()
        return owned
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
