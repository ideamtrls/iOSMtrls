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

    private func block(_ id: Int, _ height: CGFloat) -> Block {
        Block(id: id, height: height)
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

/// A card of a fixed height, so the list's own height is plain arithmetic.
private struct Block: Identifiable {
    let id: Int
    let height: CGFloat
}

/// The list in a `ScrollView`, as a page holds it, with its laid-out size
/// recorded on the list itself (under any frame the page gives it).
private struct ListPage: View {
    let blocks: [Block]
    let scrollDisabled: Bool
    let frameHeight: CGFloat?
    let recorder: GeometryRecorder

    var body: some View {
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
            Color.clear.frame(height: block.height)
        }
        if scrollDisabled {
            cards.scrollDisabled(true)
        } else {
            cards
        }
    }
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
    private let host: UIHostingController<ListPage>

    init(_ blocks: [Block], scrollDisabled: Bool, frameHeight: CGFloat? = nil) {
        self.scrollDisabled = scrollDisabled
        self.frameHeight = frameHeight
        host = UIHostingController(rootView: ListPage(
            blocks: blocks, scrollDisabled: scrollDisabled, frameHeight: frameHeight, recorder: recorder
        ))
        render()
    }

    /// The list's laid-out height.
    var height: CGFloat? { recorder.size?.height }

    var collectionView: UICollectionView? { host.view.firstSubview(of: UICollectionView.self) }

    func show(_ blocks: [Block]) {
        host.rootView = ListPage(
            blocks: blocks, scrollDisabled: scrollDisabled, frameHeight: frameHeight, recorder: recorder
        )
        render()
    }

    private func render() {
        let rendered = XCTestExpectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        _ = XCTWaiter.wait(for: [rendered], timeout: 10)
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
