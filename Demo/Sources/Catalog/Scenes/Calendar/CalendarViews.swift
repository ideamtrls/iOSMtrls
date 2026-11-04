import SwiftUI
import iOSMtrls

/// The now rule's thickness: twice a hairline, so the red line reads at a
/// glance without competing with the rail.
private let nowRuleWidth: CGFloat = IMTheme.hairlineWidth * 2

// MARK: - Month view

/// Calendar landing view: one month at a time with the selected day's agenda
/// below, on a picture of that month's weather. An `IMPageHeader` month title,
/// with the light/dark switch at its trailing end, sits over a card holding the
/// `IMCalendar`; under the card, `DayAgenda` names the selected day and draws its agenda as a timeline. The
/// whole view is one `ScrollView`, softened under the status bar, so small
/// screens and large text stay reachable. Tapping a day hands it back
/// through `onSelectDay`; pressing and holding one hands it to `onPeekDay`
/// without selecting it; tapping an event calls `onSelectEvent`. Pure — the
/// scene root owns the displayed month, the selected day, and the events.
struct CalendarLandingView: View {
    /// The month on screen — a month-start date owned by the scene root.
    let month: Date
    /// The selected day (start-of-day) — highlighted in the grid and headlined
    /// over the agenda.
    let selectedDate: Date
    /// Every event; the grid's dots and the agenda pick out each day's.
    let events: [EventData]
    let onSelectDay: (Date) -> Void
    /// Called with a day's start of day when it is pressed and held.
    let onPeekDay: (Date) -> Void
    let onSelectEvent: (EventData) -> Void

    var body: some View {
        ZStack {
            IMRemoteImage(url: calendarMonthArt(month), cornerRadius: 0) {
                calendarArtFallback
            }
            .imArtBackdrop(crossfading: CalendarDates.monthTitle(month))

            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                    HStack {
                        IMPageHeader { Text(CalendarDates.monthTitle(month)).imArtText() }
                        Spacer()
                        SceneAppearanceButton()
                    }
                    monthGrid
                    DayAgenda(day: selectedDate, events: events, onSelectEvent: onSelectEvent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)
                .padding(.bottom, calendarFabClearance)
            }
            .imStatusBarEdge()
        }
    }

    /// The month grid on a card. The calendar pads itself. A held day is
    /// peeked, not selected.
    private var monthGrid: some View {
        IMCalendar(
            month: month,
            selection: Binding(
                get: { selectedDate },
                set: { onSelectDay($0) }
            ),
            markers: { day in events.count { $0.occurs(on: day) } },
            onLongPress: onPeekDay
        )
        .frame(maxWidth: .infinity)
        .imCard(padding: EdgeInsets())
    }
}

// MARK: - Day agenda

/// The selected day's heading over its agenda: a timeline card of the day's
/// events (all-day first, then by start), with the now marker placed among
/// them on today — or an empty state on a clear day. The agenda refreshes
/// each minute, so the now marker keeps up with the clock.
struct DayAgenda: View {
    let day: Date
    let events: [EventData]
    let onSelectEvent: (EventData) -> Void

    var body: some View {
        // The heading is inside, so "Today" follows the clock with the now
        // marker.
        TimelineView(.everyMinute) { context in
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMSectionHeader { Text(CalendarDates.dayHeading(for: day, now: context.date)).imArtText() }
                let entries = AgendaEntry.agenda(for: day, events: events, now: context.date)
                if entries.isEmpty {
                    IMEmptyState(
                        "Nothing scheduled",
                        systemImage: "calendar",
                        description: "No events on this day."
                    )
                    .frame(maxWidth: .infinity)
                    .imCard(padding: .imBlock)
                } else {
                    AgendaTimeline(entries: entries, onSelectEvent: onSelectEvent)
                        .imCard(padding: .imBlock, elevation: .none)
                }
            }
        }
    }
}

