import SwiftUI
import iOSMtrls

/// Calendar landing view: one month at a time with the selected day's events
/// listed inline below. An `IMPageHeader` month title sits over a flat,
/// full-bleed `IMTheme.Surface.primary` band holding the `IMCalendar`, so
/// the grid reads as the same kind of surface as the event rows below rather
/// than sitting bare on the page; under the band, an `IMSectionHeader` names
/// the selected day and its events render as a bare stack of flat full-width
/// `IMListRow`s. Each event row carries the event title with the
/// location as its subtitle and trails a mono-digit time label (an
/// `IMEmptyState` stands in for a clear day). The
/// whole view is one `ScrollView` so small screens and large Dynamic Type stay
/// reachable. Content clears the top safe area — no title band, no pinned
/// chrome, no cards. Tapping a day hands it back through `onSelectDay`, which
/// re-points the highlight and this list; tapping an event calls
/// `onSelectEvent`. Pure — the scene root owns the displayed month, the
/// selected day, and the events.
struct CalendarLandingView: View {
    /// The month on screen — a month-start date owned by the scene root.
    let month: Date
    let eventCounts: [Date: Int]
    /// The selected day (start-of-day) — highlighted in the grid and headlined
    /// over the inline events list.
    let selectedDate: Date
    /// The selected day's events, pre-sorted by time by the scene root.
    let events: [EventData]
    let onSelectDay: (Date) -> Void
    let onSelectEvent: (EventData) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                IMPageHeader(CalendarDates.monthTitle(month))
                    .padding(.horizontal, IMTheme.Spacing.lg)
                IMCalendar(
                    month: month,
                    selection: Binding(
                        get: { selectedDate },
                        set: { onSelectDay($0) }
                    ),
                    markers: { eventCounts[CalendarDates.startOfDay($0)] ?? 0 }
                )
                .frame(maxWidth: .infinity)
                .background(IMTheme.Surface.primary)
                eventsSection
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, IMTheme.Spacing.xxl * 2)
        }
    }

    /// The selected day's heading over its time-sorted events — a bare stack of
    /// flat rows, each a title, location subtitle, and trailing mono-digit
    /// time, or an empty state when the day is clear.
    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader(CalendarDates.dayHeading(for: selectedDate))
                .padding(.horizontal, IMTheme.Spacing.lg)

            if events.isEmpty {
                IMEmptyState(
                    title: "Nothing scheduled",
                    systemImage: "calendar",
                    description: "No events on this day."
                )
                .frame(maxWidth: .infinity)
                .padding(.top, IMTheme.Spacing.lg)
            } else {
                VStack(spacing: 0) {
                    ForEach(events) { event in
                        Button {
                            onSelectEvent(event)
                        } label: {
                            IMListRow(
                                title: event.title,
                                subtitle: event.location.isEmpty ? nil : event.location,
                                trailing: {
                                    Text(event.timeLabel)
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(IMTheme.Text.secondary)
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

/// Months picker — the scene's second root view (NOT a panel: no push, no
/// back chip; the FAB's Years/Current tiles swap it in and out). Deliberately
/// headerless — the `IMSectionHeader` year sections are its only titling: a
/// flat list of years, each an `IMSectionHeader` with the year over that
/// year's twelve months as a bare stack of full-width `IMListRow`s — no
/// cards. Years run three back through three forward of the current year.
/// The row for the displayed month carries the selection ring; tapping a
/// month hands its start date to `onPickMonth`. The list opens scrolled to
/// the displayed month's year. Pure — the scene owns the displayed month and
/// the view swap.
struct CalendarMonthsPicker: View {
    /// The month currently on screen — its year seeds the scroll and its
    /// month marks the selected row.
    let displayedMonth: Date
    let onPickMonth: (Date) -> Void

    /// Scroll anchor (a year Int), seeded to the displayed month's year so the
    /// list opens there.
    @State private var scrolledYear: Int?

    init(displayedMonth: Date, onPickMonth: @escaping (Date) -> Void) {
        self.displayedMonth = displayedMonth
        self.onPickMonth = onPickMonth
        _scrolledYear = State(initialValue: CalendarDates.year(of: displayedMonth))
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                ForEach(CalendarDates.pickerYears, id: \.self) { year in
                    yearSection(year)
                }
            }
            .scrollTargetLayout()
            .padding(.top, IMTheme.Spacing.md)
            .padding(.bottom, IMTheme.Spacing.xxl)
        }
        .scrollPosition(id: $scrolledYear, anchor: .top)
    }

    /// One year: an `IMSectionHeader` over its twelve flat month rows.
    private func yearSection(_ year: Int) -> some View {
        let months = CalendarDates.monthsInYear(year)
        return VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader(String(year))
                .padding(.horizontal, IMTheme.Spacing.lg)
            VStack(spacing: 0) {
                ForEach(months, id: \.self) { month in
                    Button {
                        onPickMonth(month)
                    } label: {
                        IMListRow(
                            title: CalendarDates.monthName(month),
                            isSelected: CalendarDates.isSameMonth(month, displayedMonth)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
