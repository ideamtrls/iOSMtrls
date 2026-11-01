import SwiftUI

/// A month-at-a-glance calendar: a weekday header over a grid of bare day
/// numerals, one month at a time. Today's numeral sits inside a solid accent
/// circle, the selected day carries a neutral-fill wash, and each day shows up
/// to three event dots. A display piece first — it lays out the month and its
/// markers — that also reports day taps: tapping a day writes it to
/// `selection` and moves the highlight. Cells outside the displayed month
/// render blank — no gridlines, no per-cell boxes.
///
/// The circles and cells are fixed sizes, so the day numbers and weekday
/// symbols grow with text size only up to `.xxLarge` — the largest size at
/// which a two-digit day still sits inside its circle with room to spare —
/// and the whole grid stops there.
///
/// Like the other flat widgets, `IMCalendar` paints no card chrome and
/// self-pads (horizontal `lg`, vertical `md`), so it can drop straight onto a
/// full-bleed `IMTheme.Surface.primary` band or sit inside a bare `.imCard()`
/// for the elevated treatment. The surrounding container supplies the surface.
///
/// `month` may be any date within the month to display — the grid derives the
/// displayed month from it. `markers` returns the event-dot count for a given
/// day (rendered capped at three, spoken in full); it defaults to no dots.
///
/// ```swift
/// IMCalendar(month: displayedMonth, selection: $selectedDay) { day in
///     eventCounts[day, default: 0]
/// }
/// ```
///
/// Pass `onLongPress` to act on a day the user presses and holds — a preview
/// of its events, say — without selecting it. The calendar plays a light
/// impact as the hold registers, a tap still selects, and VoiceOver offers the
/// action on every day as "Preview".
public struct IMCalendar: View {
    /// A date within the month to display — the grid derives the month from it.
    public let month: Date
    /// The selected day. Tapping a cell writes that day here; the neutral-fill
    /// highlight tracks it.
    @Binding public var selection: Date
    /// Per-day event-dot count, rendered capped at three; defaults to no dots.
    public let markers: (Date) -> Int
    /// Called with a day's start of day when the user presses and holds it;
    /// `nil` (the default) leaves days tap-only.
    public let onLongPress: ((Date) -> Void)?

    /// Counts holds, so each one plays the impact.
    @State private var holds = 0

    @Environment(\.imTokens) private var tokens

    // Read the calendar from the environment (not `Calendar.current`) so the
    // month math, week start, and localized `shortWeekdaySymbols` follow any
    // `.environment(\.calendar, …)` / `\.locale` override a caller or preview
    // installs, and compose the way the rest of the library reads `\.imTokens`.
    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale

    private static let cellHeight: CGFloat = 44
    private static let numberSize: CGFloat = 30
    private static let dotSize: CGFloat = 4
    private static let maxDots = 3
    /// The largest text size the grid grows to: the largest size at which a
    /// two-digit semibold day ("28") still sits inside the 30 pt circle with
    /// clear room on each side (about 4 pt; at `.xxxLarge` its corners nearly
    /// touch the edge, and an accessibility size overflows it). Day numbers
    /// and weekday symbols stop there together, so the grid stays uniform.
    private static let largestTextSize = DynamicTypeSize.xxLarge
    /// Floor for shrinking header and day text when a narrow container
    /// squeezes the columns, so both stay on one line instead of wrapping or
    /// truncating to "…".
    private static let minimumTextScale: CGFloat = 0.5

    /// Creates a month-grid calendar.
    ///
    /// - Parameters:
    ///   - month: Any date within the month to display.
    ///   - selection: The selected day; tapping a cell writes it here.
    ///   - markers: The event-dot count for a given day (capped at three when
    ///     drawn). Defaults to no dots.
    ///   - onLongPress: Called with a day's start of day when the user presses
    ///     and holds it, instead of selecting it. VoiceOver offers it on every
    ///     day as "Preview". Defaults to `nil`: days are tap-only.
    public init(
        month: Date,
        selection: Binding<Date>,
        markers: @escaping (Date) -> Int = { _ in 0 },
        onLongPress: ((Date) -> Void)? = nil
    ) {
        self.month = month
        self._selection = selection
        self.markers = markers
        self.onLongPress = onLongPress
    }