/// A day's agenda entries on an `IMTimeline` rail: each event a dot in its
/// color beside its title over "9:00 – 9:45 AM · Room 4B" (or "All day · …")
/// in the library's `IMTimelineLabel`, with tabular digits; the now entry a
/// red dot beside the current time, and a compact agenda's closing count a
/// quiet gray dot beside "+2 more". With `onSelectEvent`, tapping an event
/// calls it; without, the events are read-only text, as in the day peek.
struct AgendaTimeline: View {
    let entries: [AgendaEntry]
    let onSelectEvent: ((EventData) -> Void)?

    var body: some View {
        IMTimeline(entries) { entry in
            switch entry {
            case .event(let event):
                IMTimelineDot(tint: event.tint)
            case .now:
                IMTimelineDot(tint: IMTheme.Semantic.destructive)
            case .more:
                IMTimelineDot()
            }
        } content: { entry in
            switch entry {
            case .event(let event):
                if let onSelectEvent {
                    Button {
                        onSelectEvent(event)
                    } label: {
                        IMTimelineLabel(title: event.title, subtitle: event.agendaDetail)
                            .monospacedDigit()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                } else {
                    IMTimelineLabel(title: event.title, subtitle: event.agendaDetail)
                        .monospacedDigit()
                        .accessibilityElement(children: .combine)
                }
            case .now(let now):
                AgendaNowLabel(now: now)
            case .more(let count):
                AgendaMoreLabel(count: count)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The now entry's text: "Now · 2:41 PM" in red, with a red rule running to
/// the trailing edge the way a day view draws the current time. It declares
/// its caption first line, so the row centers the red dot on it.
struct AgendaNowLabel: View {
    let now: Date

    private var time: String {
        now.formatted(date: .omitted, time: .shortened)
    }

    var body: some View {
        HStack(spacing: IMTheme.Spacing.sm) {
            Text("Now · \(time)")
                .font(IMTheme.Typography.caption.weight(.semibold).monospacedDigit())
                // The time keeps its one line; the rule takes what's left.
                .layoutPriority(1)
            Rectangle()
                .frame(height: nowRuleWidth)
        }
        .foregroundStyle(IMTheme.Semantic.destructive)
        .imTimelineFirstLine(IMTheme.Typography.caption)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Now, \(time)")
    }
}

/// A compact agenda's closing entry: "+2 more" in quiet secondary text. It
/// declares its caption first line, so the row centers the gray dot on it.
/// VoiceOver speaks the same words without the plus sign ("2 more").
struct AgendaMoreLabel: View {
    let count: Int

    var body: some View {
        Text("+\(count) more")
            .font(IMTheme.Typography.caption.weight(.semibold).monospacedDigit())
            .foregroundStyle(IMTheme.Text.secondary)
            .imTimelineFirstLine(IMTheme.Typography.caption)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(count) more")
    }
}

// MARK: - Day peek

/// How many events a day peek lists before folding the rest into "+2 more".
private let peekEventLimit = 4

/// The day peek — what pressing and holding a day shows over the blurred
/// scene, like a context-menu preview: the day's heading over a compact
/// agenda card (its first four events, the now marker among them on today,
/// then "+2 more"; "Nothing scheduled" on a clear day), above an
/// `[Add Event, Open Day]` row. The row sits where the FAB menu's rows sit
/// (the `IMActionGrid` insets), and the preview rides just above it; when
/// large text makes the preview taller than the room above the row, it
/// scrolls. Pure — the scene owns the held day and what the tiles do.
struct DayPeek: View {
    let day: Date
    let events: [EventData]
    let onAddEvent: () -> Void
    let onOpenDay: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: IMTheme.Spacing.xxl)
            VStack(spacing: IMTheme.Spacing.md) {
                ViewThatFits(in: .vertical) {
                    preview
                    ScrollView {
                        preview
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
                actionRow
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.bottom, IMTheme.Spacing.xxl)
            // Ahead of the spacer, so the preview gets the whole height above
            // the row before the spacer takes what's left.
            .layoutPriority(1)
        }
    }

    /// The day's heading over its compact agenda in a flat card — the same
    /// heading and timeline the month view lists under the grid. Inset
    /// by the page gutter.
    private var preview: some View {
        IMSection(CalendarDates.dayHeading(for: day), elevation: .none, inset: false) {
            TimelineView(.everyMinute) { context in
                let entries = AgendaEntry.compactAgenda(
                    for: day,
                    events: events,
                    now: context.date,
                    limit: peekEventLimit
                )
                if entries.isEmpty {
                    IMEmptyState(
                        "Nothing scheduled",
                        systemImage: "calendar",
                        description: "No events on this day."
                    )
                    .frame(maxWidth: .infinity)
                } else {
                    AgendaTimeline(entries: entries, onSelectEvent: nil)
                }
            }
        }
        // Its own height, not the room offered.
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    private var actionRow: some View {
        IMActionGridRow(
            IMActionGridButton(systemImage: "calendar.badge.plus", title: "Add Event") {
                onAddEvent()
            },
            IMActionGridButton(systemImage: "calendar.badge.checkmark", title: "Open Day") {
                onOpenDay()
            }
        )
    }
}

// MARK: - Years view

/// Months picker — the scene's second root view (NOT a panel: no push, no
/// back chip; the FAB's Years/Month tiles swap it in and out). Deliberately
/// headerless — the `IMSectionHeader` year sections are its only titling: a
/// flat list of years, each an `IMSectionHeader` with the year over that
/// year's twelve months as a bare stack of full-width `IMListRow`s — no
/// cards. Years run three back through three forward of the current year.
/// The displayed month carries a trailing checkmark; tapping a month hands
/// its start date to `onPickMonth`. The list opens scrolled to the displayed
/// month's year, below the status bar, and softens content scrolled under
/// it. Pure — the scene owns the displayed month and the view swap.
struct CalendarMonthsPicker: View {
    /// The month currently on screen — its year seeds the scroll and its
    /// month carries the checkmark.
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
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(CalendarDates.pickerYears, id: \.self) { year in
                    // The gap above each year is part of its scroll target,
                    // so a year scrolled to the top rests a section's space
                    // below the status bar, with the year before it tucked
                    // under the status bar's soft edge.
                    yearSection(year)
                        .padding(.top, IMTheme.Spacing.xl)
                }
            }
            .scrollTargetLayout()
            .padding(.bottom, calendarFabClearance)
            .imArtRows()
        }
        .scrollPosition(id: $scrolledYear, anchor: .top)
        .imStatusBarEdge()
    }

    /// One year: an `IMSectionHeader` over its twelve month rows, each on the
    /// color of its picture.
    private func yearSection(_ year: Int) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader { Text(String(year)).imArtText() }
                .padding(.horizontal, IMTheme.Spacing.lg)
            VStack(spacing: IMTheme.Spacing.sm) {
                ForEach(CalendarDates.monthsInYear(year), id: \.self) { month in
                    MonthRow(
                        month: month,
                        isDisplayed: CalendarDates.isSameMonth(month, displayedMonth),
                        onPick: { onPickMonth(month) }
                    )
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .imArtRow {
                        IMRemoteImage(url: calendarMonthArt(month), cornerRadius: 0) {
                            calendarArtFallback
                        }
                    }
                }
            }
        }
    }
}

/// One month in the years view: a picture of its weather with its name, and a
/// trailing checkmark when it is the displayed month.
private struct MonthRow: View {
    let month: Date
    let isDisplayed: Bool
    let onPick: () -> Void

    var body: some View {
        Button(action: onPick) {
            IMRemoteImage(url: calendarMonthArt(month), cornerRadius: IMTheme.Radius.lg) {
                calendarArtFallback
            }
            .frame(height: 96)
            .overlay {
                // Keeps the white name legible over a bright picture.
                Color.black.opacity(0.25)
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
            }
            .overlay(alignment: .leading) {
                HStack {
                    Text(CalendarDates.monthName(month))
                        .font(IMTheme.Typography.rowTitle)
                    Spacer()
                    if isDisplayed {
                        Image(systemName: "checkmark")
                            .font(.body.weight(.semibold))
                            .accessibilityHidden(true)
                    }
                }
                .imArtText()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isDisplayed ? .isSelected : [])
    }
}
