import SwiftUI
import iOSMtrls

/// Value types, derived helpers, and sample data for the Calendar scene. Pure
/// data — no views. All sample data is generated relative to `Date()` so the
/// scene always looks current; nothing is persisted, so it resets each launch.

// MARK: - Calendars

/// The calendars an event can belong to, each with a fixed color that tints
/// its events' agenda dots (unless an event overrides it).
enum EventCalendar: String, CaseIterable, Identifiable {
    case home, work, family

    var id: Self { self }

    var title: String {
        switch self {
        case .home: "Home"
        case .work: "Work"
        case .family: "Family"
        }
    }

    var color: Color {
        switch self {
        case .home: IMTheme.Semantic.success
        case .work: IMTheme.Semantic.info
        case .family: .purple
        }
    }
}

// MARK: - Repeat and alert

/// How often an event repeats.
enum EventRepeat: String, CaseIterable, Identifiable {
    case never, daily, weekly, monthly

    var id: Self { self }

    var title: String {
        switch self {
        case .never: "Never"
        case .daily: "Every Day"
        case .weekly: "Every Week"
        case .monthly: "Every Month"
        }
    }
}

/// When an event alerts, relative to its start.
enum EventAlert: String, CaseIterable, Identifiable {
    case none, atTime, fiveMinutes, fifteenMinutes, oneHour

    var id: Self { self }

    var title: String {
        switch self {
        case .none: "None"
        case .atTime: "At time of event"
        case .fiveMinutes: "5 minutes before"
        case .fifteenMinutes: "15 minutes before"
        case .oneHour: "1 hour before"
        }
    }
}

// MARK: - Events

/// One calendar event. A timed event runs from `start` to `end`. An all-day
/// event covers every day from `start`'s day through `end`'s day, inclusive —
/// the times of day are kept but not shown, so turning All-day off can bring
/// them back.
struct EventData: Identifiable, Equatable {
    let id: UUID
    var title: String
    var start: Date
    var end: Date
    var isAllDay: Bool
    var location: String
    var calendar: EventCalendar
    /// A color for this event only; `nil` uses the calendar's color.
    var colorOverride: Color?
    var notes: String
    var repeatRule: EventRepeat
    var alert: EventAlert

    init(
        id: UUID = UUID(),
        title: String,
        start: Date,
        end: Date,
        isAllDay: Bool = false,
        location: String = "",
        calendar: EventCalendar,
        colorOverride: Color? = nil,
        notes: String = "",
        repeatRule: EventRepeat = .never,
        alert: EventAlert = .none
    ) {
        self.id = id
        self.title = title
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
        self.location = location
        self.calendar = calendar
        self.colorOverride = colorOverride
        self.notes = notes
        self.repeatRule = repeatRule
        self.alert = alert
    }

    /// The event's color: its own override, else its calendar's.
    var tint: Color { colorOverride ?? calendar.color }

    /// The first day the event touches (start of day).
    var firstDay: Date { CalendarDates.startOfDay(start) }

    /// The last day the event touches (start of day). A timed event that ends
    /// exactly at midnight doesn't spill into the next day.
    var lastDay: Date {
        let lastMoment = isAllDay ? end : end.addingTimeInterval(-1)
        return max(firstDay, CalendarDates.startOfDay(lastMoment))
    }

    /// True when the event falls on `day`.
    func occurs(on day: Date) -> Bool {
        (firstDay...lastDay).contains(CalendarDates.startOfDay(day))
    }

    /// "9:00 – 9:45 AM" (localized), or "All day".
    var timeLabel: String {
        if isAllDay { return "All day" }
        return (start..<max(start, end)).formatted(date: .omitted, time: .shortened)
    }

    /// The agenda's detail line: "9:00 – 9:45 AM · Room 4B", or the time
    /// alone when the event has no location.
    var agendaDetail: String {
        location.isEmpty ? timeLabel : "\(timeLabel) · \(location)"
    }
}

// MARK: - Agenda

/// One entry in a day's agenda: an event, the marker for the current time,
/// or — closing a compact agenda — the count of events it leaves out.
enum AgendaEntry: Identifiable {
    case event(EventData)
    case now(Date)
    case more(Int)

    enum ID: Hashable {
        case event(UUID)
        case now
        case more
    }

    var id: ID {
        switch self {
        case .event(let event): .event(event.id)
        case .now: .now
        case .more: .more
        }
    }

