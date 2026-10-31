import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `IMReorderableCardList.Coordinator` — the diffable-data-source id rebuild
/// that keeps the collection view in step with the bound `items`.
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

    // MARK: Harness

    @MainActor
    private final class Harness {
        let collectionView: UICollectionView
        let coordinator: IMReorderableCardList<Task, Int, Text>.Coordinator

        init(items: [Task]) {
            let layout = UICollectionViewCompositionalLayout.list(using: .init(appearance: .plain))
            collectionView = UICollectionView(frame: CGRect(x: 0, y: 0, width: 390, height: 800), collectionViewLayout: layout)
            let list = IMReorderableCardList(items: .constant(items), id: \.id) { Text($0.title) }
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
