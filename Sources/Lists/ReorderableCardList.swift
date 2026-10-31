import SwiftUI
import UIKit

/// Reorderable list of card-shaped content with stable card position. Backed
/// by UIKit's `UICollectionView` so reorder is UIKit-smooth: a long-press
/// lifts the card under the finger, neighbors animate to make room, and the
/// drop commits without jitter. Cards do not shift horizontally to make room
/// for chrome the way SwiftUI's `List` rows do in edit mode — the lift sits
/// over the card itself.
///
/// Use this for card content (typically wrapped in `IMListCard`). For
/// row-style content, use `IMReorderableRowList`.
///
/// Like `ForEach`, `Identifiable` items need no `id:`; pass an `id:` key path
/// for anything else.
///
/// ```
/// IMReorderableCardList($tasks) { task in
///     IMListCard {
///         Text(task.title).font(.headline)
///         // …
///     }
/// }
/// ```
public struct IMReorderableCardList<Item, ID, Content>: UIViewRepresentable
    where ID: Hashable & Sendable, Content: View {

    @Binding private var items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    private let content: (Item) -> Content

    /// `items` is a binding because a committed drop writes the new order
    /// back. `id` must be stable across reorders — it's the diffable data
    /// source's identity.
    public init(
        _ items: Binding<[Item]>,
        id: KeyPath<Item, ID>,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self._items = items
        self.idKeyPath = id
        self.content = content
    }

    /// Builds the list-layout collection view, wires the coordinator as drag
    /// and drop delegate, and applies the initial snapshot.
    public func makeUIView(context: Context) -> UICollectionView {
        var listConfig = UICollectionLayoutListConfiguration(appearance: .plain)
        listConfig.backgroundColor = .clear
        listConfig.showsSeparators = false
        let layout = UICollectionViewCompositionalLayout.list(using: listConfig)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dragInteractionEnabled = true
        collectionView.dragDelegate = context.coordinator
        collectionView.dropDelegate = context.coordinator

        // The coordinator lives in UIKit-land where the SwiftUI environment
        // doesn't flow implicitly — hand it the resolved token set so the
        // hosted cells' margins still honor `.imTokens(_:)` overrides.
        context.coordinator.tokens = context.environment.imTokens
        context.coordinator.attach(to: collectionView)
        context.coordinator.applySnapshot(animated: false)
        return collectionView
    }

    /// Forwards the latest items, content closure, and resolved tokens to
    /// the coordinator, which re-snapshots only on a structural change.
    public func updateUIView(_ uiView: UICollectionView, context: Context) {
        context.coordinator.update(
            items: items,
            content: content,
            tokens: context.environment.imTokens
        )
    }

    /// Seeds the coordinator with the initial items and the write-back
    /// binding it uses when a reorder commits.
    public func makeCoordinator() -> Coordinator {
        Coordinator(items: items, idKeyPath: idKeyPath, content: content, itemsBinding: $items)
    }

    /// Observable source the hosted cells read from. `update` only assigns
    /// here: field edits — and the content closure's captured state — reach
    /// the visible cells through observation instead of a reconfigure pass.
    @MainActor @Observable
    fileprivate final class CellModel {
        /// First-wins on duplicate ids, matching a linear `first(where:)`.
        var itemsByID: [ID: Item]
        var content: (Item) -> Content

        init(itemsByID: [ID: Item], content: @escaping (Item) -> Content) {
            self.itemsByID = itemsByID
            self.content = content
        }
    }

    /// Root view of each hosted cell — resolves its item by id at render
    /// time, so a reused cell only needs its id swapped.
    fileprivate struct CellView: View {
        let id: ID
        let model: CellModel

        var body: some View {
            if let item = model.itemsByID[id] {
                model.content(item)
            }
        }
    }

    /// UIKit-side owner of the diffable data source, cell registration, and
    /// drag/drop delegation. Holds its own copy of the item ids (the reorder
    /// handler and the structural diff need synchronous access) plus the
    /// observable cell model, and writes committed reorders back through the
    /// SwiftUI binding.
    public final class Coordinator: NSObject, UICollectionViewDragDelegate, UICollectionViewDropDelegate {
        /// Item ids in display order — the diffable snapshot's contents.
        private var ids: [ID]
        /// Resolved style tokens from the representable's environment —
        /// refreshed on every `updateUIView` so cell margins track overrides.
        fileprivate var tokens: IMTokens = .standard
        private let idKeyPath: KeyPath<Item, ID>
        private let model: CellModel
        private let itemsBinding: Binding<[Item]>
        private weak var collectionView: UICollectionView?
        private var dataSource: UICollectionViewDiffableDataSource<Int, ID>?

        init(
            items: [Item],
            idKeyPath: KeyPath<Item, ID>,
            content: @escaping (Item) -> Content,
            itemsBinding: Binding<[Item]>
        ) {
            self.ids = items.map { $0[keyPath: idKeyPath] }
            self.idKeyPath = idKeyPath
            self.model = CellModel(itemsByID: Self.lookup(items, idKeyPath: idKeyPath), content: content)
            self.itemsBinding = itemsBinding
        }

        private static func lookup(_ items: [Item], idKeyPath: KeyPath<Item, ID>) -> [ID: Item] {
            Dictionary(items.map { ($0[keyPath: idKeyPath], $0) }, uniquingKeysWith: { first, _ in first })
        }

        func attach(to collectionView: UICollectionView) {
            self.collectionView = collectionView

            let cellRegistration = UICollectionView.CellRegistration<UICollectionViewCell, ID> { [weak self] cell, _, id in
                guard let self else { return }
                cell.contentConfiguration = UIHostingConfiguration {
                    CellView(id: id, model: self.model)
                }
                .margins(.horizontal, self.tokens.spacing.lg)
                .margins(.vertical, self.tokens.spacing.xs)
                cell.backgroundConfiguration = .clear()
            }

            let ds = UICollectionViewDiffableDataSource<Int, ID>(collectionView: collectionView) { cv, indexPath, id in
                cv.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: id)
            }
            ds.reorderingHandlers.canReorderItem = { _ in true }
            ds.reorderingHandlers.didReorder = { [weak self] transaction in
                guard let self else { return }
                let orderedIDs = transaction.finalSnapshot.itemIdentifiers
                let reordered = orderedIDs.compactMap { self.model.itemsByID[$0] }
                self.ids = orderedIDs
                self.itemsBinding.wrappedValue = reordered
            }
            self.dataSource = ds
        }

        func applySnapshot(animated: Bool) {
            guard let dataSource else { return }
            var snapshot = NSDiffableDataSourceSnapshot<Int, ID>()
            snapshot.appendSections([0])
            snapshot.appendItems(ids)
            dataSource.apply(snapshot, animatingDifferences: animated)
        }

        func update(items: [Item], content: @escaping (Item) -> Content, tokens: IMTokens) {
            let newIDs = items.map { $0[keyPath: idKeyPath] }
            let tokensChanged = tokens != self.tokens
            self.tokens = tokens
            // A caller-side field edit (e.g. `task.done.toggle()`) reaches the
            // hosted cells through observation — surviving cells of a
            // structural change included — so nothing is reconfigured here.
            model.itemsByID = Self.lookup(items, idKeyPath: idKeyPath)
            model.content = content

            guard let dataSource else { return }
            if newIDs != ids {
                // Structural change (add / remove / reorder) — apply a new
                // snapshot so the collection view animates the diff.
                ids = newIDs
                applySnapshot(animated: true)
            }
            if tokensChanged {
                // Margins live on the hosting configuration, outside SwiftUI's
                // reach — reconfigure so every cell picks up the new spacing.
                var snap = dataSource.snapshot()
                snap.reconfigureItems(snap.itemIdentifiers)
                dataSource.apply(snap, animatingDifferences: false)
            }
        }

        // MARK: - UICollectionViewDragDelegate

        /// Starts a local drag for the long-pressed card. The item provider
        /// is empty — reorder is in-list only, nothing leaves the app.
        public func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
            guard let id = dataSource?.itemIdentifier(for: indexPath) else { return [] }
            let dragItem = UIDragItem(itemProvider: NSItemProvider())
            dragItem.localObject = id
            return [dragItem]
        }

        // MARK: - UICollectionViewDropDelegate

        /// Always proposes a move-into-place drop — the only gesture this
        /// list supports is reordering its own cards.
        public func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
            UICollectionViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
        }

        /// Intentionally empty — see the body comment.
        public func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: UICollectionViewDropCoordinator) {
            // Reorder is handled by the diffable data source's reorderingHandlers;
            // this delegate method only needs to exist so UIKit's drop pipeline
            // accepts the gesture.
        }
    }
}

