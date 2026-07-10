import Foundation
import iOSMtrls

/// Value types, derived helpers, and sample data for the Calendar scene. Pure
/// data — no views. All sample data is generated relative to `Date()` so the
/// demo always looks current; nothing is persisted, so it resets each launch.

// MARK: - Events

struct EventData: Identifiable, Equatable {
    let id: UUID
    var title: String
    var date: Date
    var location: String

    init(
        id: UUID = UUID(),
        title: String,
        date: Date,
        location: String = ""
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.location = location
    }

    /// Localized short time, e.g. "9:00 AM".
    var timeLabel: String {
        date.formatted(date: .omitted, time: .shortened)
    }
}

// MARK: - Calendar math + formatting

/// Shared `Calendar` and date helpers for the Calendar scene.
enum CalendarDates {
    static let calendar = Calendar.current

    static var startOfToday: Date { calendar.startOfDay(for: Date()) }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func isSameDay(_ a: Date, _ b: Date) -> Bool {
        calendar.isDate(a, inSameDayAs: b)
    }

    static func startOfMonth(_ date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }

    /// True when both dates fall in the same calendar month and year — the
    /// Calendar landing view's Today-tile disable test and the months
    /// picker's selected-row test.
    static func isSameMonth(_ a: Date, _ b: Date) -> Bool {
        calendar.isDate(a, equalTo: b, toGranularity: .month)
    }

    /// The calendar year of a date, e.g. 2026 — the months picker's year
    /// identity, section title, and scroll-anchor id.
    static func year(of date: Date) -> Int {
        calendar.component(.year, from: date)
    }

    /// The years the months picker lists: three back through three forward of
    /// the current year, inclusive (seven entries).
    static var pickerYears: [Int] {
        let current = calendar.component(.year, from: Date())
        return Array((current - 3)...(current + 3))
    }

    /// The twelve month-start dates of `year`, January through December — one
    /// per months-picker row under that year's section.
    static func monthsInYear(_ year: Int) -> [Date] {
        (1...12).compactMap { calendar.date(from: DateComponents(year: year, month: $0)) }
    }

    /// "July 2026" — the Calendar landing view's page-header title.
    static func monthTitle(_ month: Date) -> String {
        month.formatted(.dateTime.month(.wide).year())
    }

    /// "July" — the full month name, a months-picker row title.
    static func monthName(_ month: Date) -> String {
        month.formatted(.dateTime.month(.wide))
    }

    /// The Calendar view's inline-events section heading: "Today" for the
    /// current day, else the wide weekday with the abbreviated month and day
    /// (e.g. "Tuesday, Jul 7").
    static func dayHeading(for date: Date) -> String {
        if calendar.isDateInToday(date) { return "Today" }
        return date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    /// The month laid out as week rows: leading `nil`s pad the first week out
    /// to the calendar's `firstWeekday`, then one entry per day, then trailing
    /// `nil`s complete the last week. Count is always a multiple of 7; blank
    /// cells render empty (no adjacent-month spillover numbers).
    static func monthDayCells(for month: Date) -> [Date?] {
        let first = startOfMonth(month)
        guard let dayRange = calendar.range(of: .day, in: .month, for: first) else { return [] }
        let leading = (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
        var cells = [Date?](repeating: nil, count: leading)
        for offset in 0..<dayRange.count {
            cells.append(calendar.date(byAdding: .day, value: offset, to: first))
        }
        while cells.count % 7 != 0 { cells.append(nil) }
        return cells
    }

    /// Localized short weekday symbols rotated to the calendar's first weekday.
    static var orderedWeekdaySymbols: [String] {
        let symbols = calendar.shortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...]) + Array(symbols[..<first])
    }

    /// Events-per-day keyed by start of day — feeds the month grid's dots.
    static func eventCounts(for events: [EventData]) -> [Date: Int] {
        events.reduce(into: [:]) { counts, event in
            counts[startOfDay(event.date), default: 0] += 1
        }
    }

    /// A concrete time on the day `dayOffset` days from today.
    static func date(dayOffset: Int, hour: Int, minute: Int = 0) -> Date {
        let day = calendar.date(byAdding: .day, value: dayOffset, to: startOfToday) ?? Date()
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }
}

// MARK: - Sample data (relative to now)

/// Nineteen events keeping the computing-history flavor: clusters on today,
/// tomorrow, and this week, plus a scattering across ±2 months so
/// month-scrolling shows dots.
func calendarSampleEvents() -> [EventData] {
    [
        // Today
        EventData(title: "Stand-up", date: CalendarDates.date(dayOffset: 0, hour: 9), location: "Lab 4"),
        EventData(title: "Code review", date: CalendarDates.date(dayOffset: 0, hour: 10, minute: 30), location: "Conf B"),
        EventData(title: "Lunch with Grace", date: CalendarDates.date(dayOffset: 0, hour: 12, minute: 30), location: "Cafeteria"),
        EventData(title: "Relay inspection", date: CalendarDates.date(dayOffset: 0, hour: 15), location: "Machine room"),
        EventData(title: "Seminar prep", date: CalendarDates.date(dayOffset: 0, hour: 19, minute: 30), location: "Home study"),
        // Tomorrow
        EventData(title: "Punch-card audit", date: CalendarDates.date(dayOffset: 1, hour: 9, minute: 30), location: "Archive"),
        EventData(title: "Compiler working group", date: CalendarDates.date(dayOffset: 1, hour: 14), location: "Conf A"),
        EventData(title: "Dinner with the countess", date: CalendarDates.date(dayOffset: 1, hour: 18, minute: 30), location: "Analytical Society"),
        // This week
        EventData(title: "Difference engine demo", date: CalendarDates.date(dayOffset: 2, hour: 11), location: "Exhibit hall"),
        EventData(title: "Tape backup window", date: CalendarDates.date(dayOffset: 3, hour: 16), location: "Machine room"),
        EventData(title: "Chess against the engine", date: CalendarDates.date(dayOffset: 3, hour: 17, minute: 30), location: "Rec room"),
        EventData(title: "Colloquium: stored programs", date: CalendarDates.date(dayOffset: 5, hour: 13), location: "Lecture hall 2"),
        // Scattered back
        EventData(title: "Archive intake", date: CalendarDates.date(dayOffset: -45, hour: 10), location: "Records annex"),
        EventData(title: "Patent review", date: CalendarDates.date(dayOffset: -30, hour: 14, minute: 30), location: "Legal"),
        EventData(title: "Oscilloscope calibration", date: CalendarDates.date(dayOffset: -12, hour: 9), location: "Lab 4"),
        // Scattered forward
        EventData(title: "Conference keynote", date: CalendarDates.date(dayOffset: 10, hour: 9, minute: 30), location: "Convention hall"),
        EventData(title: "Lab open house", date: CalendarDates.date(dayOffset: 21, hour: 15), location: "Lab 4"),
        EventData(title: "Grant deadline review", date: CalendarDates.date(dayOffset: 40, hour: 11), location: "Office"),
        EventData(title: "Symposium dinner", date: CalendarDates.date(dayOffset: 55, hour: 19), location: "Faculty club"),
    ]
}
