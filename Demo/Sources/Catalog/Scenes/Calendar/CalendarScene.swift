import SwiftUI
import iOSMtrls

/// Calendar scene root: a single-month calendar (the landing view) whose day
/// taps reveal that day's events inline beneath the grid, plus a
/// year-sectioned months view the FAB's Years tile swaps in — two root views
/// exchanged with `imInstantSwitch`, like Social's Feed/Alerts. Nothing
/// pushes, so the scene owns no `NavigationStack` (the Account precedent). All
/// state lives here as plain `@State` (Gallery precedent); sub-views are
/// pure. The event sheet and toast attach on the root content, and the
/// `.imFloatingActions` hub wraps the scene, fading out of the way while the
/// sheet, the toast, or its own menu is up.
public struct CalendarScene: View {
    /// Event-sheet context: `event == nil` presents the sheet in new mode,
    /// pre-filled to `defaultDate` (the selected day).
    private struct EventSheetContext {
        var event: EventData?
        var defaultDate: Date
    }

    /// The scene's two root views, swapped by the FAB's Years/Current tiles.
    private enum SceneView {
        case month
        case months
    }

    @State private var events: [EventData] = calendarSampleEvents()
    @State private var shownDate: Date = CalendarDates.startOfToday

    /// The month the Calendar landing view shows — a month-start date, seeded
    /// to the current month; Today resets it and the months view sets it.
    @State private var displayedMonth: Date = CalendarDates.startOfMonth(Date())

    @State private var currentView: SceneView = .month
    @State private var eventSheet: EventSheetContext?
    @State private var showingActionMenu = false
    @State private var toast: IMToast.Item?
    @State private var fabOffset: CGSize = .zero
    // Read once at scene-root level so the Exit tile dismisses the whole scene
    // back to the catalog.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        rootContent
            .imToast(item: $toast)
            .imSheet(isPresented: eventSheetPresented) {
                if let context = eventSheet {
                    EventSheetView(
                        event: context.event,
                        defaultDate: context.defaultDate,
                        onSave: saveEvent,
                        onDelete: deleteEvent
                    )
                }
            }
            // The floating hub guarantees the FAB rule: the button fades out
            // of the way while the sheet, the toast, or its own menu is up.
            .imFloatingActions(
                isPresented: $showingActionMenu,
                offset: $fabOffset,
                accessibilityLabel: "Actions"
            ) {
                fabMenu
            }
    }

    /// The scene's root content — the current view over the shared page fill,
    /// so the month and months views ride the same surface.
    private var rootContent: some View {
        ZStack {
            IMTheme.Surface.page.ignoresSafeArea()

            switch currentView {
            case .month: calendarView
            case .months: monthsView
            }
        }
    }

    // MARK: - Calendar view

    private var calendarView: some View {
        CalendarLandingView(
            month: displayedMonth,
            eventCounts: CalendarDates.eventCounts(for: events),
            selectedDate: shownDate,
            events: eventsOnShownDate,
            onSelectDay: { day in
                shownDate = CalendarDates.startOfDay(day)
            },
            onSelectEvent: { event in
                eventSheet = EventSheetContext(event: event, defaultDate: shownDate)
            }
        )
    }

    // MARK: - FAB menu

    /// The `[Add Event, Today]` actions row over the `[Current, Years, Exit]`
    /// nav row.
    private var fabMenu: some View {
        IMActionGrid {
            actionsRow
            navRow
        }
    }

    private var actionsRow: some View {
        IMActionGridRow(
            // Pre-fills the selected day, so pick-a-month → tap-a-day → add
            // keeps working.
            IMActionGridButton(systemImage: "calendar.badge.plus", title: "Add Event") {
                showingActionMenu = false
                eventSheet = EventSheetContext(event: nil, defaultDate: shownDate)
            },
            // Snaps the displayed month and the selected day back to today;
            // greys out only while both already are.
            IMActionGridButton(systemImage: "circle.inset.filled", title: "Today") {
                displayedMonth = CalendarDates.startOfMonth(Date())
                shownDate = CalendarDates.startOfToday
                showingActionMenu = false
            }
            .disabled(isViewingToday)
        )
    }

    /// The Current home tile swaps back to the month view (instant, tab-bar
    /// style, matching the other scenes' view tiles); Years swaps in the
    /// year-sectioned months view; Exit dismisses the whole scene.
    private var navRow: some View {
        IMActionGridRow(
            IMActionGridButton(systemImage: "calendar", title: "Current") {
                resetToMonthView()
            },
            // Swaps in the months view, opened at the displayed month's year.
            // The menu dismissal stays outside the wrap so its fade plays.
            IMActionGridButton(systemImage: "calendar.badge.clock", title: "Years") {
                imInstantSwitch {
                    currentView = .months
                }
                showingActionMenu = false
            },
            IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                dismiss()
            }
        )
    }

    // MARK: - Months view

    /// Year-sectioned months list — the scene's second root view, not a panel
    /// (no push, no back chip). Picking a month sets the displayed month and
    /// swaps back to the month view; the FAB's Current tile is the other way
    /// back.
    private var monthsView: some View {
        CalendarMonthsPicker(
            displayedMonth: displayedMonth,
            onPickMonth: { month in
                let monthStart = CalendarDates.startOfMonth(month)
                imInstantSwitch {
                    displayedMonth = monthStart
                    // Selection follows the month switch: highlight the 1st
                    // and list its events, so the day section reflects the
                    // month just picked instead of clinging to a day from the
                    // previous one. Only the Today tile (or tapping today's
                    // cell) brings today back.
                    shownDate = monthStart
                    currentView = .month
                }
            }
        )
    }

    // MARK: - Derived state

    private var eventsOnShownDate: [EventData] {
        events
            .filter { CalendarDates.isSameDay($0.date, shownDate) }
            .sorted { $0.date < $1.date }
    }

    private var isShownDateToday: Bool {
        CalendarDates.calendar.isDateInToday(shownDate)
    }

    /// True while the Calendar landing view already shows the current month.
    private var isDisplayedMonthCurrent: Bool {
        CalendarDates.isSameMonth(displayedMonth, Date())
    }

    /// True while the Calendar view already shows the current month *and* today
    /// is the selected day — greys out the FAB's Today tile.
    private var isViewingToday: Bool {
        isDisplayedMonthCurrent && isShownDateToday
    }

    private var eventSheetPresented: Binding<Bool> {
        Binding(
            get: { eventSheet != nil },
            set: { if !$0 { eventSheet = nil } }
        )
    }

    // MARK: - Actions

    /// The Current home tile — swaps back to the month view, instantly
    /// (tab-bar style), matching the view-tile convention in the other
    /// scenes. The menu dismissal stays outside the wrap so it still fades
    /// over the already-settled scene.
    private func resetToMonthView() {
        imInstantSwitch {
            currentView = .month
        }
        showingActionMenu = false
    }

    /// Event-sheet save: edit mode writes back over the matching id; new mode
    /// appends.
    private func saveEvent(_ event: EventData) {
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index] = event
            toast = IMToast.Item(text: "Event saved", systemImage: "checkmark.circle.fill")
        } else {
            events.append(event)
            toast = IMToast.Item(text: "Event added", systemImage: "calendar.badge.plus")
        }
        eventSheet = nil
    }

    private func deleteEvent(_ event: EventData) {
        events.removeAll { $0.id == event.id }
        eventSheet = nil
        toast = IMToast.Item(text: "Event deleted", systemImage: "trash.fill")
    }
}

#Preview {
    CalendarScene()
}
