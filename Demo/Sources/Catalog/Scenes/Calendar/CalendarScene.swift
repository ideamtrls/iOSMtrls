import SwiftUI
import iOSMtrls

/// Bottom room the month and years views leave so their last content clears
/// the FAB.
@MainActor let calendarFabClearance: CGFloat = IMFloatingActionButton.diameter + IMTheme.Spacing.xl

/// Calendar scene root: a single-month calendar (the landing view) whose day
/// taps show that day's agenda as a timeline beneath the grid, and whose
/// press-and-hold peeks at a day's agenda without leaving the selected one,
/// plus a year-sectioned months view the FAB's Years tile swaps in — two root
/// views exchanged with `imInstantSwitch`, like Social's Feed/Alerts. Nothing
/// pushes, so the scene owns no `NavigationStack` (the Account precedent). All
/// state lives here as plain `@State`; sub-views are pure. The toast, the
/// event sheet, the delete confirmation above it, and the day peek attach on
/// the root content, and the `.imFloatingActions` hub wraps the scene, fading
/// out of the way while any of them, or its own menu, is up.
public struct CalendarScene: View {
    /// Event-sheet context: `event == nil` presents the sheet in new mode,
    /// pre-filled to `defaultDate` (the selected day).
    private struct EventSheetContext {
        var event: EventData?
        var defaultDate: Date
    }

    /// The scene's two root views, swapped by the FAB's Years/Month tiles.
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
    /// The day pressed and held — its peek is up while it's set.
    @State private var peekDay: Date?
    @State private var eventSheet: EventSheetContext?
    @State private var showingActionMenu = false
    @State private var toast: IMToast.Item?
    @State private var alert: IMAlert.Item?
    @State private var fabOffset: CGSize = .zero
    // Read once at scene-root level so the Exit tile dismisses the whole scene
    // back to the catalog.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        rootContent
            .imToast(item: $toast)
            .imSheet(isPresented: eventSheetPresented, title: eventSheetTitle, surface: .page) {
                if let context = eventSheet {
                    EventSheetView(
                        event: context.event,
                        defaultDate: context.defaultDate,
                        onSave: saveEvent,
                        onDelete: confirmDelete
                    )
                }
            }
            // After the sheet, so Delete's confirmation covers it.
            .imAlert(item: $alert)
            // The day peek: a held day's agenda over the blurred scene, above
            // its Add Event / Open Day row.
            .imActionsOverlay(isPresented: peekPresented) {
                if let day = peekDay {
                    DayPeek(
                        day: day,
                        events: events,
                        onAddEvent: { addEvent(on: day) },
                        onOpenDay: { openDay(day) }
                    )
                }
            }
            // The floating hub guarantees the FAB rule: the button fades out
            // of the way while the sheet, the alert, the toast, the day peek,
            // or its own menu is up.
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

            calendarView
                .imKeepsPlace(isShowing: currentView == .month)
            monthsView
                .imKeepsPlace(isShowing: currentView == .months)
        }
    }

    // MARK: - Calendar view

    private var calendarView: some View {
        CalendarLandingView(
            month: displayedMonth,
            selectedDate: shownDate,
            events: events,
            onSelectDay: { day in
                shownDate = CalendarDates.startOfDay(day)
            },
            onPeekDay: { day in
                peekDay = CalendarDates.startOfDay(day)
            },
            // An occurrence opens its series: the stored event, with its own
            // dates.
            onSelectEvent: { occurrence in
                let series = events.first { $0.id == occurrence.id } ?? occurrence
                eventSheet = EventSheetContext(event: series, defaultDate: shownDate)
            }
        )
    }

    // MARK: - FAB menu

    /// The `[Add Event, Today]` actions row over the `[Month, Years, Exit]`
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

    /// The Month tile swaps back to the month view (instant, tab-bar style,
    /// matching the other scenes' view tiles); Years swaps in the
    /// year-sectioned months view; Exit dismisses the whole scene.
    private var navRow: some View {
        IMActionGridRow(
            IMActionGridButton(systemImage: "calendar", title: "Month", active: currentView == .month) {
                resetToMonthView()
            },
            // Swaps in the months view, opened at the displayed month's year.
            // The menu dismissal stays outside the wrap so its fade plays.
            IMActionGridButton(systemImage: "calendar.badge.clock", title: "Years", active: currentView == .months) {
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
    /// swaps back to the month view; the FAB's Month tile is the other way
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

    /// "New Event" or "Edit Event" while the sheet is up.
    private var eventSheetTitle: String? {
        eventSheet.map { $0.event == nil ? "New Event" : "Edit Event" }
    }

    private var peekPresented: Binding<Bool> {
        Binding(
            get: { peekDay != nil },
            set: { if !$0 { peekDay = nil } }
        )
    }

    private var eventSheetPresented: Binding<Bool> {
        Binding(
            get: { eventSheet != nil },
            set: { if !$0 { eventSheet = nil } }
        )
    }

    // MARK: - Actions

    /// The Month tile — swaps back to the month view, instantly
    /// (tab-bar style), matching the view-tile convention in the other
    /// scenes. The menu dismissal stays outside the wrap so it still fades
    /// over the already-settled scene.
    private func resetToMonthView() {
        imInstantSwitch {
            currentView = .month
        }
        showingActionMenu = false
    }

    /// The peek's Add Event: closes the peek and opens the new-event sheet
    /// on the held day. The selection stays put until Save, which moves it
    /// to the new event's day.
    private func addEvent(on day: Date) {
        peekDay = nil
        eventSheet = EventSheetContext(event: nil, defaultDate: day)
    }

    /// The peek's Open Day: selects the held day and shows its month — the
    /// two move together — and closes the peek.
    private func openDay(_ day: Date) {
        displayedMonth = CalendarDates.startOfMonth(day)
        shownDate = CalendarDates.startOfDay(day)
        peekDay = nil
    }

    /// Event-sheet save: edit mode writes back over the matching id; new mode
    /// appends. An event saved onto other days takes the selection (and the
    /// month) to its first day, so it's in view when the sheet closes.
    private func saveEvent(_ event: EventData) {
        if let index = events.firstIndex(where: { $0.id == event.id }) {
            events[index] = event
            toast = IMToast.Item(text: "Event updated", systemImage: "checkmark.circle.fill")
        } else {
            events.append(event)
            toast = IMToast.Item(text: "Event added", systemImage: "calendar.badge.plus")
        }
        if !event.occurs(on: shownDate) {
            shownDate = event.firstDay
            displayedMonth = CalendarDates.startOfMonth(event.firstDay)
        }
        eventSheet = nil
    }

    /// The sheet's Delete asks first; Cancel leaves the sheet open.
    private func confirmDelete(_ event: EventData) {
        let title = events.first { $0.id == event.id }?.title ?? event.title
        alert = IMAlert.Item(
            title: "Delete event?",
            message: "“\(title)” will be removed from your calendar.",
            confirm: IMAlert.Action(label: "Delete", role: .destructive) {
                deleteEvent(event)
            },
            cancel: IMAlert.Action(label: "Cancel")
        )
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
