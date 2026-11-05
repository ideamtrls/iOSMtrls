import SwiftUI
import iOSMtrls

/// Live configurator: the component on the page and the controls that drive
/// it in a card (built from the library's own widgets, hairline-separated).
///
/// The page owns nothing: a small playground view holds the option `@State`.
///
/// ```swift
/// Playground {
///     Button(label) {}.buttonStyle(.imPrimary).disabled(isDisabled)
/// } controls: {
///     Toggle("Disabled", isOn: $isDisabled).toggleStyle(.imRow)
/// }
/// ```
///
/// `layout` sets where the preview sits (`StageLayout`): floating within the
/// gutters by default, `.fill` for a screen-like preview.
struct Playground<Preview: View, Controls: View>: View {
    let layout: StageLayout
    let preview: Preview
    let controls: Controls

    init(
        layout: StageLayout = .floating,
        @ViewBuilder preview: () -> Preview,
        @ViewBuilder controls: () -> Controls
    ) {
        self.layout = layout
        self.preview = preview()
        self.controls = controls()
    }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Stage(layout) { preview }

            Group(subviews: controls) { rows in
                VStack(spacing: 0) {
                    ForEach(rows) { row in
                        row
                        if row.id != rows.last?.id {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                    }
                }
            }
            .imCard()
        }
    }
}

/// A labeled playground row for a control that has no label of its own
/// (`IMSegmentedControl`, a bare picker): headline label leading, control
/// trailing, falling back to stacked when the row is too narrow (large text
/// sizes). Padded with `.imRowPadding()`, the library's row rhythm.
struct PlaygroundRow<Control: View>: View {
    let label: String
    let control: Control

    init(_ label: String, @ViewBuilder control: () -> Control) {
        self.label = label
        self.control = control()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: IMTheme.Spacing.md) {
                labelText
                Spacer(minLength: IMTheme.Spacing.md)
                control.fixedSize()
            }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                labelText
                control
            }
        }
        .imRowPadding()
    }

    private var labelText: some View {
        Text(label)
            .font(.headline)
            .foregroundStyle(IMTheme.Text.primary)
    }
}