    private static var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    }

    public var body: some View {
        VStack(spacing: tokens.spacing.sm) {
            WeekdayHeader()
            dayGrid
        }
        // The circle and cells are fixed sizes, so the text stops growing
        // where the circle stops fitting it.
        .dynamicTypeSize(...Self.largestTextSize)
        .padding(.horizontal, tokens.spacing.lg)
        .padding(.vertical, tokens.spacing.md)
        .frame(maxWidth: .infinity)
    }

    private var dayGrid: some View {
        // Layout, today, and selection resolve once per pass; cells then
        // compare day numbers, and only cells whose inputs changed re-render.
        let first = startOfMonth(month)
        let cells = monthDayCells(from: first)
        let today = dayNumber(of: Date(), inMonthOf: first)
        let selected = dayNumber(of: selection, inMonthOf: first)
        // The grid's own calendar, locale, and zone, so VoiceOver names the
        // same day the numeral shows.
        let labelStyle = Date.FormatStyle(
            date: .complete, time: .omitted,
            locale: locale, calendar: calendar, timeZone: calendar.timeZone
        )

        return LazyVGrid(columns: Self.columns, spacing: tokens.spacing.xs) {
            ForEach(0..<cells.count, id: \.self) { index in
                if let day = cells[index] {
                    // The button is rebuilt every pass, so a tap always writes
                    // through the current `selection` binding; only its
                    // equatable label is skipped when unchanged.
                    let events = markers(day.date)
                    Button { selection = day.date } label: {
                        DayCell(
                            date: day.date,
                            number: day.number,
                            isToday: day.number == today,
                            isSelected: day.number == selected,
                            eventCount: events,
                            labelStyle: labelStyle
                        )
                        .equatable()
                    }
                    .buttonStyle(.plain)
                    // Ahead of the button's tap: a hold calls `onLongPress`
                    // and cancels the tap, so it doesn't also select; a tap
                    // ends the hold early and selects. Off without one.
                    .highPriorityGesture(
                        LongPressGesture().onEnded { _ in
                            holds += 1
                            onLongPress?(day.date)
                        },
                        isEnabled: onLongPress != nil
                    )
                    .accessibilityActions {
                        if let onLongPress {
                            Button("Preview") { onLongPress(day.date) }
                        }
                    }
                } else {
                    Color.clear.frame(height: Self.cellHeight)
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: holds)
    }

    // MARK: - Calendar math

    /// One in-month cell: its start-of-day date and day-of-month numeral.
    private struct Day {
        let date: Date
        let number: Int
    }

    /// The month laid out as week rows: leading `nil`s pad the first week out
    /// to the calendar's `firstWeekday`, then one entry per day, then trailing
    /// `nil`s complete the last week. Count is always a multiple of 7; blank
    /// cells render empty (no adjacent-month spillover numbers).
    private func monthDayCells(from first: Date) -> [Day?] {
        guard let dayRange = calendar.range(of: .day, in: .month, for: first) else { return [] }
        let leading = (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
        var cells = [Day?](repeating: nil, count: leading)
        for offset in 0..<dayRange.count {
            cells.append(calendar.date(byAdding: .day, value: offset, to: first).map {
                Day(date: $0, number: dayRange.lowerBound + offset)
            })
        }
        while cells.count % 7 != 0 { cells.append(nil) }
        return cells
    }

    /// `date`'s day-of-month when it falls in the month starting at `first`,
    /// else `nil`.
    private func dayNumber(of date: Date, inMonthOf first: Date) -> Int? {
        guard calendar.isDate(date, equalTo: first, toGranularity: .month) else { return nil }
        return calendar.component(.day, from: date)
    }

    private func startOfMonth(_ date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }

    // MARK: - Subviews

    /// Localized short weekday symbols rotated to the calendar's first
    /// weekday. Its own view with no inputs, so a selection tap never
    /// re-renders it; keyed by column because some locales repeat a symbol.
    private struct WeekdayHeader: View {
        @Environment(\.calendar) private var calendar
        @Environment(\.locale) private var locale

        var body: some View {
            let symbols = orderedWeekdaySymbols
            LazyVGrid(columns: IMCalendar.columns, spacing: 0) {
                ForEach(symbols.indices, id: \.self) { index in
                    Text(symbols[index])
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(IMCalendar.minimumTextScale)
                        // Keeps neighbors apart once shrunk to the column width.
                        .padding(.horizontal, 2)
                }
            }
        }

        /// Symbols in `\.locale`; order from the environment calendar's
        /// `firstWeekday`.
        private var orderedWeekdaySymbols: [String] {
            var localized = calendar
            localized.locale = locale
            let symbols = localized.shortWeekdaySymbols
            let first = calendar.firstWeekday - 1
            return Array(symbols[first...]) + Array(symbols[..<first])
        }
    }

    /// One in-month day's label (the grid wraps it in the tap button). Pure
    /// display inputs, so `==` lets a selection tap re-render only the two
    /// cells whose highlight moved.
    private struct DayCell: View, Equatable {
        let date: Date
        let number: Int
        let isToday: Bool
        let isSelected: Bool
        /// The day's full event count: its dots draw capped at three, VoiceOver
        /// speaks all of it.
        let eventCount: Int
        let labelStyle: Date.FormatStyle

        nonisolated static func == (lhs: DayCell, rhs: DayCell) -> Bool {
            lhs.date == rhs.date && lhs.number == rhs.number
                && lhs.isToday == rhs.isToday && lhs.isSelected == rhs.isSelected
                && lhs.eventCount == rhs.eventCount && lhs.labelStyle == rhs.labelStyle
        }

        /// "Today", then the event count — "Today, 2 events"; empty when
        /// neither applies.
        private var spokenValue: String {
            var parts: [String] = []
            if isToday { parts.append("Today") }
            if eventCount > 0 {
                parts.append(eventCount == 1 ? "1 event" : "\(eventCount) events")
            }
            return parts.joined(separator: ", ")
        }

        var body: some View {
            VStack(spacing: 2) {
                Text("\(number)")
                    .font(.subheadline.weight(isToday ? .semibold : .regular))
                    .monospacedDigit()
                    .foregroundStyle(isToday ? Color.white : IMTheme.Text.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(IMCalendar.minimumTextScale)
                    .frame(width: IMCalendar.numberSize, height: IMCalendar.numberSize)
                    .background(
                        // One circle carries both states: solid accent for
                        // today, neutral wash for the selected day.
                        Circle().fill(
                            isToday
                                ? Color.accentColor
                                : isSelected ? IMTheme.neutralFill : Color.clear
                        )
                    )

                // Three fixed slots so numbers align across rows; unused slots
                // stay clear.
                HStack(spacing: 3) {
                    ForEach(0..<IMCalendar.maxDots, id: \.self) { index in
                        Circle()
                            .fill(index < min(eventCount, IMCalendar.maxDots) ? Color.accentColor : Color.clear)
                            .frame(width: IMCalendar.dotSize, height: IMCalendar.dotSize)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: IMCalendar.cellHeight)
            .contentShape(Rectangle())
            .accessibilityLabel(date.formatted(labelStyle))
            .accessibilityValue(spokenValue)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
}

// MARK: - Previews

struct CalendarPreviewContent: View {
    @Binding var selection: Date

    // The calendar the component reads, so sample dots land on the days it draws.
    @Environment(\.calendar) private var calendar

    // Sample dot counts keyed by day-of-month so a few days show dots.
    private func markers(_ day: Date) -> Int {
        [3: 1, 7: 3, 12: 2, 18: 1, 24: 3, 28: 2][
            calendar.component(.day, from: day), default: 0
        ]
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Flat on a full-bleed surface band.
            IMCalendar(month: selection, selection: $selection, markers: markers)
                .background(IMTheme.Surface.primary)

            // Inside a card.
            IMCalendar(month: selection, selection: $selection, markers: markers)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
        }
        .padding(.vertical, IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("Calendar") {
    @Previewable @State var selection = Date()
    CalendarPreviewContent(selection: $selection)
}

#Preview("Calendar · Dark") {
    @Previewable @State var selection = Date()
    CalendarPreviewContent(selection: $selection)
        .preferredColorScheme(.dark)
}
