import SwiftUI
import iOSMtrls

struct DatePickerPage: View {
    static let entry = ComponentEntry(
        id: "datePicker",
        category: .inputs,
        title: "Date Picker",
        summary: "Flat row with date and time pills",
        systemImage: "calendar.badge.clock",
        keywords: ["IMRowDatePickerStyle", "imRow", "datePickerStyle", "DatePicker", "date", "time", "displayedComponents", "pill", "popover", "calendar", "wheel"],
        related: ["calendar", "toggle", "colorPicker", "calendarScene"]
    ) { DatePickerPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewDatePicker()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewDatePicker()
                .imCard()
        } playground: {
            DatePickerPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Date and time") {
                    FlatDatePicker()
                } card: {
                    CardDatePicker()
                }
                ExamplePair("Stacked") {
                    FlatDatePickers()
                } card: {
                    CardDatePickers()
                }
            }

            ExampleGroup("States") {
                Example("Disabled") {
                    // example: Disabled
                    DatePicker("Starts", selection: .constant(Date()))
                        .datePickerStyle(.imRow)
                        .disabled(true)
                        .imCard()
                    // end example
                }
            }

            ExampleGroup("Content") {
                Example("Date only") {
                    BirthdayPicker()
                }
                Example("Time only") {
                    AlarmPicker()
                }
                Example("Limited range") {
                    UpcomingPicker()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(".datePickerStyle(_:)", type: "IMRowDatePickerStyle", "Pass `.imRow`. Leading headline label, trailing date and time pills with 22 pt above and below them. Each pill shows its part in full (“Nov 1, 2026”, “9:41 AM”) and opens the system calendar or time wheel in a popover."),
        .init("title", type: "String", "The `DatePicker`'s own title. Shown as a headline; also names the control for VoiceOver."),
        .init("selection", type: "Binding<Date>", "The chosen date."),
        .init("in", type: "ClosedRange<Date> / PartialRangeFrom<Date> / PartialRangeThrough<Date>", default: "unbounded", "Earliest and latest selectable dates, read from the `DatePicker` itself. The calendar and wheel offer nothing outside it."),
        .init("displayedComponents", type: "DatePickerComponents", default: "[.hourAndMinute, .date]", "Which pills to show: `.date` (opens the calendar), `.hourAndMinute` (opens the wheel), or both side by side."),
        .init(".disabled(_:)", type: "Bool", default: "false", "SwiftUI's enabled environment. The pills keep their fill and the text takes `IMTheme.Icon.disabled`, so the value stays readable; they don't open."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the row's spacing for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The title, then each pill as a button named by its text (“Nov 1, 2026”, “9:41 AM”); a pill on its own reads “Date Picker” or “Time Picker” with its text as the value, as the system pill does. Double-tap opens the system calendar or time wheel in a popover; a disabled pill reads as dimmed."),
        .dynamicType("The label uses the headline style and wraps; the pills use the body style and grow with text size. At accessibility sizes the pills move under the label, aligned with its leading edge, the time pill under the date pill when the two don't fit one line."),
        .reduceMotion("No motion of its own. The popover uses the system presentation."),
    ]
}

private struct PreviewDatePicker: View {
    @State private var date = Date()

    var body: some View {
        DatePicker("Starts", selection: $date)
            .datePickerStyle(.imRow)
    }
}

// example: Date and time / Flat
private struct FlatDatePicker: View {
    @State private var date = Date()

    var body: some View {
        DatePicker("Starts", selection: $date)
            .datePickerStyle(.imRow)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Date and time / Card
private struct CardDatePicker: View {
    @State private var date = Date()

    var body: some View {
        DatePicker("Starts", selection: $date)
            .datePickerStyle(.imRow)
            .imCard()
    }
}
// end example

// example: Stacked / Flat
private struct FlatDatePickers: View {
    @State private var starts = Date()
    @State private var ends = Date().addingTimeInterval(3600)

    var body: some View {
        VStack(spacing: 0) {
            DatePicker("Starts", selection: $starts)
            IMDivider(inset: IMTheme.Spacing.lg)
            DatePicker("Ends", selection: $ends)
        }
        .datePickerStyle(.imRow)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Stacked / Card
private struct CardDatePickers: View {
    @State private var starts = Date()
    @State private var ends = Date().addingTimeInterval(3600)

    var body: some View {
        VStack(spacing: 0) {
            DatePicker("Starts", selection: $starts)
            IMDivider(inset: IMTheme.Spacing.lg)
            DatePicker("Ends", selection: $ends)
        }
        .datePickerStyle(.imRow)
        .imCard()
    }
}
// end example

// example: Date only
private struct BirthdayPicker: View {
    @State private var birthday = Date()

    var body: some View {
        DatePicker("Birthday", selection: $birthday, displayedComponents: .date)
            .datePickerStyle(.imRow)
            .imCard()
    }
}
// end example

// example: Time only
private struct AlarmPicker: View {
    @State private var alarm = Date()

    var body: some View {
        DatePicker("Alarm", selection: $alarm, displayedComponents: .hourAndMinute)
            .datePickerStyle(.imRow)
            .imCard()
    }
}
// end example

// example: Limited range
private struct UpcomingPicker: View {
    @State private var pickup = Date()

    var body: some View {
        DatePicker("Pickup", selection: $pickup, in: Date()..., displayedComponents: .date)
            .datePickerStyle(.imRow)
            .imCard()
    }
}
// end example

/// Displayed components, live.
private struct DatePickerPlayground: View {
    @State private var components = Components.both
    @State private var futureOnly = false
    @State private var date = Date()

    var body: some View {
        Playground {
            DatePicker(
                "Starts",
                selection: $date,
                in: (futureOnly ? Date() : Date.distantPast)...,
                displayedComponents: components.value
            )
            .datePickerStyle(.imRow)
            .imCard()
        } controls: {
            PlaygroundRow("Show") {
                IMSegmentedControl(
                    selection: $components,
                    options: Components.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            Toggle("Future dates only", isOn: $futureOnly)
                .toggleStyle(.imRow)
        } code: {
            "DatePicker("
            "    \"Starts\","
            "    selection: $date,"
            if futureOnly {
                "    in: Date()...,"
            }
            "    displayedComponents: \(components.code)"
            ")"
            ".datePickerStyle(.imRow)"
        }
    }

    enum Components: CaseIterable {
        case both, date, time

        var title: String {
            switch self {
            case .both: "Both"
            case .date: "Date"
            case .time: "Time"
            }
        }

        var value: DatePickerComponents {
            switch self {
            case .both: [.date, .hourAndMinute]
            case .date: .date
            case .time: .hourAndMinute
            }
        }

        var code: String {
            switch self {
            case .both: "[.date, .hourAndMinute]"
            case .date: ".date"
            case .time: ".hourAndMinute"
            }
        }
    }
}
