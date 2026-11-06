import Foundation
import XCTest

/// Self-checks for the determinism pins the hosted-view tests rely on.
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
    /// today circle can never appear in a rendered calendar.
    func testFixtureDatesAreInPastMonths() {
        let calendar = SnapshotClock.calendar
        let thisMonth = calendar.dateInterval(of: .month, for: Date())!.start
        for date in [SnapshotClock.reference, SnapshotClock.date(2026, 2, 14), SnapshotClock.date(2025, 3, 31)] {
            XCTAssertLessThan(date, thisMonth)
        }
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
