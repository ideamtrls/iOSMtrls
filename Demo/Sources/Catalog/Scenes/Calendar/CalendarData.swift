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

/// One calendar event, running from `start` to `end` and covering every day
/// from `start`'s day through the day it ends — or the day before, when it
/// ends exactly at midnight. An all-day event keeps its times of day but
/// doesn't show them, so turning All-day off can bring them back.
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

    /// The last day the event touches (start of day). An event that ends
    /// exactly at midnight doesn't spill into the next day.
    var lastDay: Date {
        max(firstDay, CalendarDates.startOfDay(end.addingTimeInterval(-1)))
    }

    /// True when the event, or one of its repeats, falls on `day`.
    func occurs(on day: Date) -> Bool {
        occurrence(on: day) != nil
    }

    /// The occurrence that falls on `day`: this event itself, or — when it
    /// repeats — a copy with the same `id` shifted to the repeat that touches
    /// `day`. A repeat is the whole event moved by whole periods from its own
    /// start (days, weeks of seven days, or months, counted by `Calendar`, so
    /// times of day hold across daylight saving). Repeats have no end and
    /// never come before the first occurrence. A monthly event skips a month
    /// that lacks its day number, the 31st in June for one. When occurrences
    /// overlap, the latest to start wins.
    func occurrence(on day: Date) -> EventData? {
        let day = CalendarDates.startOfDay(day)
        guard day >= firstDay else { return nil }
        let calendar = CalendarDates.calendar
        let latest = switch repeatRule {
        case .never: 0
        case .daily: calendar.dateComponents([.day], from: firstDay, to: day).day ?? 0
        case .weekly: (calendar.dateComponents([.day], from: firstDay, to: day).day ?? 0) / 7
        case .monthly: calendar.dateComponents([.month], from: firstDay, to: day).month ?? 0
        }
        for period in stride(from: latest, through: 0, by: -1) {
            guard let occurrence = shifted(byPeriods: period) else { continue }
            // Earlier periods end earlier still.
            if occurrence.lastDay < day { return nil }
            if occurrence.firstDay <= day { return occurrence }
        }
        return nil
    }

    /// This event moved `periods` repeat periods later — itself for none —
    /// or `nil` for a monthly repeat in a month without its day number.
    private func shifted(byPeriods periods: Int) -> EventData? {
        guard periods > 0 else { return self }
        let calendar = CalendarDates.calendar
        let shift: (Calendar.Component, Int) = switch repeatRule {
        case .never: (.day, 0)
        case .daily: (.day, periods)
        case .weekly: (.day, 7 * periods)
        case .monthly: (.month, periods)
        }
        guard let newStart = calendar.date(byAdding: shift.0, value: shift.1, to: start) else { return nil }
        // `Calendar` clamps a short month to its last day; a repeat on the
        // 31st skips that month instead.
        if repeatRule == .monthly,
           calendar.component(.day, from: newStart) != calendar.component(.day, from: start) {
            return nil
        }
        // The end keeps its days after the start and its time of day.
        let endDays = calendar.dateComponents(
            [.day], from: CalendarDates.startOfDay(start), to: CalendarDates.startOfDay(end)
        ).day ?? 0
        let endTime = calendar.dateComponents([.hour, .minute, .second], from: end)
        guard let endDay = calendar.date(
            byAdding: .day, value: endDays, to: CalendarDates.startOfDay(newStart)
        ), let newEnd = calendar.date(
            bySettingHour: endTime.hour ?? 0,
            minute: endTime.minute ?? 0,
            second: endTime.second ?? 0,
            of: endDay
        ) else { return nil }
        var occurrence = self
        occurrence.start = newStart
        occurrence.end = newEnd
        return occurrence
    }

    /// "9:00 – 9:45 AM" (localized) — the times alone, whatever the span;
    /// the day heading names the day — or "All day". An event that ends on a
    /// later day, midnight included, joins its two times itself: the interval
    /// style would add both dates.
    var timeLabel: String {
        if isAllDay { return "All day" }
        let end = max(start, end)
        guard !CalendarDates.isSameDay(start, end) else {
            return (start..<end).formatted(date: .omitted, time: .shortened)
        }
        let startTime = start.formatted(date: .omitted, time: .shortened)
        let endTime = end.formatted(date: .omitted, time: .shortened)
        // The interval style's own separator: an en dash between thin spaces.
        return "\(startTime)\u{2009}–\u{2009}\(endTime)"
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
        let onDay = events.compactMap { $0.occurrence(on: day) }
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

// MARK: - Month art

/// What the art shows while a picture loads or when there is none: a dark
/// neutral, so white art text holds its contrast over it.
let calendarArtFallback = Color(white: 0.2)

/// One picture for each month's weather, January first, from Wikimedia Commons
/// (each file's page there credits its author and license).
private let calendarMonthPictures = [
    "Beech forest M\u{E1}tra in winter.jpg",
    "Hoar frost on bare trees in winter in Tuntorp.jpg",
    "Sancy Early Spring.jpg",
    "Ready To Blossom (206649103).jpeg",
    "Dandelion (249521023).jpeg",
    "Passo Pordoi-bops 01.jpg",
    "Sunny Beach - panoramio (13).jpg",
    "Landscape with stormy clouds and a pirogue on the Mekong at golden hour in Si Phan Don.jpg",
    "Beilstein - Burg Hohenbeilstein und Unteres Schloss - Ansicht vom Birkenweg mit Abendsonne.jpg",
    "Forest Heritage National Scenic Byway - Colorful Autumn Leaves at Looking Glass Falls - NARA - 7718474.jpg",
    "Morning Fog (253075957).jpeg",
    "Karl\u{161}tejn in winter.jpg",
]

/// The picture of `month`'s weather.
func calendarMonthArt(_ month: Date) -> URL? {
    let index = Calendar.current.component(.month, from: month) - 1
    guard calendarMonthPictures.indices.contains(index),
          let name = calendarMonthPictures[index].addingPercentEncoding(withAllowedCharacters: .alphanumerics)
    else { return nil }
    return URL(string: "https://commons.wikimedia.org/wiki/Special:FilePath/\(name)?width=1000")
}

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

    /// The Calendar view's agenda heading: "Today" for the day `now` falls
    /// on, else the wide weekday with the abbreviated month and day (e.g.
    /// "Tuesday, Jul 7").
    static func dayHeading(for date: Date, now: Date = Date()) -> String {
        if isSameDay(date, now) { return "Today" }
        return date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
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

/// Twenty-eight events across the Home, Work, and Family calendars: a full
/// today, a plan for each of the next six days, and a scattering across ±2
/// months so paging months shows dots. Work happens on weekdays only;
/// Saturdays and Sundays get weekend plans, so the calendar reads true
/// whichever day today is.
func calendarSampleEvents() -> [EventData] {
    todayEvents() + comingWeekEvents() + scatteredEvents()
}

/// Today, morning to night, so the now marker lands between events at most
/// hours: an all-day birthday over a workday or a weekend day.
private func todayEvents() -> [EventData] {
    let birthday = allDayEvent("Dad's birthday", dayOffset: 0, calendar: .family,
                               notes: "Call before 10 — he's out on the course after that.")
    let dinner = timedEvent("Birthday dinner for Dad", dayOffset: 0, hour: 19, minutes: 90,
                            location: "Rosa's Trattoria", calendar: .family,
                            notes: "Table for six. The cake is picked up at 6:30.", alert: .oneHour)
    guard isWeekend(dayOffset: 0) else {
        return [
            birthday,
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
            dinner,
            timedEvent("Call with the Tokyo team", dayOffset: 0, hour: 21, minute: 30, minutes: 30,
                       location: "Video call", calendar: .work),
        ]
    }
    return [
        birthday,
        timedEvent("Morning run", dayOffset: 0, hour: 8, minutes: 45,
                   location: "Riverside loop", calendar: .home),
        timedEvent("Farmers market", dayOffset: 0, hour: 9, minute: 30, minutes: 60,
                   location: "Market Square", calendar: .home,
                   notes: "Peaches, sourdough, and flowers for Dad."),
        timedEvent("Brunch with Priya", dayOffset: 0, hour: 11, minute: 30, minutes: 60,
                   location: "Juniper Café", calendar: .home),
        timedEvent("Leo's soccer game", dayOffset: 0, hour: 14, minutes: 60,
                   location: "Riverside Fields", calendar: .family, alert: .fifteenMinutes),
        timedEvent("Bike ride with Leo", dayOffset: 0, hour: 16, minutes: 60,
                   location: "Bayshore Trail", calendar: .family),
        dinner,
        timedEvent("Movie night", dayOffset: 0, hour: 21, minute: 30, minutes: 90,
                   calendar: .home),
    ]
}

/// The next six days, one plan a day — workday plans on weekdays and weekend
/// plans on Saturdays and Sundays, each list taken in order. Six days hold at
/// most five weekdays and two weekend days, so neither list runs out.
private func comingWeekEvents() -> [EventData] {
    var workdayPlans: ArraySlice<(Int) -> [EventData]> = [
        { day in [
            timedEvent("Roadmap planning", dayOffset: day, hour: 13, minutes: 90,
                       location: "Room 2A", calendar: .work, alert: .fifteenMinutes),
            timedEvent("Dinner with Hannah and Theo", dayOffset: day, hour: 18, minute: 30, minutes: 90,
                       location: "Lark & Vine", calendar: .home),
        ] },
        { day in [
            timedEvent("Customer interview", dayOffset: day, hour: 10, minutes: 45,
                       location: "Video call", calendar: .work,
                       notes: "Ask how they export reports today.", alert: .fifteenMinutes),
            timedEvent("Parent–teacher conference", dayOffset: day, hour: 16, minutes: 30,
                       location: "Lincoln Elementary", calendar: .family),
        ] },
        { day in [
            timedEvent("Car service", dayOffset: day, hour: 8, minutes: 60,
                       location: "Bayside Auto", calendar: .home,
                       notes: "Ask about the rattle in the rear door.", alert: .oneHour),
            timedEvent("Sprint demo", dayOffset: day, hour: 15, minutes: 60,
                       location: "Room 4B", calendar: .work),
        ] },
        { day in [
            timedEvent("Team lunch", dayOffset: day, hour: 12, minutes: 60,
                       location: "Noodle Bar", calendar: .work),
            timedEvent("Leo's piano recital", dayOffset: day, hour: 18, minute: 30, minutes: 60,
                       location: "Community Music Center", calendar: .family),
        ] },
        { day in [
            timedEvent("Dentist", dayOffset: day, hour: 8, minute: 30, minutes: 45,
                       location: "Elm Street Dental", calendar: .home, alert: .oneHour),
            timedEvent("Book club", dayOffset: day, hour: 19, minute: 30, minutes: 90,
                       location: "Maya's place", calendar: .home,
                       notes: "Finish the last three chapters."),
        ] },
    ]
    var weekendPlans: ArraySlice<(Int) -> [EventData]> = [
        { day in [
            allDayEvent("Day trip to Half Moon Bay", dayOffset: day, calendar: .home,
                        notes: "Leave by 8. Pack lunch and jackets."),
        ] },
        { day in [
            timedEvent("Leo's swim lesson", dayOffset: day, hour: 9, minutes: 45,
                       location: "Community Pool", calendar: .family),
            timedEvent("Barbecue at Sam and Ji-woo's", dayOffset: day, hour: 16, minutes: 90,
                       location: "Sam and Ji-woo's", calendar: .home),
        ] },
    ]
    return (1...6).flatMap { day in
        let plan = isWeekend(dayOffset: day) ? weekendPlans.popFirst() : workdayPlans.popFirst()
        return plan?(day) ?? []
    }
}

/// A few events across the months either side, work ones moved off weekends.
private func scatteredEvents() -> [EventData] {
    [
        timedEvent("Annual checkup", dayOffset: workday(near: -45), hour: 10, minutes: 45,
                   location: "Dr. Patel's office", calendar: .home),
        timedEvent("Quarterly review", dayOffset: workday(near: -30), hour: 14, minute: 30, minutes: 60,
                   location: "Board room", calendar: .work),
        allDayEvent("Emma's birthday", dayOffset: -20, calendar: .family),
        timedEvent("Flu shot", dayOffset: -12, hour: 9, minutes: 30,
                   location: "Corner Pharmacy", calendar: .home),
        timedEvent("Conference keynote", dayOffset: workday(near: 10), hour: 9, minute: 30, minutes: 60,
                   location: "Convention Center, Hall B", calendar: .work),
        allDayEvent("Grandma's birthday", dayOffset: 14, calendar: .family),
        timedEvent("School open house", dayOffset: workday(near: 21), hour: 15, minutes: 60,
                   location: "Lincoln Elementary", calendar: .family),
        timedEvent("Performance reviews", dayOffset: workday(near: 40), hour: 11, minutes: 60,
                   location: "Room 4B", calendar: .work),
        timedEvent("Anniversary dinner", dayOffset: 55, hour: 19, minutes: 90,
                   location: "Lark & Vine", calendar: .home, colorOverride: .pink),
    ]
}

/// True when the day `dayOffset` days from today falls on a weekend.
private func isWeekend(dayOffset: Int) -> Bool {
    CalendarDates.calendar.isDateInWeekend(CalendarDates.date(dayOffset: dayOffset, hour: 12))
}

/// `dayOffset`, moved to the nearest weekday when it falls on a weekend:
/// Saturday to Friday, Sunday to Monday.
private func workday(near dayOffset: Int) -> Int {
    for distance in 0...3 {
        for day in [dayOffset - distance, dayOffset + distance] where !isWeekend(dayOffset: day) {
            return day
        }
    }
    return dayOffset
}
