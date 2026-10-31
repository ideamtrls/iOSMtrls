import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMCalendar`'s private month-cell math (leading blanks from the calendar's
/// `firstWeekday`, one cell per day, padding to whole weeks), observed through
/// the grid's laid-out height: every extra week row adds exactly one cell
/// height (44) plus the row spacing (`spacing.xs` = 4), independent of fonts.
@MainActor
final class CalendarMonthTests: XCTestCase {
    private static let rowPitch: CGFloat = 44 + IMTheme.Spacing.xs

    private static let sundayFirst = SnapshotClock.calendar  // en_US: firstWeekday 1
    private static var mondayFirst: Calendar {
        var calendar = SnapshotClock.calendar
        calendar.firstWeekday = 2
        return calendar
    }

    func testFixtureCalendarsStartWhereExpected() {
        XCTAssertEqual(Self.sundayFirst.firstWeekday, 1)
        XCTAssertEqual(Self.mondayFirst.firstWeekday, 2)
    }

    func testRowCountFollowsLeadingBlanksAndMonthLength() {
        // Feb 2026: starts Sunday, 28 days → 4 rows.
        let four = height(SnapshotClock.date(2026, 2, 10), Self.sundayFirst)
        // Jun 2025: starts Sunday, 30 days → 5 rows.
        let five = height(SnapshotClock.date(2025, 6, 10), Self.sundayFirst)
        // Aug 2025: starts Friday (5 blanks), 31 days → 6 rows.
        let six = height(SnapshotClock.date(2025, 8, 10), Self.sundayFirst)
        XCTAssertEqual(five - four, Self.rowPitch)
        XCTAssertEqual(six - five, Self.rowPitch)
    }

    func testFirstWeekdayShiftsLeadingBlanks() {
        // A Sunday-starting month gains six leading blanks on a Monday-first
        // calendar: Feb 2026 goes 4 → 5 rows, Jun 2025 goes 5 → 6 rows.
        let feb = SnapshotClock.date(2026, 2, 10)
        let jun = SnapshotClock.date(2025, 6, 10)
        XCTAssertEqual(height(feb, Self.mondayFirst) - height(feb, Self.sundayFirst), Self.rowPitch)
        XCTAssertEqual(height(jun, Self.mondayFirst) - height(jun, Self.sundayFirst), Self.rowPitch)
    }

    func testAnyDateWithinTheMonthShowsThatMonth() {
        let first = height(SnapshotClock.date(2026, 2, 1, hour: 0), Self.sundayFirst)
        let middle = height(SnapshotClock.date(2026, 2, 14), Self.sundayFirst)
        let last = height(SnapshotClock.date(2026, 2, 28, hour: 23, minute: 59), Self.sundayFirst)
        XCTAssertEqual(first, middle)
        XCTAssertEqual(last, middle)
        // One minute later is March 2026 (starts Sunday, 31 days → 5 rows).
        let march = height(SnapshotClock.date(2026, 3, 1, hour: 0, minute: 0), Self.sundayFirst)
        XCTAssertEqual(march - middle, Self.rowPitch)
    }

    func testMonthIsResolvedInTheEnvironmentCalendarsTimeZone() {
        // 2026-03-01 03:00 UTC is still 28 Feb (22:00) in New York.
        let instant = Date(timeIntervalSince1970: 1_772_334_000)
        var utc = Self.sundayFirst
        utc.timeZone = TimeZone(identifier: "UTC")!
        XCTAssertEqual(utc.component(.month, from: instant), 3)
        XCTAssertEqual(Self.sundayFirst.component(.month, from: instant), 2)

        // February (4 rows) in New York, March (5 rows) in UTC.
        XCTAssertEqual(height(instant, utc) - height(instant, Self.sundayFirst), Self.rowPitch)
    }

    // MARK: Harness

    private func height(_ month: Date, _ calendar: Calendar, file: StaticString = #filePath, line: UInt = #line) -> CGFloat {
        let recorder = GeometryRecorder()
        let view = IMCalendar(month: month, selection: .constant(month))
            .recordSize(into: recorder)
            .environment(\.calendar, calendar)
            .environment(\.locale, SnapshotClock.locale)
            .frame(width: 390)
        performLayout(of: view, width: 390)
        guard let size = recorder.size else {
            XCTFail("calendar was never laid out", file: file, line: line)
            return 0
        }
        return size.height
    }
}
