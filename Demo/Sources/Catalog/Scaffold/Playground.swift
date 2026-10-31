import SwiftUI
import iOSMtrls

/// Live configurator: the component on the page, the controls that drive it
/// in a card (built from the library's own widgets, hairline-separated), and
/// the Swift code for the current options, regenerated on every change.
///
/// The page owns nothing: a small playground view holds the option `@State`
/// and builds the preview and the code from the same values.
///
/// ```swift
/// Playground {
///     Button(label) {}.buttonStyle(.imPrimary).disabled(isDisabled)
/// } controls: {
///     Toggle("Disabled", isOn: $isDisabled).toggleStyle(.imRow)
/// } code: {
///     "Button(\(label.swiftLiteral)) {}"
///     "    .buttonStyle(.imPrimary)"
///     if isDisabled { "    .disabled(true)" }
/// }
/// ```
///
/// `layout` sets where the preview sits (`StageLayout`): floating within the
/// gutters by default, `.fill` for a screen-like preview.
struct Playground<Preview: View, Controls: View>: View {
    let layout: StageLayout
    let preview: Preview
    let controls: Controls
    let code: String

    init(
        layout: StageLayout = .floating,
        @ViewBuilder preview: () -> Preview,
        @ViewBuilder controls: () -> Controls,
        @CodeBuilder code: () -> [String]
    ) {
        self.layout = layout
        self.preview = preview()
        self.controls = controls()
        self.code = code().joined(separator: "\n")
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

            CodeBlock(code)
                .imCard(padding: .imBlock)
        }
    }
}

/// A labeled playground row for a control that has no label of its own
/// (`IMSegmentedControl`, a bare picker): headline label leading, control
/// trailing, falling back to stacked when the row is too narrow (large text
/// sizes). Matches the library's picker-row rhythm.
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
        .padding(.horizontal, IMTheme.Spacing.lg)
        .padding(.vertical, IMTheme.Spacing.md)
        .frame(minHeight: IMTheme.rowMinHeight)
    }

    private var labelText: some View {
        Text(label)
            .font(.headline)
            .foregroundStyle(IMTheme.Text.primary)
    }
}

/// Builds generated playground code one line per expression, with `if`,
/// `if/else`, `switch`, and `for` — so the generator reads like the code it
/// emits.
@resultBuilder
enum CodeBuilder {
    static func buildExpression(_ line: String) -> [String] { [line] }
    static func buildExpression(_ lines: [String]) -> [String] { lines }
    static func buildBlock(_ parts: [String]...) -> [String] { parts.flatMap(\.self) }
    static func buildOptional(_ part: [String]?) -> [String] { part ?? [] }
    static func buildEither(first part: [String]) -> [String] { part }
    static func buildEither(second part: [String]) -> [String] { part }
    static func buildArray(_ parts: [[String]]) -> [String] { parts.flatMap(\.self) }
}

extension String {
    /// This string as a Swift string literal, quotes and escapes included —
    /// for splicing user-typed text into generated code.
    var swiftLiteral: String {
        let escaped = self
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
        return "\"\(escaped)\""
    }
}
