import SwiftUI

// MARK: - Layout constants

/// Default marker diameter.
private let timelineDotSize: CGFloat = 10
/// Connector width — heavier than hairline so the rail reads at a glance.
private let timelineLineWidth: CGFloat = 2
/// Target y for a marker's vertical center when the entry declares no first
/// line — half a `.headline` first line (~22pt) at the default text size.
/// Small markers (the dot) center on the first text line; markers taller than
/// the line (avatars) clamp to the row top instead of sagging below the text.
/// An entry that declares its first line (`imTimelineFirstLine(_:)`) is
/// measured instead.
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

// MARK: - Standard label

/// The standard timeline entry label: a title over an optional subtitle.
///
/// The title renders in `typography.rowTitle` / `IMTheme.Text.primary`; the
/// subtitle in `typography.caption` / `IMTheme.Text.secondary`, 2 pt below —
/// the same tight pair `IMListRow` uses. It is what
/// `IMTimelineRow(title:subtitle:position:tint:)` shows, and it is built
/// directly wherever an entry wraps the standard text in custom content —
/// a `Button` that opens the entry, say:
///
/// ```swift
/// IMTimeline(events) { event in
///     IMTimelineDot(tint: event.tint)
/// } content: { event in
///     Button {
///         open(event)
///     } label: {
///         IMTimelineLabel(title: event.title, subtitle: event.time)
///             .frame(maxWidth: .infinity, alignment: .leading)
///             .contentShape(.rect)
///     }
///     .buttonStyle(.plain)
/// }
/// ```
///
/// An entry whose first line is the title needs nothing else: the row
/// centers its marker on a `rowTitle` first line by default.
public struct IMTimelineLabel: View {
    /// The entry's primary text.
    public let title: String
    /// Supporting text under the title; `nil` or empty shows the title alone.
    public let subtitle: String?

    @Environment(\.imTokens) private var tokens

    /// Creates the standard title/subtitle label.
    /// - Parameters:
    ///   - title: Primary text, in `typography.rowTitle`.
    ///   - subtitle: Optional supporting text, in `typography.caption`.
    nonisolated public init(title: String, subtitle: String? = nil) {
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
/// line (avatars) clamp to the row top so they never sag below the text. The
/// first line is a `typography.rowTitle` line — an ``IMTimelineLabel`` title
/// — unless the content declares another font with
/// ``SwiftUICore/View/imTimelineFirstLine(_:)``; the row then measures one
/// line of that font at the current Dynamic Type size and centers the marker
/// on it. All markers in one timeline should share the same width so the line
/// stays centered; custom markers wider than `timelineDotSize` will shift the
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

    /// The font the content declared for its first line with
    /// `imTimelineFirstLine(_:)`; `nil` centers the marker on the default
    /// `rowTitle` line.
    @State private var firstLineFont: Font?

    /// Measured height of one line of `firstLineFont` at the current Dynamic
    /// Type size. Read only while a font is declared.
    @State private var firstLineHeight: CGFloat = timelineFirstLineCenter * 2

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
            .background(alignment: .top) {
                if let firstLineFont {
                    firstLineProbe(firstLineFont)
                }
            }

            content
                .frame(maxWidth: .infinity, alignment: .leading)
                // Bottom padding only when there is a row below; the connecting
                // line fills this space to bridge into the next row.
                .padding(.bottom, position.hasLineBelow ? tokens.spacing.lg : 0)
                .onPreferenceChange(IMTimelineFirstLineFontKey.self) {
                    firstLineFont = $0
                }
                // The declaration belongs to this row; an enclosing row never
                // sees it.
                .transformPreference(IMTimelineFirstLineFontKey.self) { $0 = nil }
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
        max(0, firstLineCenter - markerHeight / 2 - timelineMarkerGap)
    }

    /// Where the marker's center goes: halfway down the declared first line,
    /// or the fixed `rowTitle` line center when the content declares none.
    private var firstLineCenter: CGFloat {
        firstLineFont == nil ? timelineFirstLineCenter : firstLineHeight / 2
    }

    /// One hidden line of the declared font, measured so the marker centers
    /// on the content's first line at the current Dynamic Type size.
    private func firstLineProbe(_ font: Font) -> some View {
        Text(verbatim: " ")
            .font(font)
            .lineLimit(1)
            .fixedSize()
            .hidden()
            .accessibilityHidden(true)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) {
                firstLineHeight = $0
            }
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

extension IMTimelineRow where Marker == IMTimelineDot, Content == IMTimelineLabel {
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
            content: { IMTimelineLabel(title: title, subtitle: subtitle) }
        )
    }
}

// MARK: - Declared first line

/// Carries the font an entry declares for its first line up to its row.
private struct IMTimelineFirstLineFontKey: PreferenceKey {
    static let defaultValue: Font? = nil

    /// The first declaration in the content wins.
    static func reduce(value: inout Font?, nextValue: () -> Font?) {
        value = value ?? nextValue()
    }
}

extension View {
    /// Declares the font of a timeline entry's first line, so the row centers
    /// its marker on that line.
    ///
    /// A row centers its marker on a `typography.rowTitle` first line — the
    /// title of an ``IMTimelineLabel``. Custom content that opens with a
    /// different line, such as a caption-sized status, declares that line's
    /// font, and the row measures one line of it at the current Dynamic Type
    /// size:
    ///
    /// ```swift
    /// IMTimelineRow(tint: IMTheme.Semantic.destructive) {
    ///     Text("Now · 2:41 PM")
    ///         .font(IMTheme.Typography.caption.weight(.semibold))
    ///         .imTimelineFirstLine(IMTheme.Typography.caption)
    /// }
    /// ```
    ///
    /// Weight and digit variants keep a text style's line height, so the
    /// plain style is enough. Apply it once, anywhere inside the entry's
    /// content; the nearest enclosing ``IMTimelineRow`` (or ``IMTimeline``
    /// row) reads it. Markers taller than the line still sit flush with the
    /// row top.
    ///
    /// - Parameter font: The font of the content's first line of text.
    public func imTimelineFirstLine(_ font: Font) -> some View {
        preference(key: IMTimelineFirstLineFontKey.self, value: font)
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
                    IMTimelineLabel(title: event.title, subtitle: event.subtitle)
                }
                .imCard(padding: .imBlock)

                // 2. Custom-marker timeline using IMAvatar in the rail slot.
                IMTimeline(people) { person in
                    IMAvatar(url: nil, name: person.initials, size: .sm)
                } content: { person in
                    IMTimelineLabel(title: person.name, subtitle: person.detail)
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
