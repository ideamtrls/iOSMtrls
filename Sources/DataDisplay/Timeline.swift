import SwiftUI

// MARK: - Layout constants

/// Default marker diameter.
private let timelineDotSize: CGFloat = 10
/// Connector width — heavier than hairline so the rail reads at a glance.
private let timelineLineWidth: CGFloat = 2
/// Target y for a marker's vertical center — half a `.headline` first line
/// (~22pt). Small markers (the dot) center on the first text line; markers
/// taller than the line (avatars) clamp to the row top instead of sagging
/// below the text.
private let timelineFirstLineCenter: CGFloat = 11
/// Breathing room between connector ends and the marker.
private let timelineMarkerGap: CGFloat = 2
/// Matches IMListRow's title/subtitle block.
private let timelineTitleSubtitleSpacing: CGFloat = 2

// MARK: - Position

/// Where a row sits in its timeline — controls which connector segments draw.
public enum IMTimelinePosition: Sendable, Hashable {
    /// First row: line below only.
    case first
    /// Middle row: line above and below.
    case middle
    /// Last row: line above only.
    case last
    /// Solo row: no lines.
    case only
}

extension IMTimelinePosition {
    fileprivate var hasLineAbove: Bool {
        switch self {
        case .middle, .last: return true
        case .first, .only: return false
        }
    }

    fileprivate var hasLineBelow: Bool {
        switch self {
        case .first, .middle: return true
        case .last, .only: return false
        }
    }
}

// MARK: - Default dot marker

/// Default rail marker: a small filled circle. Quiet gray by default; pass a
/// semantic tint for status timelines.
public struct IMTimelineDot: View {
    private let tint: Color

    /// Creates a dot marker with the given tint color.
    /// - Parameter tint: Fill color for the circle. Defaults to
    ///   `IMTheme.selectionRing` — a quiet gray that recedes on both
    ///   light and dark surfaces.
    nonisolated public init(tint: Color = IMTheme.selectionRing) {
        self.tint = tint
    }

    public var body: some View {
        Circle()
            .fill(tint)
            .frame(width: timelineDotSize, height: timelineDotSize)
            .accessibilityHidden(true)
    }
}

// MARK: - String label

/// Standard title + optional subtitle label for a timeline row.
///
/// Title renders at `.headline` / `IMTheme.Text.primary`; subtitle at
/// `.caption` / `IMTheme.Text.secondary`. The pair is a `VStack` with the
/// same tight spacing used by `IMListRow`.
public struct IMTimelineRowStringLabel: View {
    let title: String
    let subtitle: String?
    @Environment(\.imTokens) private var tokens

    /// Creates the standard title/subtitle label. Not for direct construction
    /// — reach for `IMTimelineRow(title:subtitle:position:tint:)`, which builds
    /// it for you.
    init(title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: timelineTitleSubtitleSpacing) {
            Text(title)
                .font(tokens.typography.rowTitle)
                .foregroundStyle(IMTheme.Text.primary)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(tokens.typography.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
    }
}

// MARK: - Row

/// A single entry in a vertical timeline rail.
///
/// `IMTimelineRow` pairs a slot for the rail marker (left column) with a slot
/// for arbitrary content (right column), connected via a continuous vertical
/// line. No surface fill is applied — wrap the enclosing timeline in
/// `.imCard(padding: .imBlock)` for the elevated treatment.
///
/// ## Marker alignment
/// The rail column derives its top inset from the marker's measured height so
/// the marker center lands on the first text line; markers taller than the
/// line (avatars) clamp to the row top so they never sag below the text. All
/// markers in one timeline should share the same width so the line stays
/// centered; custom markers wider than `timelineDotSize` will shift the
/// content column rightward but keep the rail straight.
///
/// ## Row spacing
/// Bottom padding is added to the content column only when there is a
/// connector below (`position.hasLineBelow`). This means the last (or only)
/// row has no trailing padding — callers supply card padding instead.
public struct IMTimelineRow<Marker: View, Content: View>: View {
    private let position: IMTimelinePosition
    // Built once in `init` — stored views, not builder closures, so SwiftUI
    // can compare rows and skip unchanged ones.
    private let marker: Marker
    private let content: Content

    @Environment(\.imTokens) private var tokens

    /// Measured marker height, used to derive the rail's top inset so the
    /// marker center lands on the first text line. Defaults to the dot size
    /// so the default marker is positioned correctly on the first frame.
    @State private var markerHeight: CGFloat = timelineDotSize

    // MARK: Designated init

    /// Creates a timeline row with a fully custom marker and content.
    ///
    /// - Parameters:
    ///   - position: Where this row sits in the rail. Controls which connector
    ///     segments are drawn. Defaults to `.middle`.
    ///   - marker: View placed in the left rail column (dot, avatar, icon…).
    ///   - content: View placed in the right content column.
    public init(
        position: IMTimelinePosition = .middle,
        @ViewBuilder marker: () -> Marker,
        @ViewBuilder content: () -> Content
    ) {
        self.position = position
        self.marker = marker()
        self.content = content()
    }

    // MARK: Body

