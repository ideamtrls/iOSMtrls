import SwiftUI

/// Wrapping flow of selectable chip buttons. Renders a chip per item, tap to
/// toggle membership in the `selection` set. Wraps to the next line when a
/// row's chips overflow the container width (an ``IMFlowLayout``).
///
/// Visual mechanics + selection — the primitive owns the layout and the
/// tap-to-toggle plumbing, and writes through `selection`. The label per item
/// is supplied by the caller either as a string keypath or as a custom-view
/// closure; the chip's visual treatment (capsule, tint, selected ring) is
/// fixed so all consumers look consistent.
///
/// Like `ForEach`, chips key on an `id:` key path, or on the items' own `id`
/// when `Item` is `Identifiable` (then `selection` holds `Item.ID`s).
///
/// String keypath:
/// ```swift
/// IMChipGroup(genres, label: \.name, selection: $picked)
/// ```
///
/// Custom-view label:
/// ```swift
/// IMChipGroup(genres, selection: $picked) { genre in
///     Label(genre.name, systemImage: "music.note")
/// }
/// ```
///
/// Explicit identity, for items that aren't `Identifiable`:
/// ```swift
/// IMChipGroup(tags, id: \.self, label: \.self, selection: $picked)
/// ```
public struct IMChipGroup<Item, ID, Label: View>: View where ID: Hashable {

    private let items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    /// Label factory. Both init paths populate this so `body` doesn't need
    /// to branch on label kind.
    private let makeLabel: (Item) -> Label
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
        self.makeLabel = label
        self.spacing = spacing
        self._selection = selection
    }

    public var body: some View {
        IMFlowLayout(spacing: spacing ?? tokens.spacing.sm) {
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
        self.makeLabel = { Text($0[keyPath: label]) }
        self.spacing = spacing
        self._selection = selection
    }
}

// MARK: - Identifiable conveniences

extension IMChipGroup where Item: Identifiable, ID == Item.ID {
    /// Custom-view label init for `Identifiable` items — each chip keys on its
    /// item's `id`, as in `ForEach(_:content:)`, so `selection` holds item IDs.
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        selection: Binding<Set<ID>>,
        spacing: CGFloat? = nil,
        @ViewBuilder label: @escaping (Item) -> Label
    ) {
        self.init(items, id: \.id, selection: selection, spacing: spacing, label: label)
    }
}

extension IMChipGroup where Item: Identifiable, ID == Item.ID, Label == Text {
    /// String-keypath init for `Identifiable` items — each chip keys on its
    /// item's `id`, as in `ForEach(_:content:)`, so `selection` holds item IDs.
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        label: KeyPath<Item, String>,
        selection: Binding<Set<ID>>,
        spacing: CGFloat? = nil
    ) {
        self.init(items, id: \.id, label: label, selection: selection, spacing: spacing)
    }
}

// MARK: - Chip

/// Fixed-treatment chip that renders the caller's label view inside the
/// standard capsule. Generic over the label, so the string-keypath (`Text`)
/// and custom-view-label paths share this single struct.
///
/// Visual constants — selected label color and vertical-padding boost — are
/// centralised here so neither init path needs to duplicate them.
private struct ChipLabelView<Label: View>: View {
    /// Label color on the accent-filled selected capsule. Fixed white: the
    /// system accent tints are saturated enough that white stays legible in
    /// both color schemes, and matching the system's tinted-control look
    /// matters more than tracking `Text.primary`.
    private static var selectedLabel: Color { .white }

    /// Extra vertical padding beyond `spacing.xs` — chips sit between the
    /// `xs` and `sm` steps by design, tall enough to read as pills without
    /// bulking up to row height.
    private static var verticalPadBoost: CGFloat { 2 }

    let label: Label
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            label
                .font(tokens.typography.caption.weight(.semibold))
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
                // A chip draws about 28 pt tall; it takes taps 44 pt tall,
                // reaching into the gap between rows.
                .imMinimumHitArea()
        }
        .buttonStyle(.plain)
        // A toggle button: VoiceOver announces the chip as a button and, while
        // it's in the selection, as selected — the fill alone isn't spoken.
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        // Fill crossfade, routed through the Reduce-Motion resolver: under RM
        // it softens to the package's `overlayFade` ease.
        .animation(tokens.motion.resolved(tokens.motion.selectionFade, reduceMotion: reduceMotion), value: isSelected)
    }
}

// MARK: - Previews

struct ChipGroupPreviewContent: View {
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
        IMChipGroup(genres, label: \.name, selection: $picked)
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
