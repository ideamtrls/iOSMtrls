import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `IMReorderableCardList.Coordinator` — the diffable-data-source id rebuild
/// that keeps the collection view in step with the bound `items` — and the
/// list's size: with scrolling off it takes its cards' height, otherwise it
/// fills its frame.
///
/// The drop write-back (`reorderingHandlers.didReorder`) is not covered: it
/// only fires from a real drag session and takes a
/// `NSDiffableDataSourceTransaction`, which has no public initializer.
@MainActor
final class ReorderableCardListTests: XCTestCase {
    private struct Task: Identifiable, Equatable {
        let id: Int
        var title: String
    }

    private let initial = [
        Task(id: 1, title: "One"),
        Task(id: 2, title: "Two"),
        Task(id: 3, title: "Three"),
        Task(id: 4, title: "Four"),
    ]

    func testInitialSnapshotListsItemIDsInOrder() {
        let harness = Harness(items: initial)
        XCTAssertEqual(harness.identifiers, [1, 2, 3, 4])
        XCTAssertEqual(harness.collectionView.numberOfItems(inSection: 0), 4)
    }

    func testReorderRebuildsIDsInNewOrder() {
        let harness = Harness(items: initial)
        harness.update([initial[2], initial[0], initial[3], initial[1]])
        XCTAssertEqual(harness.identifiers, [3, 1, 4, 2])
    }

    func testInsertAndRemoveRebuildIDs() {
        let harness = Harness(items: initial)
        harness.update([initial[0], initial[2], Task(id: 9, title: "Nine")])
        XCTAssertEqual(harness.identifiers, [1, 3, 9])
        harness.update([])
        XCTAssertEqual(harness.identifiers, [])
    }

    func testFieldEditKeepsIDsAndOrder() {
        let harness = Harness(items: initial)
        var edited = initial
        edited[1].title = "Two (edited)"
        harness.update(edited)
        XCTAssertEqual(harness.identifiers, [1, 2, 3, 4])
    }

    // MARK: Sizing

    func testScrollDisabledListTakesItsCardsHeight() throws {
        let hosted = HostedList([block(1, 60), block(2, 100), block(3, 60)], scrollDisabled: true)
        let height = try XCTUnwrap(hosted.height, "the list was never laid out")
        XCTAssertEqual(height, 220 + 6 * IMTheme.Spacing.xs, accuracy: 0.5)
        let collectionView = try XCTUnwrap(hosted.collectionView, "no hosted collection view")
        XCTAssertFalse(collectionView.isScrollEnabled)
    }

    func testScrollDisabledListFollowsItsItems() throws {
        let hosted = HostedList([block(1, 60), block(2, 100), block(3, 60)], scrollDisabled: true)
        hosted.show([block(1, 60), block(3, 60)])
        let height = try XCTUnwrap(hosted.height, "the list was never laid out")
        XCTAssertEqual(height, 120 + 4 * IMTheme.Spacing.xs, accuracy: 0.5)
    }

    func testScrollingListFillsItsFrame() throws {
        let hosted = HostedList([block(1, 60), block(2, 100), block(3, 60)], scrollDisabled: false, frameHeight: 300)
        let height = try XCTUnwrap(hosted.height, "the list was never laid out")
        XCTAssertEqual(height, 300, accuracy: 0.5)
        let collectionView = try XCTUnwrap(hosted.collectionView, "no hosted collection view")
        XCTAssertTrue(collectionView.isScrollEnabled)
    }

    /// At a large text size the list is as tall as its cards are laid out —
    /// on its first layout pass too, before the collection view has realized
    /// a cell — so its measuring runs at the list's text size, not the
    /// sizing cell's own.
    func testScrollDisabledListMeasuresAtItsTextSize() throws {
        let cards = [
            card(1, "Write the release notes for the beta"),
            card(2, "Review the design tokens with the team"),
            card(3, "Profile the launch path"),
        ]
        let hosted = HostedList(cards, scrollDisabled: true, textSize: .accessibility2)
        let collectionView = try XCTUnwrap(hosted.collectionView, "no hosted collection view")
        XCTAssertEqual(collectionView.traitCollection.preferredContentSizeCategory, .accessibilityLarge)
        let contentHeight = collectionView.contentSize.height
        let height = try XCTUnwrap(hosted.height, "the list was never laid out")
        XCTAssertEqual(height, contentHeight, accuracy: 0.5)
        for laidOut in hosted.heights {
            XCTAssertEqual(laidOut, contentHeight, accuracy: 0.5, "a layout pass at a height the cards don't have")
        }
        // The larger text really reached the cards: the same list at the
        // default size is shorter.
        let regularHeight = try XCTUnwrap(HostedList(cards, scrollDisabled: true).height, "the list was never laid out")
        XCTAssertGreaterThan(height, regularHeight)
    }