    public var body: some View {
        HStack(alignment: .top, spacing: tokens.spacing.md) {
            // Rail column: fixed segment above → marker → flexible segment below.
            // The flexible bottom segment stretches into the row's bottom padding
            // so the line is continuous into the next row. Using `clear` rather
            // than removing the connector when hidden preserves identical layout
            // geometry across all position variants.
            VStack(spacing: timelineMarkerGap) {
                connector(visible: position.hasLineAbove)
                    .frame(height: markerTopInset)
                marker
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) {
                        markerHeight = $0
                    }
                connector(visible: position.hasLineBelow)
                    .frame(maxHeight: .infinity)
            }

            content
                .frame(maxWidth: .infinity, alignment: .leading)
                // Bottom padding only when there is a row below; the connecting
                // line fills this space to bridge into the next row.
                .padding(.bottom, position.hasLineBelow ? tokens.spacing.lg : 0)
        }
        // Constrain to the content's ideal height so the flexible connector
        // fills rather than expands the row unbounded.
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Private helpers

    /// Top-segment height that puts the marker's center on the first text
    /// line, clamped at zero so markers taller than the line (avatars) sit
    /// flush with the row top instead of sagging below the text.
    private var markerTopInset: CGFloat {
        max(0, timelineFirstLineCenter - markerHeight / 2 - timelineMarkerGap)
    }

    /// A vertical bar that is `IMTheme.separator`-colored when visible, clear
    /// when not — so the surrounding layout is identical in both states.
    @ViewBuilder
    private func connector(visible: Bool) -> some View {
        Rectangle()
            .fill(visible ? IMTheme.separator : Color.clear)
            .frame(width: timelineLineWidth)
    }
}

// MARK: - Default-dot convenience init

extension IMTimelineRow where Marker == IMTimelineDot {
    /// Creates a timeline row using the default `IMTimelineDot` marker.
    ///
    /// - Parameters:
    ///   - position: Rail position. Defaults to `.middle`.
    ///   - tint: Dot fill color. Defaults to `IMTheme.selectionRing`.
    ///   - content: View placed in the right content column.
    public init(
        position: IMTimelinePosition = .middle,
        tint: Color = IMTheme.selectionRing,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            position: position,
            marker: { IMTimelineDot(tint: tint) },
            content: content
        )
    }
}

// MARK: - String convenience init

extension IMTimelineRow where Marker == IMTimelineDot, Content == IMTimelineRowStringLabel {
    /// Creates a timeline row with the default dot marker and a standard
    /// title/subtitle label. Content parameters lead; configuration follows.
    ///
    /// - Parameters:
    ///   - title: Primary text rendered at `.headline`.
    ///   - subtitle: Optional supporting text rendered at `.caption`.
    ///   - position: Rail position. Defaults to `.middle`.
    ///   - tint: Dot fill color. Defaults to `IMTheme.selectionRing`.
    public init(
        title: String,
        subtitle: String? = nil,
        position: IMTimelinePosition = .middle,
        tint: Color = IMTheme.selectionRing
    ) {
        self.init(
            position: position,
            marker: { IMTimelineDot(tint: tint) },
            content: { IMTimelineRowStringLabel(title: title, subtitle: subtitle) }
        )
    }
}

// MARK: - Data-driven container

/// Vertical rail of timeline entries driven by a `RandomAccessCollection`.
///
/// `IMTimeline` snapshots the collection at init time and derives each row's
/// `IMTimelinePosition` automatically — callers never set `.first` / `.middle`
/// / `.last` / `.only` by hand.
///
/// Rows are stacked with `spacing: 0`; inter-row breathing room comes from the
/// bottom padding inside each row's content column (see `IMTimelineRow`).
///
/// No surface fill is applied — wrap the timeline in `.imCard(padding: .imBlock)`
/// for the elevated card treatment.
///
/// Like `ForEach`, a collection of `Identifiable` elements needs no `id:`;
/// pass an `id:` key path for anything else.
///
/// ## Marker alignment note
/// Custom `marker` closures that return views wider than `timelineDotSize`
/// (10 pt) are valid, but all markers in one timeline should share a consistent
/// width so the connector line stays centered beneath each marker and the
/// content column edge stays straight.
public struct IMTimeline<Data: RandomAccessCollection, ID: Hashable, Marker: View, Content: View>: View {
    // Snapshot once at init — each element paired with its stable id and index —
    // so `body` does zero per-pass re-mapping and index arithmetic is O(1).
    private let indexedItems: [IndexedItem]
    private let markerBuilder: (Data.Element) -> Marker
    private let contentBuilder: (Data.Element) -> Content

