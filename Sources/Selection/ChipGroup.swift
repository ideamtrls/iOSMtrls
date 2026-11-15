import SwiftUI

/// Wrapping flow of selectable chip buttons. Renders a chip per item. With a
/// `Set` selection a tap toggles the chip's membership; with a single `ID`
/// selection a tap chooses that chip, and tapping the chosen chip keeps it
/// chosen, so exactly one is always selected. Wraps to the next line when a
/// row's chips overflow the container width (an ``IMFlowLayout``).
///
/// Visual mechanics + selection — the primitive owns the layout and the
/// tap-to-toggle plumbing, and writes through `selection`. The label per item
/// is supplied by the caller either as a string keypath or as a custom-view
/// closure; the chip's visual treatment (capsule, tint, hairline) is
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
///
/// Single choice, a `Binding<ID>` in place of the set:
/// ```swift
/// IMChipGroup(filters, label: \.title, selection: $filter)
/// ```
public struct IMChipGroup<Item, ID, Label: View>: View where ID: Hashable {

    private let items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    /// Label factory. Every init populates this so `body` doesn't need
    /// to branch on label kind.
    private let makeLabel: (Item) -> Label
    private let spacing: CGFloat?
    /// Whether a chip's id is selected, and what a tap on it does. Each init
    /// builds these from its binding (a set toggles, a single id chooses) so
    /// `body` doesn't branch on the selection mode.
    private let isSelected: (ID) -> Bool
    private let choose: (ID) -> Void

    @Environment(\.imTokens) private var tokens

    private init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        spacing: CGFloat?,
        isSelected: @escaping (ID) -> Bool,
        choose: @escaping (ID) -> Void,
        makeLabel: @escaping (Item) -> Label
    ) {
        self.items = items
        self.idKeyPath = id
        self.spacing = spacing
        self.isSelected = isSelected
        self.choose = choose
        self.makeLabel = makeLabel
    }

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
        self.init(
            items, id: id, spacing: spacing,
            isSelected: { selection.wrappedValue.contains($0) },
            choose: { id in
                if selection.wrappedValue.contains(id) {
                    selection.wrappedValue.remove(id)
                } else {
                    selection.wrappedValue.insert(id)
                }
            },
            makeLabel: label
        )
    }

    /// Single-choice custom-view label init. A tap sets `selection` to that
    /// chip's id; tapping the chosen chip keeps it chosen.
    ///
    /// ```swift
    /// IMChipGroup(filters, id: \.self, selection: $filter) { Text($0) }
    /// ```
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        selection: Binding<ID>,
        spacing: CGFloat? = nil,
        @ViewBuilder label: @escaping (Item) -> Label
    ) {
        self.init(
            items, id: id, spacing: spacing,
            isSelected: { selection.wrappedValue == $0 },
            choose: { selection.wrappedValue = $0 },
            makeLabel: label
        )
    }

    public var body: some View {
        IMFlowLayout(spacing: spacing ?? tokens.spacing.sm) {
            ForEach(items, id: idKeyPath) { item in
                let id = item[keyPath: idKeyPath]
                ChipLabelView(
                    label: makeLabel(item),
                    isSelected: isSelected(id),
                    action: { choose(id) }
                )
            }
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
        self.init(items, id: id, selection: selection, spacing: spacing) { Text($0[keyPath: label]) }
    }

    /// Single-choice string-keypath init. A tap sets `selection` to that
    /// chip's id; tapping the chosen chip keeps it chosen.
    ///
    /// ```swift
    /// IMChipGroup(["All", "Kyoto"], id: \.self, label: \.self, selection: $filter)
    /// ```
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        label: KeyPath<Item, String>,
        selection: Binding<ID>,
        spacing: CGFloat? = nil
    ) {
        self.init(items, id: id, selection: selection, spacing: spacing) { Text($0[keyPath: label]) }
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

    /// Single-choice custom-view label init for `Identifiable` items — a tap
    /// sets `selection` to the chip's item `id`.
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        selection: Binding<ID>,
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

    /// Single-choice string-keypath init for `Identifiable` items.
    ///
    /// ```swift
    /// IMChipGroup(model.filters, label: \.title, selection: $model.filter)
    /// ```
    ///
    /// `spacing` defaults to the inherited token (`spacing.sm`) when `nil`.
    public init(
        _ items: [Item],
        label: KeyPath<Item, String>,
        selection: Binding<ID>,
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
                .foregroundStyle(isSelected ? AnyShapeStyle(Self.selectedLabel) : AnyShapeStyle(IMTheme.Text.primary))
                .padding(.horizontal, tokens.spacing.md)
                .padding(.vertical, tokens.spacing.xs + Self.verticalPadBoost)
                // The accent capsule fades in over the unselected surface
                // (the crossfade), so a selected chip keeps the accent in
                // either setting.
                .background(
                    Capsule(style: .continuous)
                        .fill(Color.accentColor)
                        .opacity(isSelected ? 1 : 0)
                )
                .modifier(ChipSurface(isSelected: isSelected))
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

/// The unselected chip's surface, always drawn beneath the accent capsule:
/// the quiet fill with the selection ring when the look is solid, else frost
/// or the tint with the frosted edge.
private struct ChipSurface: ViewModifier {
    let isSelected: Bool
    @Environment(\.imSurfaceLook) private var look

    @ViewBuilder
    func body(content: Content) -> some View {
        if look == .solid {
            content
                .background(Capsule(style: .continuous).fill(IMTheme.quietChipFill))
                .imHairline(
                    Capsule(style: .continuous),
                    width: isSelected ? 0 : IMTheme.hairlineWidth
                )
        } else {
            content.imElevatedSurface(Capsule(style: .continuous), elevation: .none)
        }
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

struct ChipGroupSingleChoicePreviewContent: View {
    private let filters = ["All", "Favorites", "Brooklyn", "Kyoto", "Lisbon", "Reykjavík"]

    @State private var filter = "Kyoto"

    var body: some View {
        IMChipGroup(filters, id: \.self, label: \.self, selection: $filter)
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

#Preview("IMChipGroup · Single choice") {
    ChipGroupSingleChoicePreviewContent()
}
