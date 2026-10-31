import SwiftUI

/// Flat row widget for SwiftUI's `DatePicker`. `DatePickerStyle` is
/// publicly conformable, so this is the idiomatic extension point — applied
/// via `.datePickerStyle(.imRow)`. The label sits leading, the system compact
/// date/time selector sits trailing — and at accessibility text sizes the
/// selector moves under the label, aligned to its leading edge. A flat row
/// widget — the caller's card/section provides the surface.
///
/// ```
/// DatePicker("Due", selection: $date, displayedComponents: .date)
///     .datePickerStyle(.imRow)
/// ```
public struct IMRowDatePickerStyle: DatePickerStyle {
    /// Creates the row date-picker style.
    nonisolated public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        // Evaluate the bounds once so the range construction doesn't repeat
        // the `??` resolution every render.
        let range = (configuration.minimumDate ?? .distantPast) ... (configuration.maximumDate ?? .distantFuture)
        // The pills grow with the text, so they stack under the label at
        // accessibility sizes.
        return IMPickerRowStack(controlAtAccessibilitySizes: .underLabel) {
            configuration.label
        } control: {
            // Force the system compact selector — the wheel style would
            // overflow a single card row.
            DatePicker(
                selection: configuration.$selection,
                in: range,
                displayedComponents: configuration.displayedComponents
            ) {
                configuration.label
            }
            .labelsHidden()
            .datePickerStyle(.compact)
        }
        .imPickerRow()
    }
}

extension DatePickerStyle where Self == IMRowDatePickerStyle {
    /// Row-style date picker: caller's label leading, system compact
    /// date/time selector trailing (under the label at accessibility text
    /// sizes).
    /// A widget — compose it inside `.imCard()` / `IMSection` / a sheet;
    /// the container supplies the surface.
    public static var imRow: IMRowDatePickerStyle { .init() }
}

// MARK: - Previews

struct DatePickerPreviewContent: View {
    @Binding var due: Date
    @Binding var reminder: Date

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                DatePicker("Due", selection: $due, displayedComponents: .date)
                    .datePickerStyle(.imRow)
                DatePicker("Reminder", selection: $reminder, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.imRow)
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("DatePicker") {
    @Previewable @State var due = Date()
    @Previewable @State var reminder = Date()
    DatePickerPreviewContent(due: $due, reminder: $reminder)
}

#Preview("DatePicker · Dark") {
    @Previewable @State var due = Date()
    @Previewable @State var reminder = Date()
    DatePickerPreviewContent(due: $due, reminder: $reminder)
        .preferredColorScheme(.dark)
}
