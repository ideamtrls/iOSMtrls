import SwiftUI

/// Flat row widget for SwiftUI's `DatePicker`. `DatePickerStyle` is
/// publicly conformable, so this is the idiomatic extension point — applied
/// via `.datePickerStyle(.imRow)`. The label sits leading and the value sits
/// trailing as pills drawn to the system compact picker's look — a date pill
/// for `.date`, a time pill for `.hourAndMinute`, side by side for both —
/// each sized for its own text, so the selection always shows in full
/// ("Dec 31, 2027"). Tapping a pill blurs the whole screen and shows the row's
/// label over the system picker on a card: the calendar and time together,
/// the calendar alone for a date, the wheel alone for a time, bound to the
/// selection and limited to the picker's range. Changes apply as they're made
/// and a tap outside closes it. It presents above everything, so it covers the
/// screen from inside a sheet too. SwiftUI's label can't cross into a
/// presentation, so the overlay names the field from `.imDatePickerTitle(_:)`
/// on the `DatePicker`. At
/// accessibility text sizes the pills move under the label, aligned to its
/// leading edge. A flat row widget — the caller's card/section provides the
/// surface.
///
/// ```
/// DatePicker("Due", selection: $date, displayedComponents: .date)
///     .imDatePickerTitle("Due")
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

extension EnvironmentValues {
    @Entry var imDatePickerTitle: String?
}

extension View {
    /// Names a `.imRow` date picker's field in the overlay its pills open.
    /// Pass the same text as the `DatePicker`'s label.
    public func imDatePickerTitle(_ title: String) -> some View {
        environment(\.imDatePickerTitle, title)
    }
}

extension DatePickerStyle where Self == IMRowDatePickerStyle {
    /// Row-style date picker: caller's label leading, date/time pills
    /// trailing (under the label at accessibility text sizes) that open the
    /// label and the system picker over the blurred screen.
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
}

/// The row's trailing control: a date pill and/or a time pill. Below the
/// accessibility text sizes they stay side by side at their own size (the
/// label wraps instead); at accessibility sizes, where the row stacks them
/// under its label, the time pill wraps under the date pill when the two
/// don't fit one line (`IMDatePickerPillsLayout`).
private struct IMDatePickerPills: View {
    @Binding var selection: Date
    let range: ClosedRange<Date>
    let components: DatePickerComponents

    @State private var isPresented = false
    @Environment(\.imDatePickerTitle) private var title
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // One set of pills in one layout, so each pill keeps its identity
        // when the time pill wraps.
        IMDatePickerPillsLayout(wraps: dynamicTypeSize.isAccessibilitySize) { pills }
            .fullScreenCover(isPresented: $isPresented) {
                IMDatePickerOverlay(
                    selection: $selection,
                    range: range,
                    components: components,
                    title: title
                ) {
                    imInstantSwitch { isPresented = false }
                }
                .presentationBackground(.clear)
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
                selection: selection,
                isOpen: isPresented,
                onOpen: open,
                minimumHeight: minimumHeight,
                // Alone, the system pill is named for the control and valued
                // with its text; beside the time pill it is named by its text.
                accessibilityName: showsTime ? nil : "Date Picker"
            )
        }
        if showsTime {
            IMDatePickerPill(
                part: .time,
                selection: selection,
                isOpen: isPresented,
                onOpen: open,
                minimumHeight: minimumHeight,
                accessibilityName: showsDate ? nil : "Time Picker"
            )
        }
    }

    private func open() {
        imInstantSwitch { isPresented = true }
    }
}

/// What a pill opens: the blurred screen with the field's name as a section
/// header over the system picker on a solid card, low on the screen where the remote's tiles sit. The
/// cover carries no motion of its own, so the backdrop fades in here.
private struct IMDatePickerOverlay: View {
    @Binding var selection: Date
    let range: ClosedRange<Date>
    let components: DatePickerComponents
    let title: String?
    let onDismiss: () -> Void

    @State private var isShowing = false
    @Environment(\.imTokens) private var tokens

