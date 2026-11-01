import XCTest
@testable import iOSMtrls

/// The bound card stack's index math: which cards draw, where a step goes,
/// and how a change between two windows reads.
final class CardStackWindowTests: XCTestCase {
    func testWindowStartsAtTheIndex() {
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 1, visibleDepth: 3, wraps: false), [1, 2, 3])
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 3, visibleDepth: 3, wraps: false), [3])
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 9, visibleDepth: 3, wraps: false), [3])
        XCTAssertEqual(IMCardStackWindow.indices(count: 0, currentIndex: 0, visibleDepth: 3, wraps: true), [])
    }

    func testWrappingWindowNeverRepeatsACard() {
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 3, visibleDepth: 3, wraps: true), [3, 0, 1])
        XCTAssertEqual(IMCardStackWindow.indices(count: 2, currentIndex: 1, visibleDepth: 3, wraps: true), [1, 0])
        XCTAssertEqual(IMCardStackWindow.indices(count: 1, currentIndex: 0, visibleDepth: 3, wraps: true), [0])
    }

    func testStepsStopAtTheEndsUnlessWrapping() {
        XCTAssertNil(IMCardStackWindow.next(after: 3, count: 4, wraps: false))
        XCTAssertEqual(IMCardStackWindow.next(after: 3, count: 4, wraps: true), 0)
        XCTAssertNil(IMCardStackWindow.next(after: 0, count: 1, wraps: true))
        XCTAssertNil(IMCardStackWindow.previous(before: 0, count: 4, wraps: false))
        XCTAssertEqual(IMCardStackWindow.previous(before: 0, count: 4, wraps: true), 3)
    }

    func testStepReadsTheWindows() {
        XCTAssertEqual(IMCardStackStep.between(["a", "b", "c"], ["b", "c", "d"], preferBack: false), .forward)
        XCTAssertEqual(IMCardStackStep.between(["b", "c", "d"], ["a", "b", "c"], preferBack: false), .back)
        XCTAssertEqual(IMCardStackStep.between(["c", "d"], ["d"], preferBack: false), .forward)
        XCTAssertEqual(IMCardStackStep.between(["d"], ["c", "d"], preferBack: false), .back)
        XCTAssertEqual(IMCardStackStep.between(["a", "b", "c"], ["a", "c", "b"], preferBack: false), .other)
        XCTAssertEqual(IMCardStackStep.between(["a", "b"], ["b", "a"], preferBack: true), .back)
        XCTAssertEqual(IMCardStackStep.between(["a", "b"], ["b", "a"], preferBack: false), .forward)
    }
}