extension IMReorderableCardList where Item: Identifiable, ID == Item.ID {
    /// Creates a reorderable card list keyed on each item's `Identifiable`
    /// id — the `ForEach(_:content:)` shape. The id doubles as the diffable
    /// data source's identity, so it must be stable across reorders.
    public init(
        _ items: Binding<[Item]>,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items, id: \.id, content: content)
    }
}

// MARK: - Previews

struct ReorderableCardListPreviewContent: View {
    struct Task: Identifiable {
        let id: Int
        let title: String
        let detail: String
    }

    @State private var tasks: [Task] = [
        Task(id: 1, title: "Write the release notes", detail: "Due Friday · Docs"),
        Task(id: 2, title: "Review the design tokens", detail: "Due Monday · Design"),
        Task(id: 3, title: "Profile the launch path", detail: "Due Tuesday · Perf"),
        Task(id: 4, title: "Triage the backlog", detail: "Due Wednesday · PM")
    ]

    var body: some View {
        IMReorderableCardList($tasks) { task in
            IMListCard {
                Text(task.title)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(task.detail)
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        .padding(.vertical, IMTheme.Spacing.lg)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMReorderableCardList") {
    ReorderableCardListPreviewContent()
}

#Preview("IMReorderableCardList · Dark") {
    ReorderableCardListPreviewContent()
        .preferredColorScheme(.dark)
}
