import SwiftUI
import iOSMtrls

// MARK: - Event sheet

/// The event editor, in new mode (`event == nil`: a 9:00–10:00 draft on the
/// Home calendar on `defaultDate`, the title focused, Save alone) or edit mode
/// (Delete beside Save). A scrolling form of library pieces: the title and
/// location fields under field labels, then row cards for the time, repeat
/// and alert, calendar and color, and notes. The title stays put above the
/// form and the action row below it, the form softening under both. The form
/// edits an `EventDraft`, whose setters keep its rules; the draft is seeded in
/// init, and the sheet content is recreated on each present.
struct EventSheetView: View {
    private enum Field: Hashable {
        case title, location
    }

    @State private var draft: EventDraft
    @State private var focus: Field?
    private let isNew: Bool
    let onSave: (EventData) -> Void
    let onDelete: (EventData) -> Void

    init(
        event: EventData?,
        defaultDate: Date,
        onSave: @escaping (EventData) -> Void,
        onDelete: @escaping (EventData) -> Void
    ) {
        _draft = State(initialValue: event.map(EventDraft.init(editing:)) ?? EventDraft(newOn: defaultDate))
        // A new event starts at its title, keyboard up.
        _focus = State(initialValue: event == nil ? .title : nil)
        isNew = event == nil
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                textFields
                timeGroup
                repeatGroup
                calendarGroup
                notesGroup
            }
            // The gutter, and room for the cards' shadows inside the scroll
            // view's clip.
            .padding(IMTheme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaBar(edge: .top, spacing: 0) {
            EventSheetTitle(isNew ? "New Event" : "Edit Event")
        }
        .safeAreaBar(edge: .bottom, spacing: 0) {
            formActions
                .padding(.horizontal, IMTheme.Spacing.lg)
        }
    }

    // MARK: Fields

    /// Return on the title moves to the location; Return on the location
    /// puts the keyboard away.
    private var textFields: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            LabeledEventField("Title") {
                IMTextField(text: $draft.title, placeholder: "Title", returnKey: .next) {
                    focus = .location
                }
                .imFocused($focus, equals: .title)
            }
            LabeledEventField("Location") {
                IMTextField(
                    text: $draft.location,
                    placeholder: "Location or video call",
                    autocapitalization: .words,
                    returnKey: .done
                ) {
                    focus = nil
                }
                .imFocused($focus, equals: .location)
            }
        }
    }

    /// All-day turns the pickers date-only; Ends never offers a moment before
    /// Starts.
    private var timeGroup: some View {
        EventFormGroup("Time") {
            Toggle("All-day", isOn: $draft.isAllDay)
            DatePicker("Starts", selection: $draft.start, displayedComponents: dateComponents)
            DatePicker("Ends", selection: $draft.end, in: draft.start..., displayedComponents: dateComponents)
        }
        .toggleStyle(.imRow)
        .datePickerStyle(.imRow)
    }

    private var repeatGroup: some View {
        EventFormGroup("Repeat and alert") {
            IMMenuPicker("Repeat", selection: $draft.repeatRule, options: EventRepeat.allCases, display: \.title)
            IMMenuPicker("Alert", selection: $draft.alert, options: EventAlert.allCases, display: \.title)
        }
    }

    /// The color follows the calendar until one is picked for this event.
    private var calendarGroup: some View {
        EventFormGroup("Calendar and color") {
            IMMenuPicker("Calendar", selection: $draft.calendar, options: EventCalendar.allCases, display: \.title)
            IMColorPicker("Event color", selection: $draft.color, supportsOpacity: false)
        }
    }

    private var notesGroup: some View {
        EventFormGroup("Notes") {
            IMTextEditor(text: $draft.notes, placeholder: "Directions, links, what to bring")
        }
    }

    private var dateComponents: DatePickerComponents {
        draft.isAllDay ? .date : [.date, .hourAndMinute]
    }

    // MARK: Actions

    /// New mode is Save alone; edit mode adds Delete, which asks first. Save
    /// waits for a title.
    @ViewBuilder
    private var formActions: some View {
        if isNew {
            IMFormActions {
                Button("Save", action: save)
                    .disabled(!draft.canSave)
            }
        } else {
            IMFormActions {
                Button("Save", action: save)
                    .disabled(!draft.canSave)
            } destructive: {
                Button("Delete", role: .destructive) { onDelete(draft.saved) }
            }
        }
    }

    private func save() {
        guard draft.canSave else { return }
        onSave(draft.saved)
    }
}

// MARK: - Pieces

/// The sheet's centered title, a VoiceOver heading.
private struct EventSheetTitle: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(IMTheme.Text.primary)
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity)
            .padding(.vertical, IMTheme.Spacing.sm)
    }
}

/// A text field in a bare card under its field label, which keeps the field
/// named once it's filled.
private struct LabeledEventField<Field: View>: View {
    let label: String
    let field: Field

    init(_ label: String, @ViewBuilder field: () -> Field) {
        self.label = label
        self.field = field()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel(label)
            field
                .imCard()
        }
    }
}

/// A titled group of rows, the library's row-card recipe: a section header
/// over the rows stacked bare in a bare card. The rows pad themselves, so the
/// card adds no padding of its own.
private struct EventFormGroup<Rows: View>: View {
    let title: String
    let rows: Rows

    init(_ title: String, @ViewBuilder rows: () -> Rows) {
        self.title = title
        self.rows = rows()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader(title)
            VStack(spacing: 0) {
                rows
            }
            .imCard()
        }
    }
}

// MARK: - Draft

