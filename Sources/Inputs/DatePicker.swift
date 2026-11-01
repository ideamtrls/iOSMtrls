import SwiftUI

/// Flat row widget for SwiftUI's `DatePicker`. `DatePickerStyle` is
/// publicly conformable, so this is the idiomatic extension point — applied
/// via `.datePickerStyle(.imRow)`. The label sits leading and the value sits
/// trailing as pills drawn to the system compact picker's look — a date pill
/// for `.date`, a time pill for `.hourAndMinute`, side by side for both —
/// each sized for its own text, so the selection always shows in full
/// ("Dec 31, 2027"). Tapping a pill opens the system picker in a popover
/// anchored to it: the graphical calendar for the date, the wheel for the
/// time, bound to the selection and limited to the picker's range. At
/// accessibility text sizes the pills move under the label, aligned to its
/// leading edge. A flat row widget — the caller's card/section provides the
/// surface.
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
            IMDatePickerPills(
                selection: configuration.$selection,
                range: range,
                components: configuration.displayedComponents
            )
            // Like the system picker's: a group named by the row's label
            // around the pills.
            .accessibilityElement(children: .contain)
            .accessibilityLabel { _ in configuration.label }
        }
        .imPickerRow()
    }
}

extension DatePickerStyle where Self == IMRowDatePickerStyle {
    /// Row-style date picker: caller's label leading, date/time pills
    /// trailing (under the label at accessibility text sizes) that open the
    /// system calendar or time wheel in a popover.
    /// A widget — compose it inside `.imCard()` / `IMSection` / a sheet;
    /// the container supplies the surface.
    public static var imRow: IMRowDatePickerStyle { .init() }
}

// MARK: - Pills

/// The system compact picker's pill geometry, measured on iOS 26: 12 pt
/// beside the text, 7 pt above and below, at least 36 pt tall wherever the
/// picker shows the time, 4 pt between the date and time pills. Fixed, like
/// the system control's — they don't follow the spacing tokens.
private enum IMDatePickerPillMetrics {
    static let horizontalPadding: CGFloat = 12
    static let verticalPadding: CGFloat = 7
    static let minimumHeightWithTime: CGFloat = 36
    static let spacing: CGFloat = 4
    /// The system compact picker's calendar width.
    static let calendarWidth: CGFloat = 320
}

/// The row's trailing control: a date pill and/or a time pill. Below the
/// accessibility text sizes they stay side by side at their own size (the
/// label wraps instead); at accessibility sizes, where the row stacks them
/// under its label, the time pill wraps under the date pill when the two
/// don't fit one line.
private struct IMDatePickerPills: View {
    @Binding var selection: Date
    let range: ClosedRange<Date>
    let components: DatePickerComponents

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: IMDatePickerPillMetrics.spacing) { pills }
                VStack(alignment: .leading, spacing: IMDatePickerPillMetrics.spacing) { pills }
            }
        } else {
            HStack(spacing: IMDatePickerPillMetrics.spacing) { pills }
                .fixedSize()
        }
    }

    @ViewBuilder
    private var pills: some View {
        let showsDate = components.contains(.date)
        let showsTime = components.contains(.hourAndMinute)
        let minimumHeight = showsTime ? IMDatePickerPillMetrics.minimumHeightWithTime : nil
        if showsDate {
            IMDatePickerPill(
                part: .date,
                selection: $selection,
                range: range,
                minimumHeight: minimumHeight,
                // Alone, the system pill is named for the control and valued
                // with its text; beside the time pill it is named by its text.
                accessibilityName: showsTime ? nil : "Date Picker"
            )
        }
        if showsTime {
            IMDatePickerPill(
                part: .time,
                selection: $selection,
                range: range,
                minimumHeight: minimumHeight,
                accessibilityName: showsDate ? nil : "Time Picker"
            )
        }
    }
}

/// One pill: the selection's date or time as text on a tertiary-fill
/// capsule — a button that opens the system picker for that part in a
/// popover anchored to it (kept a popover on iPhone). Its text takes the
/// accent color while the popover is open, and dims when disabled.
private struct IMDatePickerPill: View {
    enum Part {
        case date, time
    }

    let part: Part
    @Binding var selection: Date
    let range: ClosedRange<Date>
    let minimumHeight: CGFloat?
    /// The element's name when the pill stands alone, which then carries its
    /// text as the value; `nil` names the pill by its text.
    let accessibilityName: String?

    @State private var isPresented = false
    @State private var arrowEdge: Edge?
    @Environment(\.locale) private var locale
    @Environment(\.calendar) private var calendar
    @Environment(\.timeZone) private var timeZone
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.imTokens) private var tokens

    var body: some View {
        Button {
            isPresented = true
        } label: {
            Text(text)
                // The system time pill's digits are tabular, so its width
                // holds as the minutes change; the date pill's aren't.
                .font(part == .time ? tokens.typography.body.monospacedDigit() : tokens.typography.body)
                .foregroundStyle(foreground)
                .padding(.horizontal, IMDatePickerPillMetrics.horizontalPadding)
                .padding(.vertical, IMDatePickerPillMetrics.verticalPadding)
                .frame(minHeight: minimumHeight)
                .background(Capsule().fill(Color(uiColor: .tertiarySystemFill)))
                .imMinimumHitArea()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityName ?? "", isEnabled: accessibilityName != nil)
        .accessibilityValue(text, isEnabled: accessibilityName != nil)
        // Open above or below the pill, toward the more room in its scroll
        // view — beside it, the popover would cover the row.
        .onGeometryChange(for: Edge?.self, of: Self.arrowEdge) { arrowEdge = $0 }
        .popover(isPresented: $isPresented, arrowEdge: arrowEdge) {
            picker
                .presentationCompactAdaptation(.popover)
        }
    }

    /// "Nov 2, 2026" / "9:00 AM", in the environment's locale, calendar and
    /// time zone.
    private var text: String {
        switch part {
        case .date:
            return selection.formatted(Date.FormatStyle(
                date: .abbreviated,
                time: .omitted,
                locale: locale,
                calendar: calendar,
                timeZone: timeZone
            ))
        case .time:
            // The locale's short time style, as the system pill shows it:
            // "9:00 AM", and "09:00" in en_GB, where `Date.FormatStyle`'s
            // `.shortened` reads "9:00".
            let formatter = DateFormatter()
            formatter.locale = locale
            formatter.calendar = calendar
            formatter.timeZone = timeZone
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            return formatter.string(from: selection)
        }
    }

    /// The popover's arrow edge: `.top` (the popover below the pill) when
    /// the enclosing scroll view shows at least as much room below the pill
    /// as above it, `.bottom` (above) otherwise; outside a scroll view, `nil`
    /// leaves the side to the system.
    nonisolated private static func arrowEdge(_ proxy: GeometryProxy) -> Edge? {
        guard let visible = proxy.bounds(of: .scrollView) else { return nil }
        let roomAbove = -visible.minY
        let roomBelow = visible.maxY - proxy.size.height
        return roomBelow >= roomAbove ? .top : .bottom
    }

    private var foreground: Color {
        if isPresented && isEnabled { return Color.accentColor }
        return IMTheme.controlForeground(enabled: isEnabled, role: nil, semantic: tokens.semantic)
    }

    /// The system picker for this pill's part: the graphical calendar at the
    /// system compact picker's 320 pt width, the time wheel at its own size.
    @ViewBuilder
    private var picker: some View {
        switch part {
        case .date:
            DatePicker("", selection: $selection, in: range, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .frame(width: IMDatePickerPillMetrics.calendarWidth)
        case .time:
            DatePicker("", selection: $selection, in: range, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
        }
    }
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
