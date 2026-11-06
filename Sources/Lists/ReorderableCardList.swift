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
/// Every card carries the reorder grip — the handle's three lines — at its
/// trailing edge, inside the card, so a reorderable list always reads as
/// one. It's a cue, not a control: the long press works anywhere on the
/// card. An `IMListCard` keeps its content clear of the grip; custom card
/// content should leave its trailing edge free.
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
///
/// The list scrolls inside the frame you give it and fills that frame. To
/// put it in a scrolling page of your own — under a page header, say — turn
/// its scrolling off with `.scrollDisabled(true)`: it then takes its cards'
/// height (each card plus the margins around it) and scrolls with the page,
/// following inserts, removes, and edits that change a card's height.
///
/// ```
/// ScrollView {
///     IMPageHeader("Albums")
///     IMReorderableCardList($albums) { album in … }
///         .scrollDisabled(true)
/// }
/// ```
///
/// With scrolling off, a drag can't scroll the list or the page toward a far
/// position, so keep that mode for lists that fit the screen.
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

        let collectionView = CardCollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dragInteractionEnabled = true
        collectionView.dragDelegate = context.coordinator
        collectionView.dropDelegate = context.coordinator
        collectionView.onContentHeightChange = { [weak coordinator = context.coordinator] in
            coordinator?.contentHeightChanged()
        }
        Self.setScrolling(context.environment.isScrollEnabled, of: collectionView)

        // The coordinator lives in UIKit-land where the SwiftUI environment
        // doesn't flow implicitly — hand it the resolved token set so the
        // hosted cells' margins still honor `.imTokens(_:)` overrides.
        context.coordinator.tokens = context.environment.imTokens
        context.coordinator.attach(to: collectionView)
        context.coordinator.applySnapshot(animated: false)
        return collectionView
    }

    /// Forwards the latest items, content closure, and resolved tokens to
    /// the coordinator, which re-snapshots only on a structural change, and
    /// follows `.scrollDisabled(_:)`.
    public func updateUIView(_ uiView: UICollectionView, context: Context) {
        Self.setScrolling(context.environment.isScrollEnabled, of: uiView)
        context.coordinator.update(
            items: items,
            content: content,
            tokens: context.environment.imTokens
        )
    }

    /// With scrolling on (the default) the list fills the frame it's given.
    /// With `.scrollDisabled(true)` it takes its cards' height at the
    /// proposed width — each card plus the vertical margins around it — so
    /// it sits in the caller's scroll view.
    public func sizeThatFits(_ proposal: ProposedViewSize, uiView: UICollectionView, context: Context) -> CGSize? {
        guard !context.environment.isScrollEnabled else { return nil }
        // An unspecified or unbounded width (an ideal-size probe) falls back
        // to the width the list already has.
        let proposed = proposal.width ?? uiView.bounds.width
        let width = proposed.isFinite ? proposed : uiView.bounds.width
        guard width > 0 else { return nil }
        let height = context.coordinator.contentHeight(width: width, traits: CardTraits(context.environment))
        return CGSize(width: width, height: height)
    }

    /// Scrolling off, the list is content in someone else's scroll view: it
    /// doesn't scroll, inset itself from the safe area, answer the status
    /// bar's scroll-to-top, or clip its cards' shadows at its edges.
    private static func setScrolling(_ isEnabled: Bool, of collectionView: UICollectionView) {
        (collectionView as? CardCollectionView)?.sizesToContent = !isEnabled
        guard collectionView.isScrollEnabled != isEnabled else { return }
        collectionView.isScrollEnabled = isEnabled
        collectionView.scrollsToTop = isEnabled
        collectionView.clipsToBounds = isEnabled
        collectionView.contentInsetAdjustmentBehavior = isEnabled ? .automatic : .never
        if !isEnabled {
            collectionView.contentOffset = .zero
        }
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
        @Environment(\.imTokens) private var tokens

        var body: some View {
            if let item = model.itemsByID[id] {
                model.content(item)
                    .environment(\.imShowsReorderGrip, true)
                    // The grip sits inside the card, at the row inset from
                    // its trailing edge.
                    .overlay(alignment: .trailing) {
                        IMReorderGrip()
                            .padding(.trailing, tokens.spacing.lg)
                    }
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
        /// Measures cards off-screen for `contentHeight(width:traits:)`.
        private lazy var sizingCell = UICollectionViewCell()
        /// The last measured total, kept until something that could change
        /// a card's height happens.
        private var measurement: (width: CGFloat, traits: CardTraits, height: CGFloat)?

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
                cell.contentConfiguration = self.configuration(for: id)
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

        /// A card's hosted content and the margins around it.
        private func configuration(for id: ID) -> UIHostingConfiguration<CellView, EmptyView> {
            withMargins(UIHostingConfiguration {
                CellView(id: id, model: model)
            })
        }

        /// The cell margins, shared by the cells and the sizing cell so a
        /// measured card is the card shown.
        private func withMargins<V: View>(_ configuration: UIHostingConfiguration<V, EmptyView>) -> UIHostingConfiguration<V, EmptyView> {
            configuration
                .margins(.horizontal, tokens.spacing.lg)
                .margins(.vertical, tokens.spacing.xs)
        }

        /// The cards' total height at `width`: each card measured in a sizing
        /// cell, so cards the collection view hasn't realized yet count at
        /// their real height, not the list layout's estimate. A detached cell
        /// gets neither the collection view's traits nor the list's environment,
        /// so the measured content gets both as environment values instead.
        fileprivate func contentHeight(width: CGFloat, traits: CardTraits) -> CGFloat {
            if let measurement, measurement.width == width, measurement.traits == traits {
                return measurement.height
            }
            let cell = sizingCell
            let target = CGSize(width: width, height: UIView.layoutFittingCompressedSize.height)
            let height = ids.reduce(CGFloat(0)) { total, id in
                cell.contentConfiguration = withMargins(UIHostingConfiguration {
                    CellView(id: id, model: model).cardTraits(traits)
                })
                return total + cell.systemLayoutSizeFitting(
                    target,
                    withHorizontalFittingPriority: .required,
                    verticalFittingPriority: .fittingSizeLevel
                ).height
            }
            measurement = (width, traits, height)
            return height
        }

        /// A realized card changed height on its own (content that reads
        /// state outside `items`, a text-size change): drop the measurement
        /// and ask SwiftUI to size the list again. Its new frame doesn't
        /// change the content height, so this settles in one pass.
        func contentHeightChanged() {
            measurement = nil
            collectionView?.invalidateIntrinsicContentSize()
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
            measurement = nil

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

        /// The lifted card, shaped like the card: without it UIKit lifts the
        /// whole cell, margins included, as a square plate.
        public func collectionView(_ collectionView: UICollectionView, dragPreviewParametersForItemAt indexPath: IndexPath) -> UIDragPreviewParameters? {
            cardPreview(in: collectionView, at: indexPath)
        }

        /// The card settling into place, shaped like the lift.
        public func collectionView(_ collectionView: UICollectionView, dropPreviewParametersForItemAt indexPath: IndexPath) -> UIDragPreviewParameters? {
            cardPreview(in: collectionView, at: indexPath)
        }

        /// The card inside its cell — the cell's bounds less the hosting
        /// margins (`withMargins(_:)`), rounded at the card's default radius —
        /// on a clear background.
        private func cardPreview(in collectionView: UICollectionView, at indexPath: IndexPath) -> UIDragPreviewParameters? {
            guard let cell = collectionView.cellForItem(at: indexPath) else { return nil }
            let card = cell.bounds.insetBy(dx: tokens.spacing.lg, dy: tokens.spacing.xs)
            let parameters = UIDragPreviewParameters()
            parameters.visiblePath = UIBezierPath(roundedRect: card, cornerRadius: tokens.radius.lg)
            parameters.backgroundColor = .clear
            return parameters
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

/// What a hosted card's layout reads from its cell's traits, plus the
/// iOSMtrls values a card sized by them reads from the environment. Read from
/// the list's SwiftUI environment — the source those traits are bridged from —
/// it is current on the first sizing pass, before UIKit has passed new
/// traits down to the cells. A realized card inherits `tokens` and
/// `surfaceStyle` through the view hierarchy; the detached sizing cell, outside
/// it, needs them handed over or it measures a card that isn't the one shown.
private struct CardTraits: Equatable {
    let dynamicTypeSize: DynamicTypeSize
    let legibilityWeight: LegibilityWeight?
    let layoutDirection: LayoutDirection
    let displayScale: CGFloat
    let horizontalSizeClass: UserInterfaceSizeClass?
    let verticalSizeClass: UserInterfaceSizeClass?
    let tokens: IMTokens
    let surfaceStyle: IMSurfaceStyle

    init(_ environment: EnvironmentValues) {
        dynamicTypeSize = environment.dynamicTypeSize
        legibilityWeight = environment.legibilityWeight
        layoutDirection = environment.layoutDirection
        displayScale = environment.displayScale
        horizontalSizeClass = environment.horizontalSizeClass
        verticalSizeClass = environment.verticalSizeClass
        tokens = environment.imTokens
        surfaceStyle = environment.imSurfaceStyle
    }
}

private extension View {
    /// Lays the content out under `traits`, as a cell carrying them would.
    func cardTraits(_ traits: CardTraits) -> some View {
        environment(\.dynamicTypeSize, traits.dynamicTypeSize)
            .environment(\.legibilityWeight, traits.legibilityWeight)
            .environment(\.layoutDirection, traits.layoutDirection)
            .environment(\.displayScale, traits.displayScale)
            .environment(\.horizontalSizeClass, traits.horizontalSizeClass)
            .environment(\.verticalSizeClass, traits.verticalSizeClass)
            .imTokens(traits.tokens)
            .imSurfaceStyle(traits.surfaceStyle)
    }
}

/// The list's collection view. While the list takes its cards' height
/// (scrolling off), a change in their total — a card resizing itself, an
/// insert, a remove — reports back so SwiftUI sizes the list again.
private final class CardCollectionView: UICollectionView {
    var sizesToContent = false
    var onContentHeightChange: (() -> Void)?

    override var contentSize: CGSize {
        didSet {
            guard sizesToContent, contentSize.height != oldValue.height else { return }
            onContentHeightChange?()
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
