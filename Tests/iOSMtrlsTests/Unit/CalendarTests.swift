import SwiftUI
import XCTest
@testable import iOSMtrls

/// The call shapes `IMCalendar` takes: month and selection alone, a lone
/// trailing closure as `markers`, and the full form with the optional
/// long-press action last. A regression in the parameter list stops this
/// file compiling; the assertions pin which slot each closure landed in.
@MainActor
final class CalendarTests: XCTestCase {
    private let day = SnapshotClock.date(2025, 6, 18)

    func testMonthAndSelectionAlone() {
        let calendar = IMCalendar(month: day, selection: .constant(day))
        XCTAssertEqual(calendar.markers(day), 0)
        XCTAssertNil(calendar.onLongPress)
    }

    func testLoneTrailingClosureIsMarkers() {
        let calendar = IMCalendar(month: day, selection: .constant(day)) { _ in 2 }
        XCTAssertEqual(calendar.markers(day), 2)
        XCTAssertNil(calendar.onLongPress)
    }

    func testLongPressComesLast() {
        var held: [Date] = []
        let calendar = IMCalendar(
            month: day,
            selection: .constant(day),
            markers: { _ in 1 },
            onLongPress: { held.append($0) }
        )
        calendar.onLongPress?(day)
        XCTAssertEqual(calendar.markers(day), 1)
        XCTAssertEqual(held, [day])
    }
}
