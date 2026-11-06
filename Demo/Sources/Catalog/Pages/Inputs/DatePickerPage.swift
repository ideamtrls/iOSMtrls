import SwiftUI
import iOSMtrls

struct DatePickerPage: View {
    static let entry = ComponentEntry(
        id: "datePicker",
        category: .inputs,
        title: "Date Picker",
        summary: "Flat row with date and time pills",
        systemImage: "calendar.badge.clock",
        keywords: ["IMRowDatePickerStyle", "imRow", "datePickerStyle", "DatePicker", "date", "time", "displayedComponents", "pill", "overlay", "imDatePickerTitle", "calendar", "wheel"]
    ) { DatePickerPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewDatePicker()
                .background(IMTheme.Surface.primary)
        } loaded: {
            TripDates()
        }
    }

}

private struct PreviewDatePicker: View {
    @State private var date = LaunchOptions.clock()

    var body: some View {
        DatePicker("Starts", selection: $date)
            .imDatePickerTitle("Starts")
            .datePickerStyle(.imRow)
    }
}

private struct TripDates: View {
    @State private var departs = tripDay(1, hour: 9)
    @State private var returns = tripDay(5, hour: 18)
    @State private var alarm = tripDay(1, hour: 6, minute: 30)

    var body: some View {
        VStack(spacing: 0) {
            DatePicker("Departs", selection: $departs, in: Date()...)
                .imDatePickerTitle("Departs")
            IMDivider(inset: IMTheme.Spacing.lg)
            DatePicker("Returns", selection: $returns, in: departs..., displayedComponents: .date)
                .imDatePickerTitle("Returns")
            IMDivider(inset: IMTheme.Spacing.lg)
            DatePicker("Wake-up Alarm", selection: $alarm, displayedComponents: .hourAndMinute)
                .imDatePickerTitle("Wake-up Alarm")
            IMDivider(inset: IMTheme.Spacing.lg)
            DatePicker("Booked", selection: .constant(tripDay(-7, hour: 20, minute: 15)))
                .disabled(true)
        }
        .datePickerStyle(.imRow)
        .imCard()
    }
}

/// A day `offset` days from today, at `hour`:`minute`.
private func tripDay(_ offset: Int, hour: Int, minute: Int = 0) -> Date {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    let day = calendar.date(byAdding: .day, value: offset, to: today) ?? today
    return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
}
