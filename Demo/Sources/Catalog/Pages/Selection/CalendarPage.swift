import SwiftUI
import iOSMtrls

struct CalendarPage: View {
    static let entry = ComponentEntry(
        id: "calendar",
        category: .selection,
        title: "Calendar",
        summary: "Month grid with event markers",
        systemImage: "calendar",
        keywords: ["IMCalendar", "month", "date", "markers", "events", "dots", "day picker", "onLongPress", "long press", "hold", "preview"]
    ) { CalendarPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            MonthCalendar()
                .background(IMTheme.Surface.primary)
        } loaded: {
            DayView()
        }
    }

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

/// A day view: a month over the selected day's things to do. Press and hold
/// a day to peek at it in an actions overlay, with a shortcut to open it.
private struct DayView: View {
    @State private var overlay = CatalogOverlay()
    @State private var selectedDay = Date()
    @State private var heldDay: Date?
    /// Events by day of the month; today always has a few, so the day view
    /// opens on an agenda.
    private let schedule = [
        3: ["Design review"],
        7: ["Standup", "Lunch with Grace Hopper", "Sprint demo"],
        12: ["Standup", "Planning"],
        18: ["Dentist"],
        24: ["Sprint demo", "Planning", "Dinner"],
        28: ["Standup", "Retro"],
    ].merging([calendar.component(.day, from: Date()): ["Standup", "Design review", "Coffee with Grace"]]) { _, today in today }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCalendar(
                month: selectedDay,
                selection: $selectedDay,
                markers: { events(on: $0).count },
                onLongPress: { day in overlay.show { heldDay = day } }
            )
            .imCard()

            let dayEvents = events(on: selectedDay)
            if dayEvents.isEmpty {
                // An empty day lies on the page, never on a card.
                IMEmptyState(
                    "Nothing scheduled",
                    systemImage: "calendar",
                    description: "No events on this day."
                )
                .frame(maxWidth: .infinity)
                .padding(.imBlock)
            } else {
                VStack(spacing: 0) {
                    ForEach(dayEvents, id: \.self) { event in
                        if event != dayEvents.first {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                        IMListRow(title: event)
                    }
                }
                .imCard()
            }
        }
        .catalogOverlay(overlay, isActive: heldDay != nil) {
            Color.clear.imActionsOverlay(isPresented: Binding(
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
        .imCard(padding: .imBlock)
    }

    private func events(on day: Date) -> [String] {
        schedule[calendar.component(.day, from: day)] ?? []
    }
}
