import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// Art rows in a `LazyVStack`, scrolled in swift-snapshot-testing's
/// off-screen window: only the rows on screen report, in page order and in
/// the scroll content's coordinates, each under its own identity while it
/// stays laid out, and a row scrolled away and back reports again. (What the
/// layer draws from them is `ArtWashTests`.)
@MainActor
final class LazyArtRowsTests: XCTestCase {
    func testRowsOnScreenReportFromALazyStack() throws {
        let log = RowLog()
        let host = WindowKeepingHost(rootView: Feed(log: log))
        let rendered = XCTestExpectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        _ = XCTWaiter.wait(for: [rendered], timeout: 10)
        let window = try XCTUnwrap(host.window, "the off-screen window never took the feed")
        window.rootViewController = host
        let scroll = try XCTUnwrap(host.view.firstScrollView, "no scroll view")

        func rows(at offset: CGFloat) -> [(id: UUID, frame: CGRect)] {
            scroll.setContentOffset(CGPoint(x: 0, y: offset), animated: false)
            host.view.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
            host.view.layoutIfNeeded()
            return log.rows
        }

        let deep = rows(at: 6000)
        let screen = 6000...(6000 + scroll.bounds.height)
        XCTAssertFalse(deep.isEmpty, "no rows reported")
        XCTAssertLessThan(deep.count, 20, "the stack laid out rows off screen")
        XCTAssertTrue(deep.allSatisfy { $0.frame.maxY > screen.lowerBound && $0.frame.minY < screen.upperBound }, "a row off screen reported")
        XCTAssertEqual(deep.map(\.frame.minY), deep.map(\.frame.minY).sorted(), "rows out of page order")
        XCTAssertLessThanOrEqual(deep.first?.frame.minY ?? .infinity, screen.lowerBound, "the screen's top row is missing")
        XCTAssertGreaterThanOrEqual(deep.last?.frame.maxY ?? 0, screen.upperBound, "the screen's bottom row is missing")

        // A short scroll keeps the rows still on screen under their ids.
        let nudged = rows(at: 6100)
        let kept = deep.filter { row in nudged.contains { $0.frame == row.frame } }
        XCTAssertFalse(kept.isEmpty)
        XCTAssertTrue(kept.allSatisfy { row in nudged.contains { $0.frame == row.frame && $0.id == row.id } }, "a row changed identity while laid out")

        // Away and back: the same rows report again, at the same places.
        XCTAssertFalse(rows(at: 0).contains { $0.frame.minY >= 6000 })
        XCTAssertEqual(rows(at: 6000).map(\.frame), deep.map(\.frame))
    }
}

private final class RowLog {
    var rows: [(id: UUID, frame: CGRect)] = []
}

/// 200 art rows in a lazy stack, recording what `imArtRows()` is handed.
private struct Feed: View {
    let log: RowLog

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(0..<200, id: \.self) { index in
                    Color.clear
                        .frame(height: 64)
                        .imArtRow { index.isMultiple(of: 2) ? Color.black : .white }
                }
            }
            .imArtRows()
            .backgroundPreferenceValue(IMArtRowsKey.self) { rows in
                GeometryReader { proxy in
                    let _ = log.rows = rows.map { ($0.id, proxy[$0.bounds]) }
                    Color.clear
                }
            }
        }
    }
}

/// A hosting controller that remembers the off-screen window it was shown in.
private final class WindowKeepingHost<Content: View>: UIHostingController<Content> {
    private(set) var window: UIWindow?

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        window = view.window
    }
}

private extension UIView {
    var firstScrollView: UIScrollView? {
        if let scroll = self as? UIScrollView { return scroll }
        return subviews.lazy.compactMap(\.firstScrollView).first
    }
}