    var body: some View {
        IMModalBackdrop(dismiss: .dismiss(onDismiss: onDismiss)) {
            VStack(alignment: .leading, spacing: tokens.spacing.sm) {
                if let title {
                    IMSectionHeader(title)
                        .accessibilityAddTraits(.isHeader)
                }
                picker
                    .padding(tokens.spacing.lg)
                    .imCard(padding: EdgeInsets())
            }
            .padding(.horizontal, tokens.spacing.lg)
            .padding(.bottom, tokens.spacing.xxl)
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .opacity(isShowing ? 1 : 0)
        .animation(tokens.motion.overlayFade, value: isShowing)
        .onAppear { isShowing = true }
    }

    @ViewBuilder
    private var picker: some View {
        if components.contains(.date) {
            DatePicker("", selection: $selection, in: range, displayedComponents: components)
                .datePickerStyle(.graphical)
                .labelsHidden()
        } else {
            DatePicker("", selection: $selection, in: range, displayedComponents: components)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
        }
    }
}

/// Lays the pills out side by side, `IMDatePickerPillMetrics.spacing` apart,
/// at their own size, centered on the row's height — at whatever width it is
/// offered, like a fixed-size `HStack`. With `wraps` (at accessibility text
/// sizes), when the two don't fit the offered width the time pill goes under
/// the date pill instead, leading-aligned, the same spacing below, and a pill
/// wider than the width is offered that width so its text wraps. One layout
/// for both arrangements: the pills are the same subviews either way.
private struct IMDatePickerPillsLayout: Layout {
    let wraps: Bool

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        frames(for: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, frame) in zip(subviews, frames(for: proposal, subviews: subviews).frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    /// Each pill's frame in the layout's space, and the size they span.
    private func frames(for proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        let spacing = IMDatePickerPillMetrics.spacing
        let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
        let gaps = spacing * CGFloat(max(0, ideal.count - 1))
        let rowWidth = ideal.reduce(0) { $0 + $1.width } + gaps
        let width = proposal.width ?? .infinity
        if !wraps || rowWidth <= width {
            let rowHeight = ideal.map(\.height).max() ?? 0
            var x: CGFloat = 0
            var frames: [CGRect] = []
            for size in ideal {
                frames.append(CGRect(origin: CGPoint(x: x, y: (rowHeight - size.height) / 2), size: size))
                x += size.width + spacing
            }
            return (CGSize(width: rowWidth, height: rowHeight), frames)
        }
        var y: CGFloat = 0
        var frames: [CGRect] = []
        for (subview, idealSize) in zip(subviews, ideal) {
            let size = idealSize.width > width
                ? subview.sizeThatFits(ProposedViewSize(width: width, height: nil))
                : idealSize
            frames.append(CGRect(origin: CGPoint(x: 0, y: y), size: size))
            y += size.height + spacing
        }
        let columnWidth = frames.map(\.width).max() ?? 0
        return (CGSize(width: columnWidth, height: max(0, y - spacing)), frames)
    }
}

/// The pill's button style: dims the label while pressed, like `.plain`, but
/// never fades it for `.disabled`. A disabled pill dims once — its text takes
/// the disabled color — and keeps its capsule fill, so the value stays readable.
private struct IMDatePickerPillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? IMTheme.Press.glyphOpacity : 1)
    }
}

/// One pill: the selection's date or time as text on a tertiary-fill capsule
/// — a button that opens the picker overlay. Its text takes the accent color
/// while the overlay is open, and dims when disabled.
private struct IMDatePickerPill: View {
    enum Part {
        case date, time
    }

    let part: Part
    let selection: Date
    let isOpen: Bool
    let onOpen: () -> Void
    let minimumHeight: CGFloat?
    /// The element's name when the pill stands alone, which then carries its
    /// text as the value; `nil` names the pill by its text.
    let accessibilityName: String?

    @Environment(\.locale) private var locale
    @Environment(\.calendar) private var calendar
    @Environment(\.timeZone) private var timeZone
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.imTokens) private var tokens

    var body: some View {
        Button(action: onOpen) {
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
        .buttonStyle(IMDatePickerPillButtonStyle())
        .accessibilityLabel(accessibilityName ?? "", isEnabled: accessibilityName != nil)
        .accessibilityValue(text, isEnabled: accessibilityName != nil)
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

    private var foreground: Color {
        if isOpen && isEnabled { return Color.accentColor }
        return IMTheme.controlForeground(enabled: isEnabled, role: nil, semantic: tokens.semantic)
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
                    .imDatePickerTitle("Due")
                    .datePickerStyle(.imRow)
                DatePicker("Reminder", selection: $reminder, displayedComponents: [.date, .hourAndMinute])
                    .imDatePickerTitle("Reminder")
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