    func testScrollDisabledListMeasuresUnderATokenOverride() throws {
        // `IMListCard` stacks its content `spacing.sm` apart, so this override
        // makes each card taller. It reaches the cards through the environment,
        // and the height the list reports has to count it too.
        let plain = try hostedCardHeights { $0 }
        let retuned = try hostedCardHeights { $0.imTokens { $0.spacing.sm = 60 } }
        XCTAssertGreaterThan(retuned.realized, plain.realized, "the override never reached the cards")
        XCTAssertEqual(retuned.reported, retuned.realized, accuracy: 0.5)
    }

    func testScrollDisabledListMeasuresUnderAnInheritedSurfaceStyle() throws {
        // A card with explicit padding skips that padding under `.flat`, so
        // the cards are shorter here than on the page, and the height the
        // list reports has to follow them.
        let page = try hostedCardHeights(cardPadding: .imBlock) { $0 }
        let flat = try hostedCardHeights(cardPadding: .imBlock) { $0.imSurfaceStyle(.flat) }
        XCTAssertLessThan(flat.realized, page.realized, "the style never reached the cards")
        XCTAssertEqual(flat.reported, flat.realized, accuracy: 0.5)
    }

    /// A realized card reads what the list sits on and the app's setting
    /// from around the list, so a surface in it takes the look the list's
    /// place gives it: frosted over art in a frosted app.
    func testRealizedCardsReadTheListsSurfaceAndSetting() {
        let background = BackgroundProbe()
        let look = LookProbe()
        let host = UIHostingController(rootView:
            IMReorderableCardList(.constant(Array(SampleItem.stories.prefix(2)))) { _ in
                VStack {
                    BackgroundProbeView(probe: background)
                    LookProbeView(probe: look)
                }
            }
            .imContentBackground(.art(.dark))
            .imTokens { $0.surfaceFill = .frosted }
        )
        renderInOffScreenWindow(host)
        XCTAssertEqual(background.background, .art(.dark))
        XCTAssertEqual(look.look, .frosted)
    }

    /// The height the list reports for `StackedCards` under whatever `wrap`
    /// puts around it, and the height its cards really take.
    private func hostedCardHeights<Page: View>(
        cardPadding: EdgeInsets? = nil,
        around wrap: (StackedCards) -> Page
    ) throws -> (reported: CGFloat, realized: CGFloat) {
        let recorder = GeometryRecorder()
        let host = UIHostingController(rootView: ScrollView {
            wrap(StackedCards(cardPadding: cardPadding, recorder: recorder))
        })
        renderInOffScreenWindow(host)
        let reported = try XCTUnwrap(recorder.size?.height, "the list was never laid out")
        let collectionView = try XCTUnwrap(host.view.firstSubview(of: UICollectionView.self), "no hosted collection view")
        return (reported, collectionView.contentSize.height)
    }

    private func block(_ id: Int, _ height: CGFloat) -> Block {
        Block(id: id, height: height)
    }

    private func card(_ id: Int, _ text: String) -> Block {
        Block(id: id, height: 0, text: text)
    }

    // MARK: Harness

    @MainActor
    private final class Harness {
        let collectionView: UICollectionView
        let coordinator: IMReorderableCardList<Task, Int, Text>.Coordinator

        init(items: [Task]) {
            let layout = UICollectionViewCompositionalLayout.list(using: .init(appearance: .plain))
            collectionView = UICollectionView(frame: CGRect(x: 0, y: 0, width: 390, height: 800), collectionViewLayout: layout)
            let list = IMReorderableCardList(.constant(items), id: \.id) { Text($0.title) }
            coordinator = list.makeCoordinator()
            coordinator.attach(to: collectionView)
            coordinator.applySnapshot(animated: false)
        }

