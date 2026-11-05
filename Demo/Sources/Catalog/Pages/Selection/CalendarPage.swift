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

            if !LaunchOptions.hidesLaunchers {
                ExampleGroup("Interaction") {
                    Example("Press and hold") {
                        OverlayDemoLauncher { DayPreviewScreen() }
                    }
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

private struct FlatCalendar: View {
    @State private var selectedDay = Date()

    var body: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay) { day in
            Calendar.current.component(.day, from: day) % 5 == 0 ? 2 : 0
        }
        .background(IMTheme.Surface.primary)
    }
}

private struct CardCalendar: View {
    @State private var selectedDay = Date()

    var body: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay) { day in
            Calendar.current.component(.day, from: day) % 5 == 0 ? 2 : 0
        }
        .imCard()
    }
}

private struct PlainCalendar: View {
    @State private var selectedDay = Date()

    var body: some View {
        IMCalendar(month: selectedDay, selection: $selectedDay)
            .imCard()
    }
}

private struct DayPreviewScreen: View {
    @State private var selectedDay = Date()
    @State private var heldDay: Date?
    /// Events by day of the month.
    private let schedule = [
        3: ["Design review"],
        7: ["Standup", "Lunch with Grace Hopper", "Sprint demo"],
        12: ["Standup", "Planning"],
        18: ["Dentist"],
        24: ["Sprint demo", "Planning", "Dinner"],
        28: ["Standup", "Retro"],
    ]

    var body: some View {
        IMCalendar(
            month: selectedDay,
            selection: $selectedDay,
            markers: { events(on: $0).count },
            onLongPress: { heldDay = $0 }
        )
        .imCard()
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imActionsOverlay(isPresented: Binding(
            get: { heldDay != nil },
            set: { if !$0 { heldDay = nil } }
        )) {
            if let heldDay {
                VStack(spacing: IMTheme.Spacing.md) {
                    Spacer(minLength: IMTheme.Spacing.xxl)
                    peek(heldDay)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "calendar.badge.plus", title: "Add Event") {
                            self.heldDay = nil
                        },
                        IMActionGridButton(systemImage: "calendar.badge.checkmark", title: "Open Day") {
                            selectedDay = heldDay
                            self.heldDay = nil
                        }
                    )
                    .padding(.horizontal, IMTheme.Spacing.lg)
                }
                .padding(.bottom, IMTheme.Spacing.xxl)
            }
        }
    }

    /// The held day's heading over its events, on a solid card.
    private func peek(_ day: Date) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text(day.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
            let dayEvents = events(on: day)
            if dayEvents.isEmpty {
                Text("Nothing scheduled")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            } else {
                ForEach(dayEvents, id: \.self) { event in
                    Text(event)
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(IMTheme.Spacing.lg)
        .imCard(padding: EdgeInsets())
    }

    private func events(on day: Date) -> [String] {
        schedule[Calendar.current.component(.day, from: day)] ?? []
    }
}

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
