import SwiftUI

/// Thin generic wrapper over `Picker(.segmented)`. SwiftUI's `PickerStyle` is
/// not publicly conformable, so this can't be expressed as a `PickerStyle`
/// extension.
///
/// Unlike other picker primitives, this doesn't wrap in `.imCard()` — the
/// system segmented pill is already a self-contained chrome, and an outer
/// card would nest "card around pill" which reads as double framing. Pad
/// from screen edges at the call site if needed.
///
/// Shadows nothing in SwiftUI's namespace.
public struct IMSegmentedControl<Value: Hashable>: View {
    /// One segment: a display `label` paired with the `value` it selects.
    /// Identified by its value, so values must be unique within `options`.
    /// `Hashable` (and so `Equatable`) over both its label and value.
    public struct Option: Identifiable, Hashable {
        public let label: String
        public let value: Value

        /// Synthesised identity — delegates to `value` so no stored `id` is
        /// needed. Values must be unique within an `options` array.
        public var id: Value { value }

        /// Creates a segment option from a display label and its value.
        public init(label: String, value: Value) {
            self.label = label
            self.value = value
        }
    }

    @Binding public var selection: Value
    public let options: [Option]

    /// Creates a segmented control over the given options.
    public init(selection: Binding<Value>, options: [Option]) {
        self._selection = selection
        self.options = options
    }

    public var body: some View {
        Picker("", selection: $selection) {
            ForEach(options) { opt in
                Text(opt.label).tag(opt.value)
            }
        }
        .pickerStyle(.segmented)
    }
}

// An `Option` only stores a `String` label and a `Value`, so it is safe to
// send across actors whenever the selected `Value` is. Conditional so the
// conformance tracks the caller's value type rather than being forced.
extension IMSegmentedControl.Option: Sendable where Value: Sendable {}

// MARK: - Previews

struct SegmentedControlPreviewContent: View {
    @Binding var range: String

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMSegmentedControl(
                selection: $range,
                options: [
                    .init(label: "Day", value: "day"),
                    .init(label: "Week", value: "week"),
                    .init(label: "Month", value: "month"),
                ]
            )
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("SegmentedControl") {
    @Previewable @State var range = "week"
    SegmentedControlPreviewContent(range: $range)
}

#Preview("SegmentedControl · Dark") {
    @Previewable @State var range = "week"
    SegmentedControlPreviewContent(range: $range)
        .preferredColorScheme(.dark)
}
