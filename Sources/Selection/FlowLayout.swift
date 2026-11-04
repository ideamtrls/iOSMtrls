import SwiftUI

/// Lays its subviews out left to right and starts a new line when the next
/// one doesn't fit: the wrapping row SwiftUI's stacks don't provide. Use it
/// for a run of tags, chips, or other pills that should wrap to the width
/// they're given:
///
/// ```swift
/// IMFlowLayout {
///     ForEach(topics, id: \.self) { topic in
///         IMTag(topic)
///     }
/// }
/// ```
///
/// Each line fills until the next subview won't fit, then breaks. A line is
/// as tall as its tallest subview, and subviews sit at its top. A subview
/// wider than the container is offered the container's width, so a label
/// that can wrap does; one that can't still gets a line of its own. The
/// layout is as wide as its widest line. ``IMChipGroup`` wraps its chips
/// with it.
///
/// `spacing` defaults to `IMTheme.Spacing.sm`, the standard value of the
/// token ``IMChipGroup`` spaces its chips with. A layout reads no
/// environment, so it doesn't follow an ``SwiftUICore/View/imTokens(_:)-(IMTokens)``
/// override: to follow re-tuned tokens, pass `tokens.spacing.sm` from a view
/// that reads `@Environment(\.imTokens)`.
public struct IMFlowLayout: Layout {
    let spacing: CGFloat
    let lineSpacing: CGFloat

    /// Creates a wrapping layout.
    ///
    /// - Parameters:
    ///   - spacing: The gap between neighbors on a line.
    ///   - lineSpacing: The gap between lines; `nil` uses `spacing`.
    nonisolated public init(spacing: CGFloat = IMTheme.Spacing.sm, lineSpacing: CGFloat? = nil) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing ?? spacing
    }

    /// Measurements the layout keeps between passes: each subview's ideal
    /// size, measured once when the subviews change, and the lines last
    /// broken, keyed by the width they were broken for, so placing subviews
    /// reuses the work sizing did and a new width redoes only the breaking.
    public struct Cache {
        var sizes: [CGSize] = []
        var width: CGFloat = .nan
        var rows: [Row] = []
    }

    public func makeCache(subviews: Subviews) -> Cache {
        Cache(sizes: subviews.map { $0.sizeThatFits(.unspecified) })
    }

    public func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache = makeCache(subviews: subviews)
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let rows = rows(for: maxWidth, subviews: subviews, cache: &cache)
        let height = rows.reduce(CGFloat(0)) { $0 + $1.height }
                   + CGFloat(max(0, rows.count - 1)) * lineSpacing
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: width, height: height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        // The proposal `sizeThatFits` measured against, not `bounds`: `bounds`
        // takes the reported size, the widest line, and a rigid item wider than
        // the container would let every line break wider than it was measured.
        let rows = rows(for: proposal.width ?? .infinity, subviews: subviews, cache: &cache)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            for (index, size) in row.items {
                subviews[index].place(
                    at: CGPoint(x: x, y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(size)
                )
                x += size.width + spacing
            }
            y += row.height + lineSpacing
        }
    }

    /// Returns cached rows when the requested width matches the cache,
    /// otherwise recomputes and stores. The first call in a layout cycle
    /// pays the full cost; the second call (typically `placeSubviews` after
    /// `sizeThatFits`) hits the cache.
    private func rows(for maxWidth: CGFloat, subviews: Subviews, cache: inout Cache) -> [Row] {
        if cache.width == maxWidth, !cache.rows.isEmpty {
            return cache.rows
        }
        let computed = layoutRows(maxWidth: maxWidth, sizes: cache.sizes, subviews: subviews)
        cache.width = maxWidth
        cache.rows = computed
        return computed
    }

    /// Greedy line breaking. An item wider than the container is re-measured
    /// at the container's width, so its label wraps instead of overflowing.
    private func layoutRows(maxWidth: CGFloat, sizes: [CGSize], subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for (index, ideal) in sizes.enumerated() {
            let size = ideal.width > maxWidth
                ? subviews[index].sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
                : ideal
            let projectedWidth = current.items.isEmpty ? size.width : current.width + spacing + size.width
            if projectedWidth > maxWidth, !current.items.isEmpty {
                rows.append(current)
                current = Row()
            }
            if current.items.isEmpty {
                current.width = size.width
            } else {
                current.width += spacing + size.width
            }
            current.items.append((index, size))
            current.height = max(current.height, size.height)
        }
        if !current.items.isEmpty { rows.append(current) }
        return rows
    }

    /// One line: each item's subview index and placed size, the line's
    /// width, and its height (the tallest item's).
    struct Row {
        var items: [(Int, CGSize)] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }
}