    /// The agenda for `day`: all-day events first, then timed events by
    /// start. When `day` is today and has at least one timed event, a `.now`
    /// entry sits at the current time — after the events that have started,
    /// before the ones still to come. It never holds a `.more` entry.
    static func agenda(for day: Date, events: [EventData], now: Date) -> [AgendaEntry] {
        let onDay = events.filter { $0.occurs(on: day) }
        let allDay = onDay.filter(\.isAllDay).sorted(by: startsFirst)
        let timed = onDay.filter { !$0.isAllDay }.sorted(by: startsFirst)

        var entries = allDay.map(AgendaEntry.event)
        guard CalendarDates.isSameDay(day, now), !timed.isEmpty else {
            return entries + timed.map(AgendaEntry.event)
        }
        let started = timed.prefix(while: { $0.start <= now })
        entries += started.map(AgendaEntry.event)
        entries.append(.now(now))
        entries += timed.dropFirst(started.count).map(AgendaEntry.event)
        return entries
    }

    /// The agenda for `day` cut short after its first `limit` events, then a
    /// `.more` entry counting the events left out. The now marker stays when
    /// it comes before the cut — among the kept events, or right after the
    /// last of them. A day with `limit` events or fewer is its whole agenda.
    static func compactAgenda(
        for day: Date,
        events: [EventData],
        now: Date,
        limit: Int
    ) -> [AgendaEntry] {
        let entries = agenda(for: day, events: events, now: now)
        let eventIndices = entries.indices.filter { index in
            if case .event = entries[index] { true } else { false }
        }
        guard eventIndices.count > limit else { return entries }
        let cut = eventIndices[limit]
        return Array(entries[..<cut]) + [.more(eventIndices.count - limit)]
    }