        var identifiers: [Int] {
            (collectionView.dataSource as? UICollectionViewDiffableDataSource<Int, Int>)?
                .snapshot().itemIdentifiers ?? [-1]
        }

        func update(_ items: [Task]) {
            coordinator.update(items: items, content: { Text($0.title) }, tokens: .standard)
        }
    }
}

/// A card of a fixed height, so the list's own height is plain arithmetic —
/// or, given `text`, a headline that wraps and grows with the text size.
private struct Block: Identifiable {
    let id: Int
    let height: CGFloat
    var text: String?
}

/// The list in a `ScrollView`, as a page holds it, with its laid-out size
/// recorded on the list itself (under any frame the page gives it).
private struct ListPage: View {
    let blocks: [Block]
    let scrollDisabled: Bool
    let frameHeight: CGFloat?
    let textSize: DynamicTypeSize?
    let recorder: GeometryRecorder

    var body: some View {
        if let textSize {
            page.dynamicTypeSize(textSize)
        } else {
            page
        }
    }

    private var page: some View {
        ScrollView {
            if let frameHeight {
                list.recordSize(into: recorder).frame(height: frameHeight)
            } else {
                list.recordSize(into: recorder)
            }
        }
    }

    @ViewBuilder
    private var list: some View {
        let cards = IMReorderableCardList(.constant(blocks)) { block in
            if let text = block.text {
                Text(text)
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Color.clear.frame(height: block.height)
            }
        }
        if scrollDisabled {
            cards.scrollDisabled(true)
        } else {
            cards
        }
    }
}

/// Two `IMListCard`s, whose height reads the tokens and the surface style, in
/// a list with scrolling off, with its laid-out size recorded on the list.
private struct StackedCards: View {
    let cardPadding: EdgeInsets?
    let recorder: GeometryRecorder

    var body: some View {
        IMReorderableCardList(.constant([Block(id: 1, height: 0), Block(id: 2, height: 0)])) { _ in
            IMListCard(padding: cardPadding) {
                Text("One")
                Text("Two")
            }
        }
        .scrollDisabled(true)
        .recordSize(into: recorder)
    }
}

/// Renders `host` once in swift-snapshot-testing's off-screen window.
@MainActor
private func renderInOffScreenWindow(_ host: UIViewController) {
    let rendered = XCTestExpectation(description: "rendered")
    Snapshotting<UIViewController, UIImage>
        .image(on: SnapshotDevice.config)
        .snapshot(host)
        .run { _ in rendered.fulfill() }
    _ = XCTWaiter.wait(for: [rendered], timeout: 10)
}

/// `ListPage` hosted 402 pt wide in swift-snapshot-testing's off-screen
/// window — the list's `UICollectionView` lays out only in a window, and the
/// tests run hostless — re-rendered in place by `show(_:)`, so the list
/// updates rather than rebuilds.
@MainActor
private final class HostedList {
    private let recorder = GeometryRecorder()
    private let scrollDisabled: Bool
    private let frameHeight: CGFloat?
    private let textSize: DynamicTypeSize?
    private let host: UIHostingController<ListPage>

    init(_ blocks: [Block], scrollDisabled: Bool, frameHeight: CGFloat? = nil, textSize: DynamicTypeSize? = nil) {
        self.scrollDisabled = scrollDisabled
        self.frameHeight = frameHeight
        self.textSize = textSize
        host = UIHostingController(rootView: ListPage(
            blocks: blocks, scrollDisabled: scrollDisabled, frameHeight: frameHeight, textSize: textSize, recorder: recorder
        ))
        render()
    }

    /// The list's laid-out height.
    var height: CGFloat? { recorder.size?.height }

    /// Every height the list was laid out at, first pass first.
    var heights: [CGFloat] { recorder.sizes.map(\.height) }

    var collectionView: UICollectionView? { host.view.firstSubview(of: UICollectionView.self) }

    func show(_ blocks: [Block]) {
        host.rootView = ListPage(
            blocks: blocks, scrollDisabled: scrollDisabled, frameHeight: frameHeight, textSize: textSize, recorder: recorder
        )
        render()
    }

    private func render() {
        renderInOffScreenWindow(host)
    }
}

private extension UIView {
    func firstSubview<T: UIView>(of type: T.Type) -> T? {
        for subview in subviews {
            if let match = subview as? T ?? subview.firstSubview(of: type) { return match }
        }
        return nil
    }
}
