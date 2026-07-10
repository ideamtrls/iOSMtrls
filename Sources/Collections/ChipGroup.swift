import SwiftUI

/// Wrapping flow of selectable chip buttons. Renders a chip per item, tap to
/// toggle membership in the `selection` set. Wraps to the next line when a
/// row's chips overflow the container width.
///
/// Visual mechanics + selection — the primitive owns the layout and the
/// tap-to-toggle plumbing, and writes through `selection`. The label per item
/// is supplied by the caller either as a string keypath or as a custom-view
/// closure; the chip's visual treatment (capsule, tint, selected ring) is
/// fixed so all consumers look consistent.
///
/// String keypath:
/// ```swift
/// IMChipGroup(genres, id: \.id, label: \.name, selection: $picked)
/// ```
///
/// Custom-view label:
/// ```swift
/// IMChipGroup(genres, id: \.id, selection: $picked) { genre in
///     Label(genre.name, systemImage: "music.note")
/// }
/// ```
public struct IMChipGroup<Item, ID, Label: View>: View where ID: Hashable {

    private let items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    /// Type-erased label factory. Both init paths populate this so `body`
    /// doesn't need to branch on label kind.
    private let makeLabel: (Item) -> AnyView
    private let spacing: CGFloat?
    @Binding private var selection: Set<ID>

    @Environment(\.imTokens) private var tokens

    /// Custom-view label init. The caller supplies a `@ViewBuilder` closure
    /// producing any `View`; the chip's capsule treatment (fill, font, padding,
    /// hairline) is applied around it identically to the string path.
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        selection: Binding<Set<ID>>,
        spacing: CGFloat? = nil,
        @ViewBuilder label: @escaping (Item) -> Label
    ) {
        self.items = items
        self.idKeyPath = id
        self.makeLabel = { AnyView(label($0)) }
        self.spacing = spacing
        self._selection = selection
    }

    public var body: some View {
        FlowLayout(spacing: spacing ?? tokens.spacing.sm) {
            ForEach(items, id: idKeyPath) { item in
                let id = item[keyPath: idKeyPath]
                ChipLabelView(
                    label: makeLabel(item),
                    isSelected: selection.contains(id),
                    action: { toggle(id) }
                )
            }
        }
    }

    private func toggle(_ id: ID) {
        if selection.contains(id) {
            selection.remove(id)
        } else {
            selection.insert(id)
        }
    }
}

// MARK: - String keypath convenience

extension IMChipGroup where Label == Text {
    /// String-keypath init. Wraps the keypath into the closure form using
    /// `Text` with the same caption semibold styling applied internally.
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        label: KeyPath<Item, String>,
        selection: Binding<Set<ID>>,
        spacing: CGFloat? = nil
    ) {
        self.items = items
        self.idKeyPath = id
        self.makeLabel = { AnyView(Text($0[keyPath: label])) }
        self.spacing = spacing
        self._selection = selection
    }
}

// MARK: - Chip

/// Fixed-treatment chip that renders a type-erased label view inside the
/// standard capsule. Both the string-keypath and custom-view-label paths
/// produce an `AnyView` label, so this single struct handles both.
///
/// Visual constants — selected label color and vertical-padding boost — are
/// centralised here so neither init path needs to duplicate them.
private struct ChipLabelView: View {
    /// Label color on the accent-filled selected capsule. Fixed white: the
    /// system accent tints are saturated enough that white stays legible in
    /// both color schemes, and matching the system's tinted-control look
    /// matters more than tracking `Text.primary`.
    private static let selectedLabel = Color.white

    /// Extra vertical padding beyond `spacing.xs` — chips sit between the
    /// `xs` and `sm` steps by design, tall enough to read as pills without
    /// bulking up to row height.
    private static let verticalPadBoost: CGFloat = 2

    let label: AnyView
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.imTokens) private var tokens

    var body: some View {
        Button(action: action) {
            label
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? Self.selectedLabel : IMTheme.Text.primary)
                .padding(.horizontal, tokens.spacing.md)
                .padding(.vertical, tokens.spacing.xs + Self.verticalPadBoost)
                .background(
                    Capsule(style: .continuous)
                        .fill(isSelected ? Color.accentColor : IMTheme.neutralFill)
                )
                .imHairline(
                    Capsule(style: .continuous),
                    width: isSelected ? 0 : IMTheme.hairlineWidth
                )
        }
        .buttonStyle(.plain)
        .animation(tokens.motion.selectionFade, value: isSelected)
    }
}

// MARK: - Flow layout

/// Greedy left-to-right wrapping layout. Each row fills until the next item
/// won't fit, then breaks. Row height matches the tallest item in the row.
///
/// Caches the computed rows keyed by container width so `placeSubviews` can
/// reuse the work `sizeThatFits` did earlier in the same layout cycle.
/// SwiftUI invalidates the cache via `updateCache` when subviews change.
private struct FlowLayout: Layout {
    let spacing: CGFloat

    struct CacheData {
        var width: CGFloat = .nan
        var rows: [Row] = []
    }

    func makeCache(subviews: Subviews) -> CacheData {
        CacheData()
    }

    func updateCache(_ cache: inout CacheData, subviews: Subviews) {
        cache = CacheData()
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout CacheData) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let rows = rows(for: maxWidth, subviews: subviews, cache: &cache)
        let height = rows.reduce(CGFloat(0)) { $0 + $1.height }
                   + CGFloat(max(0, rows.count - 1)) * spacing
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout CacheData) {
        let rows = rows(for: bounds.width, subviews: subviews, cache: &cache)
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
            y += row.height + spacing
        }
    }

    /// Returns cached rows when the requested width matches the cache,
    /// otherwise recomputes and stores. The first call in a layout cycle
    /// pays the full cost; the second call (typically `placeSubviews` after
    /// `sizeThatFits`) hits the cache.
    private func rows(for maxWidth: CGFloat, subviews: Subviews, cache: inout CacheData) -> [Row] {
        if cache.width == maxWidth, !cache.rows.isEmpty {
            return cache.rows
        }
        let computed = layoutRows(maxWidth: maxWidth, subviews: subviews)
        cache.width = maxWidth
        cache.rows = computed
        return computed
    }

    private func layoutRows(maxWidth: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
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

    struct Row {
        var items: [(Int, CGSize)] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }
}

// MARK: - Previews

private struct ChipGroupPreviewContent: View {
    struct Genre: Identifiable {
        let id: Int
        let name: String
    }

    private let genres: [Genre] = [
        Genre(id: 1, name: "Ambient"),
        Genre(id: 2, name: "Jazz"),
        Genre(id: 3, name: "Post-Rock"),
        Genre(id: 4, name: "Electronic"),
        Genre(id: 5, name: "Folk"),
        Genre(id: 6, name: "Classical"),
        Genre(id: 7, name: "Hip-Hop"),
        Genre(id: 8, name: "Soundtrack")
    ]

    @State private var picked: Set<Int> = [2, 4]

    var body: some View {
        IMChipGroup(genres, id: \.id, label: \.name, selection: $picked)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(IMTheme.Surface.page)
    }
}

#Preview("IMChipGroup") {
    ChipGroupPreviewContent()
}

#Preview("IMChipGroup · Dark") {
    ChipGroupPreviewContent()
        .preferredColorScheme(.dark)
}
