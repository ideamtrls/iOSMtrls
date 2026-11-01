import SwiftUI
import iOSMtrls

/// Dual-mode event editor: edit (Save writes back, Delete removes) and new
/// (empty draft, Save appends, no Delete button). New drafts pre-fill
/// 9:00–10:00 on the Home calendar on the provided default day (the selected
/// day). Non-self-labeling inputs carry an `IMFieldLabel` micro-label; the
/// `.imRow` DatePicker labels itself. The draft is seeded in init — the sheet
/// content is recreated on each present.
struct EventSheetView: View {
    @State private var draft: EventData
    private let isNew: Bool
    let onSave: (EventData) -> Void
    let onDelete: (EventData) -> Void

    init(
        event: EventData?,
        defaultDate: Date,
        onSave: @escaping (EventData) -> Void,
        onDelete: @escaping (EventData) -> Void
    ) {
        if let event {
            _draft = State(initialValue: event)
            isNew = false
        } else {
            let day = CalendarDates.startOfDay(defaultDate)
            let at9 = CalendarDates.calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
            let at10 = CalendarDates.calendar.date(byAdding: .hour, value: 1, to: at9) ?? at9
            _draft = State(initialValue: EventData(
                title: "",
                start: at9,
                end: at10,
                calendar: .home
            ))
            isNew = true
        }
        self.onSave = onSave
        self.onDelete = onDelete
    }

    private var canSave: Bool {
        !draft.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Text(isNew ? "New Event" : "Edit Event")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .padding(.top, IMTheme.Spacing.sm)

            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Title")
                IMTextField(text: $draft.title, placeholder: "Title")
            }

            DatePicker("When", selection: $draft.start, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.imRow)

            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Location")
                IMTextField(text: $draft.location, placeholder: "Location")
            }

            formActions
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    /// New mode is Save-only (disabled while the title is blank); edit mode
    /// adds an equal-width destructive Delete beside it.
    @ViewBuilder
    private var formActions: some View {
        if isNew {
            IMFormActions {
                Button("Save") { onSave(draft) }
                    .disabled(!canSave)
            }
        } else {
            IMFormActions {
                Button("Save") { onSave(draft) }
                    .disabled(!canSave)
            } destructive: {
                Button("Delete", role: .destructive) { onDelete(draft) }
            }
        }
    }
}
