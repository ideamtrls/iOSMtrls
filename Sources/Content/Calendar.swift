import SwiftUI

/// A month-at-a-glance calendar: a weekday header over a grid of bare day
/// numerals, one month at a time. Today's numeral sits inside a solid accent
/// circle, the selected day carries a neutral-fill wash, and each day shows up
/// to three event dots. A display piece first — it lays out the month and its
/// markers — that also reports day taps: tapping a day writes it to
/// `selection` and moves the highlight. Cells outside the displayed month
/// render blank — no gridlines, no per-cell boxes.
///
/// Like the other flat widgets, `IMCalendar` paints no card chrome and
/// self-pads (horizontal `lg`, vertical `md`), so it can drop straight onto a
/// full-bleed `IMTheme.Surface.primary` band or sit inside a bare `.imCard()`
/// for the elevated treatment. The surrounding container supplies the surface.
///
/// `month` may be any date within the month to display — the grid derives the
/// displayed month from it. `markers` returns the event-dot count for a given
/// day (rendered capped at three); it defaults to no dots.
///
/// ```swift
/// IMCalendar(month: displayedMonth, selection: $selectedDay) { day in
///     eventCounts[day, default: 0]
/// }
/// ```
public struct IMCalendar: View {
    /// A date within the month to display — the grid derives the month from it.
    public let month: Date
    /// The selected day. Tapping a cell writes that day here; the neutral-fill
    /// highlight tracks it.
    @Binding public var selection: Date
    /// Per-day event-dot count, rendered capped at three; defaults to no dots.
    public let markers: (Date) -> Int

    @Environment(\.imTokens) private var tokens

    // Read the calendar from the environment (not `Calendar.current`) so the
    // month math, week start, and localized `shortWeekdaySymbols` follow any
    // `.environment(\.calendar, …)` / `\.locale` override a caller or preview
    // installs, and compose the way the rest of the library reads `\.imTokens`.
    @Environment(\.calendar) private var calendar

    private static let cellHeight: CGFloat = 44
    private static let numberSize: CGFloat = 30
    private static let dotSize: CGFloat = 4
    private static let maxDots = 3

    /// Creates a month-grid calendar.
    ///
    /// - Parameters:
    ///   - month: Any date within the month to display.
    ///   - selection: The selected day; tapping a cell writes it here.
    ///   - markers: The event-dot count for a given day (capped at three when
    ///     drawn). Defaults to no dots.
    public init(
        month: Date,
        selection: Binding<Date>,
        markers: @escaping (Date) -> Int = { _ in 0 }
    ) {
        self.month = month
        self._selection = selection
        self.markers = markers
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    }

    public var body: some View {
        VStack(spacing: tokens.spacing.sm) {
            weekdayHeader
            dayGrid
        }
        .padding(.horizontal, tokens.spacing.lg)
        .padding(.vertical, tokens.spacing.md)
        .frame(maxWidth: .infinity)
    }

    private var weekdayHeader: some View {
        LazyVGrid(columns: columns, spacing: 0) {
            ForEach(orderedWeekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
    }

    private var dayGrid: some View {
        LazyVGrid(columns: columns, spacing: tokens.spacing.xs) {
            ForEach(Array(monthDayCells.enumerated()), id: \.offset) { _, day in
                if let day {
                    dayCell(day)
                } else {
                    Color.clear.frame(height: Self.cellHeight)
                }
            }
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let isToday = calendar.isDateInToday(day)
        let isSelected = calendar.isDate(selection, inSameDayAs: day)
        let dotCount = min(markers(day), Self.maxDots)

        return Button {
            selection = day
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: day))")
                    .font(.subheadline.weight(isToday ? .semibold : .regular))
                    .monospacedDigit()
                    .foregroundStyle(isToday ? Color.white : IMTheme.Text.primary)
                    .frame(width: Self.numberSize, height: Self.numberSize)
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
                    ForEach(0..<Self.maxDots, id: \.self) { index in
                        Circle()
                            .fill(index < dotCount ? Color.accentColor : Color.clear)
                            .frame(width: Self.dotSize, height: Self.dotSize)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Self.cellHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
    }

    // MARK: - Calendar math

    /// The month laid out as week rows: leading `nil`s pad the first week out
    /// to the calendar's `firstWeekday`, then one entry per day, then trailing
    /// `nil`s complete the last week. Count is always a multiple of 7; blank
    /// cells render empty (no adjacent-month spillover numbers).
    private var monthDayCells: [Date?] {
        let first = startOfMonth(month)
        guard let dayRange = calendar.range(of: .day, in: .month, for: first) else { return [] }
        let leading = (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
        var cells = [Date?](repeating: nil, count: leading)
        for offset in 0..<dayRange.count {
            cells.append(calendar.date(byAdding: .day, value: offset, to: first))
        }
        while cells.count % 7 != 0 { cells.append(nil) }
        return cells
    }

    /// Localized short weekday symbols rotated to the calendar's first weekday.
    private var orderedWeekdaySymbols: [String] {
        let symbols = calendar.shortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...]) + Array(symbols[..<first])
    }

    private func startOfMonth(_ date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }
}

// MARK: - Previews

private struct CalendarPreviewContent: View {
    @Binding var selection: Date

    // Sample dot counts keyed by day-of-month so a few days show dots.
    private func markers(_ day: Date) -> Int {
        [3: 1, 7: 3, 12: 2, 18: 1, 24: 3, 28: 2][
            Calendar.current.component(.day, from: day), default: 0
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
