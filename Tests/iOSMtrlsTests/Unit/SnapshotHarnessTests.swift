import Foundation
import UIKit
import XCTest

/// Self-checks for the determinism pins the snapshot suite relies on.
@MainActor
final class SnapshotHarnessTests: XCTestCase {
    /// Preview code reads `Calendar.current`; it must agree with the pinned
    /// environment calendar's time zone or day markers would drift by machine.
    func testProcessTimeZoneIsPinned() {
        SnapshotProcess.pin()
        XCTAssertEqual(TimeZone.current.identifier, SnapshotClock.timeZone.identifier)
        XCTAssertEqual(Calendar.current.timeZone.identifier, SnapshotClock.timeZone.identifier)
    }

    /// Fixture dates sit in months already past, so `IMCalendar`'s wall-clock
    /// today ring can never appear in a reference image.
    func testFixtureDatesAreInPastMonths() {
        let calendar = SnapshotClock.calendar
        let thisMonth = calendar.dateInterval(of: .month, for: Date())!.start
        for date in [SnapshotClock.reference, SnapshotClock.date(2026, 2, 14), SnapshotClock.date(2025, 3, 31)] {
            XCTAssertLessThan(date, thisMonth)
        }
    }

    /// A new `UIDatePicker` reads the pinned reference date, not the wall
    /// clock. SwiftUI sizes a compact `DatePicker` for the date its
    /// `UIDatePicker` starts with, so a wall-clock start date would make the
    /// date pill's width — and whether "Jun 18, 2025" fits or falls back to
    /// "6/18/25" — depend on the day the suite runs.
    func testNewDatePickerStartsAtTheReferenceDate() {
        SnapshotProcess.pin()
        XCTAssertEqual(UIDatePicker().date, SnapshotClock.reference)
    }

    /// The shared session is offline: every request fails immediately.
    func testSharedSessionCannotReachTheNetwork() async {
        SnapshotProcess.pin()
        do {
            _ = try await URLSession.shared.data(from: URL(string: "https://example.com/avatar.png")!)
            XCTFail("request unexpectedly succeeded")
        } catch let error as URLError {
            XCTAssertEqual(error.code, .notConnectedToInternet)
        } catch {
            XCTFail("unexpected error \(error)")
        }
    }
}
