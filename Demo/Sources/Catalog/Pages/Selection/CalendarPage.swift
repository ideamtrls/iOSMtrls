import SwiftUI
import iOSMtrls

struct CalendarPage: View {
    static let entry = ComponentEntry(
        id: "calendar",
        category: .selection,
        title: "Calendar",
        summary: "Month grid with event markers",
        systemImage: "calendar",
        keywords: ["IMCalendar", "month", "date", "markers", "events", "dots", "day picker", "onLongPress", "long press", "hold", "preview"],
        related: ["datePicker", "calendarScene", "timeline", "card"]
    ) { CalendarPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            MonthCalendar()
                .background(IMTheme.Surface.primary)
        } card: {
            MonthCalendar()
                .imCard()
        } playground: {
            CalendarPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair {
                    FlatCalendar()
                } card: {
                    CardCalendar()
                }
            }

            ExampleGroup("States") {
                Example("Without markers") { PlainCalendar() }
            }

            ExampleGroup("Interaction") {
                Example("Press and hold") {
                    OverlayDemoLauncher { DayPreviewScreen() }
                }
            }

            ExampleGroup("Composition") {
                Example("With the day's events") { AgendaCalendar() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "month", type: "Date",
            "Any date within the month to display; the grid derives the month from it. Change it to move between months."
        ),
        .init(
            "selection", type: "Binding<Date>",
            "The selected day. Tapping a cell writes that day here and moves the neutral-fill highlight."
        ),
        .init(
            "markers", type: "(Date) -> Int", default: "{ _ in 0 }",
            "Event-dot count for a day, drawn capped at three. Called once per visible day."
        ),
        .init(
            "onLongPress", type: "((Date) -> Void)?", default: "nil",
            "Called with a day's start of day when it's pressed and held, in place of selecting it, with a light impact as the hold registers. A tap still selects. `nil` leaves days tap-only."
        ),
        .init(
            ".environment(\\.calendar, _:)", type: "Calendar", default: "the environment's",
            "Drives month math, the first weekday, and the localized weekday header."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Re-tunes the grid's padding and row spacing."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Each day is a button labeled with its full date in the environment calendar and locale (“Friday, October 30, 2026”). The selected day carries the selected trait. The value says “Today” when it is today, then the day’s full event count (“Today, 2 events”), even past the three dots drawn; it is empty for an ordinary day with no events. With `onLongPress`, every day also offers a “Preview” action that calls it, in place of the hold."),
        .dynamicType("Day numbers and weekday symbols scale with text size up to `.xxLarge`, the largest size at which a two-digit day still sits inside its 30 pt circle with room on each side, and the whole grid stops there, so larger sizes keep it uniform. Cell height is fixed at 44 pt. In a narrow container the text can shrink to half size to stay on one line."),
        .touchTarget("Each cell is a full-width, 44 pt-tall tap target."),
        .reduceMotion("No motion: the highlight moves instantly."),
    ]
}

private let calendar = Calendar.current

/// Dots on a handful of days, so the sample month looks lived in.
private func sampleMarkers(for day: Date) -> Int {
    [3: 1, 7: 3, 12: 2, 18: 1, 24: 3, 28: 2][calendar.component(.day, from: day), default: 0]
}

private struct MonthCalendar: View {
    @State private var selectedDay = Date()

    var body: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay, markers: sampleMarkers)
    }
}

// example: Flat
private struct FlatCalendar: View {
    @State private var selectedDay = Date()

    var body: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay) { day in
            Calendar.current.component(.day, from: day) % 5 == 0 ? 2 : 0
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Card
private struct CardCalendar: View {
    @State private var selectedDay = Date()

    var body: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay) { day in
            Calendar.current.component(.day, from: day) % 5 == 0 ? 2 : 0
        }
        .imCard()
    }
}
// end example

// example: Without markers
private struct PlainCalendar: View {
    @State private var selectedDay = Date()

    var body: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay)
            .imCard()
    }
}
// end example

// example: Press and hold
private struct DayPreviewScreen: View {
    @State private var selectedDay = Date()
    @State private var toast: IMToast.Item?
    /// Event count by day of the month.
    private let schedule = [3: 1, 7: 3, 12: 2, 18: 1, 24: 3, 28: 2]

    var body: some View {
        IMCalendar(
            month: selectedDay,
            selection: $selectedDay,
            markers: eventCount,
            onLongPress: { day in
                toast = IMToast.Item(text: preview(of: day), systemImage: "calendar")
            }
        )
        .imCard()
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast)
    }

    private func eventCount(on day: Date) -> Int {
        schedule[Calendar.current.component(.day, from: day), default: 0]
    }

    /// “Thu, Nov 12 · 2 events”
    private func preview(of day: Date) -> String {
        let date = day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        let count = eventCount(on: day)
        let events = switch count {
        case 0: "Nothing scheduled"
        case 1: "1 event"
        default: "\(count) events"
        }
        return "\(date) · \(events)"
    }
}
// end example

// example: With the day's events
private struct AgendaCalendar: View {
    @State private var selectedDay = Date()
    private let events: [Int: [String]] = [
        3: ["Design review"],
        12: ["Standup", "Lunch with Grace Hopper"],
        24: ["Sprint demo", "Planning", "Dinner"],
    ]

    private var dayEvents: [String] {
        events[Calendar.current.component(.day, from: selectedDay)] ?? []
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCalendar(month: selectedDay, selection: $selectedDay) { day in
                events[Calendar.current.component(.day, from: day)]?.count ?? 0
            }
            .imCard()

            VStack(spacing: 0) {
                if dayEvents.isEmpty {
                    IMListRow(title: "No events")
                } else {
                    ForEach(dayEvents, id: \.self) { event in
                        IMListRow(title: event)
                    }
                }
            }
            .imCard()
        }
    }
}
// end example

/// Marker density and container, live.
private struct CalendarPlayground: View {
    @State private var selectedDay = Date()
    @State private var density = Density.some
    @State private var container = Container.card

    var body: some View {
        Playground {
            switch container {
            case .card:
                calendarView.imCard()
            case .flat:
                calendarView.background(IMTheme.Surface.primary)
            }
        } controls: {
            PlaygroundRow("Markers") {
                IMSegmentedControl(
                    selection: $density,
                    options: Density.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Container") {
                IMSegmentedControl(
                    selection: $container,
                    options: Container.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            switch density {
            case .none:
                "IMCalendar(month: month, selection: $selectedDay)"
            case .some:
                "IMCalendar(month: month, selection: $selectedDay) { day in"
                "    isBusy(day) ? 1 : 0"
                "}"
            case .many:
                "IMCalendar(month: month, selection: $selectedDay) { day in"
                "    eventCount(on: day)"
                "}"
            }
            if container == .card {
                ".imCard()"
            } else {
                ".background(IMTheme.Surface.primary)"
            }
        }
    }

    private var calendarView: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay) { day in
            density.count(for: Calendar.current.component(.day, from: day))
        }
    }

    enum Density: CaseIterable {
        case none, some, many

        var title: String {
            switch self {
            case .none: "None"
            case .some: "Some"
            case .many: "Many"
            }
        }

        func count(for day: Int) -> Int {
            switch self {
            case .none: 0
            case .some: day % 4 == 0 ? 1 : 0
            case .many: day % 3
            }
        }
    }

    enum Container: CaseIterable {
        case card, flat

        var title: String { self == .card ? "Card" : "Flat" }
    }
}