    /// Start order, then end, then title — so equal starts list stably.
    private static func startsFirst(_ a: EventData, _ b: EventData) -> Bool {
        if a.start != b.start { return a.start < b.start }
        if a.end != b.end { return a.end < b.end }
        return a.title < b.title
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
    /// picker's checkmark test.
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

    /// The Calendar view's agenda heading: "Today" for the current day, else
    /// the wide weekday with the abbreviated month and day (e.g. "Tuesday,
    /// Jul 7").
    static func dayHeading(for date: Date) -> String {
        if calendar.isDateInToday(date) { return "Today" }
        return date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    /// Events per day, keyed by start of day — feeds the month grid's dots.
    /// An event counts on every day it touches.
    static func eventCounts(for events: [EventData]) -> [Date: Int] {
        events.reduce(into: [:]) { counts, event in
            var day = event.firstDay
            while day <= event.lastDay {
                counts[day, default: 0] += 1
                guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
                day = next
            }
        }
    }

    /// A concrete time on the day `dayOffset` days from today.
    static func date(dayOffset: Int, hour: Int, minute: Int = 0) -> Date {
        let day = calendar.date(byAdding: .day, value: dayOffset, to: startOfToday) ?? Date()
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }
}

// MARK: - Sample data (relative to now)

/// A timed sample event on the day `dayOffset` days from today, starting at
/// `hour:minute` and running `minutes` long.
private func timedEvent(
    _ title: String,
    dayOffset: Int,
    hour: Int,
    minute: Int = 0,
    minutes: Int,
    location: String = "",
    calendar: EventCalendar,
    colorOverride: Color? = nil,
    notes: String = "",
    alert: EventAlert = .none
) -> EventData {
    let start = CalendarDates.date(dayOffset: dayOffset, hour: hour, minute: minute)
    return EventData(
        title: title,
        start: start,
        end: start.addingTimeInterval(TimeInterval(minutes * 60)),
        location: location,
        calendar: calendar,
        colorOverride: colorOverride,
        notes: notes,
        alert: alert
    )
}

/// A one-day all-day sample event on the day `dayOffset` days from today.
private func allDayEvent(
    _ title: String,
    dayOffset: Int,
    location: String = "",
    calendar: EventCalendar,
    notes: String = ""
) -> EventData {
    let day = CalendarDates.date(dayOffset: dayOffset, hour: 0)
    return EventData(
        title: title,
        start: day,
        end: day,
        isAllDay: true,
        location: location,
        calendar: calendar,
        notes: notes
    )
}

/// Twenty-six events across the Home, Work, and Family calendars: a full
/// today (an all-day birthday plus a morning-to-night spread of timed events,
/// so the now marker lands between them at most hours), clusters on
/// tomorrow and the rest of the week, and a scattering across ±2 months so
/// paging months shows dots.
func calendarSampleEvents() -> [EventData] {
    [
        // Today
        allDayEvent("Dad's birthday", dayOffset: 0, calendar: .family,
                    notes: "Call before 10 — he's out on the course after that."),
        timedEvent("Morning run", dayOffset: 0, hour: 7, minutes: 45,
                   location: "Riverside loop", calendar: .home),
        timedEvent("Stand-up", dayOffset: 0, hour: 9, minute: 30, minutes: 30,
                   location: "Video call", calendar: .work, alert: .fiveMinutes),
        timedEvent("Design review", dayOffset: 0, hour: 11, minutes: 60,
                   location: "Room 4B", calendar: .work,
                   notes: "Walk through the new sign-up flow. Bring the onboarding numbers.",
                   alert: .fifteenMinutes),
        timedEvent("Lunch with Priya", dayOffset: 0, hour: 12, minute: 30, minutes: 60,
                   location: "Juniper Café", calendar: .home),
        timedEvent("Pick up Leo from soccer", dayOffset: 0, hour: 17, minute: 15, minutes: 30,
                   location: "Riverside Fields", calendar: .family),
        timedEvent("Birthday dinner for Dad", dayOffset: 0, hour: 19, minutes: 90,
                   location: "Rosa's Trattoria", calendar: .family,
                   notes: "Table for six. The cake is picked up at 6:30.", alert: .oneHour),
        timedEvent("Call with the Tokyo team", dayOffset: 0, hour: 21, minute: 30, minutes: 30,
                   location: "Video call", calendar: .work),
        // Tomorrow
        timedEvent("Farmers market", dayOffset: 1, hour: 9, minutes: 60,
                   location: "Market Square", calendar: .home),
        timedEvent("Roadmap planning", dayOffset: 1, hour: 13, minutes: 90,
                   location: "Room 2A", calendar: .work, alert: .fifteenMinutes),
        timedEvent("Dinner with Hannah and Theo", dayOffset: 1, hour: 18, minute: 30, minutes: 90,
                   location: "Lark & Vine", calendar: .home),
        // This week
        timedEvent("Customer interview", dayOffset: 2, hour: 10, minutes: 45,
                   location: "Video call", calendar: .work,
                   notes: "Ask how they export reports today.", alert: .fifteenMinutes),
        timedEvent("Parent–teacher conference", dayOffset: 2, hour: 16, minutes: 30,
                   location: "Lincoln Elementary", calendar: .family),
        allDayEvent("Day trip to Half Moon Bay", dayOffset: 3, calendar: .home,
                    notes: "Leave by 8. Pack lunch and jackets."),
        timedEvent("Car service", dayOffset: 4, hour: 8, minutes: 60,
                   location: "Bayside Auto", calendar: .home,
                   notes: "Ask about the rattle in the rear door.", alert: .oneHour),
        timedEvent("Team lunch", dayOffset: 5, hour: 12, minutes: 60,
                   location: "Noodle Bar", calendar: .work),
        timedEvent("Leo's piano recital", dayOffset: 5, hour: 18, minute: 30, minutes: 60,
                   location: "Community Music Center", calendar: .family),
        // Scattered back
        timedEvent("Annual checkup", dayOffset: -45, hour: 10, minutes: 45,
                   location: "Dr. Patel's office", calendar: .home),
        timedEvent("Quarterly review", dayOffset: -30, hour: 14, minute: 30, minutes: 60,
                   location: "Board room", calendar: .work),
        allDayEvent("Emma's birthday", dayOffset: -20, calendar: .family),
        timedEvent("Flu shot", dayOffset: -12, hour: 9, minutes: 30,
                   location: "Corner Pharmacy", calendar: .home),
        // Scattered forward
        timedEvent("Conference keynote", dayOffset: 10, hour: 9, minute: 30, minutes: 60,
                   location: "Convention Center, Hall B", calendar: .work),
        allDayEvent("Grandma's birthday", dayOffset: 14, calendar: .family),
        timedEvent("School open house", dayOffset: 21, hour: 15, minutes: 60,
                   location: "Lincoln Elementary", calendar: .family),
        timedEvent("Performance reviews", dayOffset: 40, hour: 11, minutes: 60,
                   location: "Room 4B", calendar: .work),
        timedEvent("Anniversary dinner", dayOffset: 55, hour: 19, minutes: 90,
                   location: "Lark & Vine", calendar: .home, colorOverride: .pink),
    ]
}
