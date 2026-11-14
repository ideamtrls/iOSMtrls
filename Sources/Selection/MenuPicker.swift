import SwiftUI

/// Row widget for picking one of a set of options: tapping the row brings
/// the field into the spotlight — its name over a card of the options, the
/// current one checked — and tapping an option picks it and closes.
/// SwiftUI's `PickerStyle` isn't publicly conformable, so — like
/// `IMSegmentedControl` — this is a wrapper view rather than a style
/// extension. Generic over a `Hashable` value; mirrors `IMSegmentedControl`'s
/// API shape so the two read the same at the call site. A flat row widget —
/// the caller's card/section provides the surface.
///
/// Visual: leading label slot (caller's headline), trailing "current value
/// chevron.down" cluster (fixed). At accessibility text sizes the cluster
/// moves under the label, aligned to its leading edge. Tap anywhere on the
/// row to choose.
///
/// The generic `Label` slot lets callers supply icons, attributed strings,
/// or composite views for the leading area while keeping the fixed treatment
/// — headline font, primary foreground — applied by `IMPickerRowStack`. The
/// trailing value + chevron cluster is always fixed. The string convenience
/// init renders the label as plain `Text`, and names the spotlight with it;
/// with a custom label the spotlight has no header. Like `SwiftUI.Picker`,
/// the string form leads with the title.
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
    /// The spotlight's header: the string form's title, or `nil`.
    let title: String?

    @State private var isChoosing = false
    @Environment(\.imTokens) private var tokens

    /// Creates a menu picker with a custom leading label. `display` renders
    /// each option for both the spotlight's rows and the trailing
    /// current-value readout. The `label` builder runs once, here; the picker
    /// stores the built view. The spotlight has no header with a custom label.
    public init(
        selection: Binding<Value>,
        options: [Value],
        display: @escaping (Value) -> String,
        @ViewBuilder label: () -> Label
    ) {
        self.init(selection: selection, options: options, display: display, title: nil, label: label)
    }

    init(
        selection: Binding<Value>,
        options: [Value],
        display: @escaping (Value) -> String,
        title: String?,
        @ViewBuilder label: () -> Label
    ) {
        self._selection = selection
        self.options = options
        self.display = display
        self.title = title
        self.label = label()
    }

    public var body: some View {
        Button {
            imInstantSwitch { isChoosing = true }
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
            // The whole padded row — never under 44 pt tall — opens it.
            .imPickerRow()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .imFieldSpotlight(isPresented: $isChoosing, title: title) {
            IMPickerOptions(selection: $selection, options: options, display: display)
        }
    }
}

// MARK: - The options

/// The options of a picker in the spotlight, one row each on its card, the
/// current one checked: a tap writes `selection` and closes the spotlight.
/// `IMMenuPicker` opens these; give them to `.imPickerSpotlight` to open the
/// same options from any other control.
///
/// Each row is the option's text in the row title font with a trailing
/// accent checkmark on the current one, padded by the row recipe, the whole
/// row tappable; VoiceOver reads the current one as selected. Outside a
/// spotlight a tap only writes `selection`.
public struct IMPickerOptions<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [Value]
    let display: (Value) -> String

    @Environment(\.imTokens) private var tokens
    @Environment(\.imPickerSpotlight) private var spotlight

    /// Creates the option rows. `display` renders each option's row.
    public init(
        selection: Binding<Value>,
        options: [Value],
        display: @escaping (Value) -> String
    ) {
        self._selection = selection
        self.options = options
        self.display = display
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    selection = option
                    spotlight?.close()
                } label: {
                    HStack(spacing: tokens.spacing.md) {
                        Text(display(option))
                            .font(tokens.typography.rowTitle)
                            .foregroundStyle(IMTheme.Text.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color.accentColor)
                                .accessibilityHidden(true)
                        }
                    }
                    .imRowPadding()
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

// MARK: - String convenience

extension IMMenuPicker where Label == Text {
    /// Creates a menu picker with a plain string leading label, rendered as
    /// `Text` with the fixed headline treatment — the title leads, as in
    /// `SwiftUI.Picker(_:selection:content:)` — that also names the spotlight
    /// the options open in. Use the `@ViewBuilder` init when the label needs
    /// an icon or composite view.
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
            title: label,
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