    /// Creates a data-driven timeline.
    ///
    /// - Parameters:
    ///   - data: The collection to display.
    ///   - id: Key path on each element used to produce a stable `ForEach` identity.
    ///   - marker: View builder for the left-rail marker, given each element.
    ///   - content: View builder for the right content column, given each element.
    public init(
        _ data: Data,
        id: KeyPath<Data.Element, ID>,
        @ViewBuilder marker: @escaping (Data.Element) -> Marker,
        @ViewBuilder content: @escaping (Data.Element) -> Content
    ) {
        self.indexedItems = data.enumerated().map { offset, element in
            IndexedItem(id: element[keyPath: id], index: offset, element: element)
        }
        self.markerBuilder = marker
        self.contentBuilder = content
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(indexedItems) { item in
                IMTimelineRow(
                    position: position(for: item.index),
                    marker: { markerBuilder(item.element) },
                    content: { contentBuilder(item.element) }
                )
            }
        }
    }

    // MARK: Private helpers

    /// Pairs each element with its index, keyed on the caller's `id` key path
    /// so `ForEach` identity follows the data — not the position — when the
    /// collection changes.
    private struct IndexedItem: Identifiable {
        let id: ID
        let index: Int
        let element: Data.Element
    }

    private func position(for index: Int) -> IMTimelinePosition {
        switch indexedItems.count {
        case 1:
            return .only
        default:
            if index == 0 { return .first }
            if index == indexedItems.count - 1 { return .last }
            return .middle
        }
    }
}

// MARK: - Default-dot container convenience

extension IMTimeline where Marker == IMTimelineDot {
    /// Creates a data-driven timeline using the default `IMTimelineDot` marker
    /// for every row.
    ///
    /// - Parameters:
    ///   - data: The collection to display.
    ///   - id: Key path on each element used to produce a stable `ForEach` identity.
    ///   - content: View builder for the right content column, given each element.
    public init(
        _ data: Data,
        id: KeyPath<Data.Element, ID>,
        @ViewBuilder content: @escaping (Data.Element) -> Content
    ) {
        self.init(data, id: id, marker: { _ in IMTimelineDot() }, content: content)
    }
}

// MARK: - Identifiable conveniences

extension IMTimeline where Data.Element: Identifiable, ID == Data.Element.ID {
    /// Creates a data-driven timeline keyed on each element's `Identifiable`
    /// id — the `ForEach(_:content:)` shape.
    ///
    /// - Parameters:
    ///   - data: The collection to display.
    ///   - marker: View builder for the left-rail marker, given each element.
    ///   - content: View builder for the right content column, given each element.
    public init(
        _ data: Data,
        @ViewBuilder marker: @escaping (Data.Element) -> Marker,
        @ViewBuilder content: @escaping (Data.Element) -> Content
    ) {
        self.init(data, id: \.id, marker: marker, content: content)
    }
}

extension IMTimeline where Marker == IMTimelineDot, Data.Element: Identifiable, ID == Data.Element.ID {
    /// Creates a data-driven timeline keyed on each element's `Identifiable`
    /// id, using the default `IMTimelineDot` marker for every row.
    ///
    /// - Parameters:
    ///   - data: The collection to display.
    ///   - content: View builder for the right content column, given each element.
    public init(
        _ data: Data,
        @ViewBuilder content: @escaping (Data.Element) -> Content
    ) {
        self.init(data, id: \.id, content: content)
    }
}

// MARK: - Previews

struct TimelinePreviewContent: View {
    // Named event type used by both preview sections.
    private struct Event: Identifiable {
        let id: Int
        let title: String
        let subtitle: String?
        let tint: Color
    }

    private let events: [Event] = [
        Event(id: 0, title: "Order placed",      subtitle: "Jun 10, 9:02 AM",  tint: IMTheme.selectionRing),
        Event(id: 1, title: "Payment confirmed", subtitle: "Jun 10, 9:03 AM",  tint: IMTheme.Semantic.success),
        Event(id: 2, title: "Dispatched",        subtitle: "Jun 10, 2:14 PM",  tint: IMTheme.selectionRing),
        Event(id: 3, title: "Out for delivery",  subtitle: nil,                tint: IMTheme.selectionRing),
    ]

    private struct Person: Identifiable {
        let id: Int
        let initials: String
        let name: String
        let detail: String
    }

    private let people: [Person] = [
        Person(id: 0, initials: "AK", name: "Alex Kim",     detail: "Opened the issue"),
        Person(id: 1, initials: "SR", name: "Sam Rivera",   detail: "Triaged and assigned"),
        Person(id: 2, initials: "JD", name: "Jordan Dale",  detail: "Merged the fix"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {

                // 1. String-convenience IMTimeline — 4 events, one row tinted
                // with IMTheme.Semantic.success to demonstrate the tint param.
                // Per-element tint requires the marker: + content: form because
                // the string-convenience init takes a fixed tint at construction.
                IMTimeline(events) { event in
                    IMTimelineDot(tint: event.tint)
                } content: { event in
                    IMTimelineRowStringLabel(title: event.title, subtitle: event.subtitle)
                }
                .imCard(padding: .imBlock)

                // 2. Custom-marker timeline using IMAvatar in the rail slot.
                IMTimeline(people) { person in
                    IMAvatar(url: nil, name: person.initials, size: .sm)
                } content: { person in
                    IMTimelineRowStringLabel(title: person.name, subtitle: person.detail)
                }
                .imCard(padding: .imBlock)
            }
            .padding(IMTheme.Spacing.lg)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMTimeline") {
    TimelinePreviewContent()
}

#Preview("IMTimeline · Dark") {
    TimelinePreviewContent()
        .preferredColorScheme(.dark)
}
