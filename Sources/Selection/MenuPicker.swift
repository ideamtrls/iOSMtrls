import SwiftUI

/// Row widget that opens a system `Menu` for picking one of a set of
/// options. SwiftUI's `PickerStyle` isn't publicly conformable, so — like
/// `IMSegmentedControl` — this is a wrapper view rather than a style
/// extension. Generic over a `Hashable` value; mirrors `IMSegmentedControl`'s
/// API shape so the two read the same at the call site. A flat row widget —
/// the caller's card/section provides the surface.
///
/// Visual: leading label slot (caller's headline), trailing "current value
/// chevron.down" cluster (fixed). At accessibility text sizes the cluster
/// moves under the label, aligned to its leading edge. Tap anywhere on the
/// row opens the menu.
///
/// The generic `Label` slot lets callers supply icons, attributed strings,
/// or composite views for the leading area while keeping the fixed treatment
/// — headline font, primary foreground — applied by `IMPickerRowStack`. The
/// trailing value + chevron cluster is always fixed. The string convenience
/// init renders the label as plain `Text` — use it when the label is just a
/// title. Like `SwiftUI.Picker`, the string form leads with the title.
///
/// ```swift
/// // plain string label
/// IMMenuPicker(
///     "Sort by",
///     selection: $sort,
///     options: SortOption.allCases,
///     display: { $0.title }
/// )
///
/// // custom label view
/// IMMenuPicker(
///     selection: $sort,
///     options: SortOption.allCases,
///     display: { $0.title }
/// ) {
///     Label("Sort by", systemImage: "arrow.up.arrow.down")
/// }
/// ```
public struct IMMenuPicker<Value: Hashable, Label: View>: View {
    @Binding public var selection: Value
    public let options: [Value]
    public let display: (Value) -> String
    public let label: Label

    @Environment(\.imTokens) private var tokens

    /// Creates a menu picker with a custom leading label. `display` renders
    /// each option for both the menu entries and the trailing current-value
    /// readout. The `label` builder runs once, here; the picker stores the
    /// built view.
    public init(
        selection: Binding<Value>,
        options: [Value],
        display: @escaping (Value) -> String,
        @ViewBuilder label: () -> Label
    ) {
        self._selection = selection
        self.options = options
        self.display = display
        self.label = label()
    }

    public var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button {
                    selection = option
                } label: {
                    if option == selection {
                        SwiftUI.Label(display(option), systemImage: "checkmark")
                    } else {
                        Text(display(option))
                    }
                }
            }
        } label: {
            // The value cluster stacks under the label at accessibility sizes.
            IMPickerRowStack(controlAtAccessibilitySizes: .underLabel) {
                label
            } control: {
                HStack(spacing: tokens.spacing.xs) {
                    Text(display(selection))
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(IMTheme.Icon.muted)
                }
            }
            // The row padding goes inside the menu's label: a menu takes taps
            // only within its laid-out frame (a content shape past it doesn't
            // reach), so the whole padded row — never under 44 pt tall — opens
            // the menu.
            .imPickerRow()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - String convenience

extension IMMenuPicker where Label == Text {
    /// Creates a menu picker with a plain string leading label, rendered as
    /// `Text` with the fixed headline treatment — the title leads, as in
    /// `SwiftUI.Picker(_:selection:content:)`. Use the `@ViewBuilder` init
    /// when the label needs an icon or composite view.
    public init(
        _ label: String,
        selection: Binding<Value>,
        options: [Value],
        display: @escaping (Value) -> String
    ) {
        self.init(
            selection: selection,
            options: options,
            display: display,
            label: { Text(label) }
        )
    }
}

// MARK: - Previews

struct MenuPickerPreviewContent: View {
    @Binding var sort: String

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                IMMenuPicker(
                    "Sort by",
                    selection: $sort,
                    options: ["Newest", "Oldest", "A–Z"],
                    display: { $0 }
                )
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("MenuPicker") {
    @Previewable @State var sort = "Newest"
    MenuPickerPreviewContent(sort: $sort)
}

#Preview("MenuPicker · Dark") {
    @Previewable @State var sort = "Newest"
    MenuPickerPreviewContent(sort: $sort)
        .preferredColorScheme(.dark)
}