/// The event form's working copy. The form binds to these properties, and
/// their setters keep the form's rules:
/// - Moving Starts moves Ends with it, keeping the event's length (whole
///   days while all-day).
/// - Ends can't be set before Starts.
/// - All-day on keeps the times of day; All-day off brings them back — the
///   event's own, or 9:00–10:00 when it has none (a new event, or an all-day
///   event that never had times).
/// - The color follows the calendar until one is picked; a picked color is
///   this event's alone.
///
/// While all-day, `start` and `end` hold their days' starts; `saved` puts
/// the kept times back, so an all-day event remembers them for next time.
private struct EventDraft {
    private var event: EventData
    /// The times of day a timed event runs, kept while all-day is on.
    private var times: EventTimes

    /// A 9:00–10:00 draft on the Home calendar on `day`.
    init(newOn day: Date) {
        let day = CalendarDates.startOfDay(day)
        times = .defaultTimes
        event = EventData(title: "", start: times.start(on: day), end: times.end(on: day), calendar: .home)
    }

    init(editing event: EventData) {
        self.event = event
        if event.isAllDay {
            let start = CalendarDates.startOfDay(event.start)
            let end = CalendarDates.startOfDay(event.end)
            // An all-day event saved here keeps its times; one that runs
            // midnight to midnight (the sample events) has none.
            let keepsTimes = event.start != start || event.end != end
            times = keepsTimes ? EventTimes(from: event.start, to: event.end) : .defaultTimes
            self.event.start = start
            self.event.end = end
        } else {
            times = EventTimes(from: event.start, to: event.end)
        }
    }

    var title: String {
        get { event.title }
        set { event.title = newValue }
    }

    var location: String {
        get { event.location }
        set { event.location = newValue }
    }

    var repeatRule: EventRepeat {
        get { event.repeatRule }
        set { event.repeatRule = newValue }
    }

    var alert: EventAlert {
        get { event.alert }
        set { event.alert = newValue }
    }

    var notes: String {
        get { event.notes }
        set { event.notes = newValue }
    }

    /// Choosing a calendar recolors the event unless a color was picked.
    var calendar: EventCalendar {
        get { event.calendar }
        set { event.calendar = newValue }
    }

    /// The calendar's color until one is picked; picking sets the override.
    var color: Color {
        get { event.tint }
        set { event.colorOverride = newValue }
    }

    /// Moving Starts carries Ends along, keeping the length — exactly while
    /// timed, in whole days while all-day.
    var start: Date {
        get { event.start }
        set {
            if event.isAllDay {
                let day = CalendarDates.startOfDay(newValue)
                let days = CalendarDates.calendar.dateComponents([.day], from: event.start, to: day).day ?? 0
                event.start = day
                event.end = CalendarDates.calendar.date(byAdding: .day, value: days, to: event.end) ?? event.end
            } else {
                let length = event.end.timeIntervalSince(event.start)
                event.start = newValue
                event.end = newValue.addingTimeInterval(length)
            }
        }
    }

    /// Never before Starts.
    var end: Date {
        get { event.end }
        set {
            let end = event.isAllDay ? CalendarDates.startOfDay(newValue) : newValue
            event.end = max(end, event.start)
        }
    }

    /// On: keeps the times of day and shows the days the event touches. Off:
    /// puts the kept times back on those days — an hour long if that would
    /// end before it starts.
    var isAllDay: Bool {
        get { event.isAllDay }
        set {
            guard newValue != event.isAllDay else { return }
            if newValue {
                times = EventTimes(from: event.start, to: event.end)
                let lastDay = event.lastDay
                event.start = CalendarDates.startOfDay(event.start)
                event.end = lastDay
            } else {
                let start = times.start(on: event.start)
                let end = times.end(on: event.end)
                event.start = start
                event.end = end > start ? end : start.addingTimeInterval(EventTimes.defaultLength)
            }
            event.isAllDay = newValue
        }
    }

    /// Save waits for a title.
    var canSave: Bool {
        !event.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The event Save stores: the title and location trimmed, an all-day
    /// event carrying its kept times, and never an end before the start.
    var saved: EventData {
        var saved = event
        saved.title = event.title.trimmingCharacters(in: .whitespacesAndNewlines)
        saved.location = event.location.trimmingCharacters(in: .whitespacesAndNewlines)
        if saved.isAllDay {
            saved.start = times.start(on: event.start)
            saved.end = times.end(on: event.end)
        }
        saved.end = max(saved.end, saved.start)
        return saved
    }
}

/// The times of day a timed event starts and ends, kept apart from its days
/// so All-day can hide them and bring them back.
private struct EventTimes {
    let startTime: DateComponents
    let endTime: DateComponents

    /// 9:00–10:00, a new event's times.
    static let defaultTimes = EventTimes(
        startTime: DateComponents(hour: 9, minute: 0),
        endTime: DateComponents(hour: 10, minute: 0)
    )

    /// One hour, the length an event gets when its kept times don't fit its
    /// days.
    static let defaultLength: TimeInterval = 60 * 60

    init(startTime: DateComponents, endTime: DateComponents) {
        self.startTime = startTime
        self.endTime = endTime
    }

    init(from start: Date, to end: Date) {
        startTime = CalendarDates.calendar.dateComponents([.hour, .minute], from: start)
        endTime = CalendarDates.calendar.dateComponents([.hour, .minute], from: end)
    }

    func start(on day: Date) -> Date {
        Self.time(startTime, on: day)
    }

    func end(on day: Date) -> Date {
        Self.time(endTime, on: day)
    }

    private static func time(_ time: DateComponents, on day: Date) -> Date {
        CalendarDates.calendar.date(
            bySettingHour: time.hour ?? 0,
            minute: time.minute ?? 0,
            second: 0,
            of: day
        ) ?? day
    }
}
