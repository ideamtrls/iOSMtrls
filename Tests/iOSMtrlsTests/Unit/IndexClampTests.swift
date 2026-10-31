import XCTest
@testable import iOSMtrls

/// `imClampIndex` — the shared guard `IMCarousel` and `IMPageIndicator` use so
/// an out-of-range binding never draws an empty strip.
final class IndexClampTests: XCTestCase {
    func testInRangeIndexIsUnchanged() {
        for index in 0..<5 {
            XCTAssertEqual(imClampIndex(index, count: 5), index)
        }
    }

    func testNegativeIndexPinsToFirst() {
        XCTAssertEqual(imClampIndex(-1, count: 5), 0)
        XCTAssertEqual(imClampIndex(-100, count: 5), 0)
    }

    func testIndexPastEndPinsToLast() {
        XCTAssertEqual(imClampIndex(5, count: 5), 4)
        XCTAssertEqual(imClampIndex(99, count: 5), 4)
    }

    func testSingleItemAlwaysClampsToZero() {
        for index in [-3, 0, 1, 7] {
            XCTAssertEqual(imClampIndex(index, count: 1), 0)
        }
    }

    func testEmptyOrNegativeCountCollapsesToZero() {
        for index in [-1, 0, 1, 42] {
            XCTAssertEqual(imClampIndex(index, count: 0), 0)
            XCTAssertEqual(imClampIndex(index, count: -3), 0)
        }
    }

    func testExtremeIndicesDoNotTrap() {
        XCTAssertEqual(imClampIndex(.min, count: 3), 0)
        XCTAssertEqual(imClampIndex(.max, count: 3), 2)
        XCTAssertEqual(imClampIndex(.max, count: .max), .max - 1)
    }
}
