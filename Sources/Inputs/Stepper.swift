import SwiftUI

/// Flat row stepper widget: leading label, trailing `-` / `+` control. The value
/// isn't shown, so a caller that needs it on screen puts it in the label.
/// At accessibility text sizes the controls move under the label, aligned to
/// its leading edge. A flat row widget — the caller's card/section provides
/// the surface.
///
/// Accepts `Int` values only. For fractional values use `IMSlider`.
///
/// The generic `Label` slot lets callers supply icons, attributed strings, or
/// composite views for the leading area while keeping the fixed treatment —
/// headline font, primary foreground — applied in the generic body. The string
/// convenience init renders the label as plain `Text` — use it when the label
/// is just a title. Like `SwiftUI.Stepper`, the string form leads with the
/// title:
///
/// ```swift
/// IMStepper("Guests", value: $guests, in: 1...12)
/// ```
///
/// The string form names the −/+ control for VoiceOver by its title. A custom
/// label names it with `accessibilityLabel`, and the label is then usually
/// hidden from VoiceOver so the row reads once:
///
/// ```swift
/// IMStepper(value: $cups, in: 0...10, accessibilityLabel: "Coffee") {
///     Label("Coffee", systemImage: "cup.and.saucer")
///         .accessibilityHidden(true)
/// }
/// ```
public struct IMStepper<Label: View>: View {
    @Binding public var value: Int
    public let range: ClosedRange<Int>
    public let step: Int
    public let label: Label

    /// Spoken name for the native stepper, so VoiceOver announces "Guests"
    /// alongside the value: the string convenience's title, or the custom
    /// init's `accessibilityLabel`. `nil` leaves the control unnamed.
    private let accessibilityLabelText: String?

    /// Creates a stepper with a custom leading label. `value` is clamped to
    /// `range` and moves by `step` per tap. The `label` builder runs once,
    /// here; the stepper stores the built view.
    ///
    /// A non-nil `accessibilityLabel` names the native −/+ control for
    /// VoiceOver, as the string init's title does. Hide the label from
    /// VoiceOver (`.accessibilityHidden(true)`) once the control carries the
    /// name, so the row reads once. `nil` leaves the control unnamed.
    public init(
        value: Binding<Int>,
        in range: ClosedRange<Int>,
        step: Int = 1,
        accessibilityLabel: String? = nil,
        @ViewBuilder label: () -> Label
    ) {
        self._value = value
        self.range = range
        self.step = step
        self.label = label()
        self.accessibilityLabelText = accessibilityLabel
    }

    public var body: some View {
        // The controls stack under the label at accessibility sizes.
        IMPickerRowStack(controlAtAccessibilitySizes: .underLabel) {
            label
        } control: {
            nativeStepper
        }
        .imPickerRow()
    }

    /// The native stepper — its value readout fills the label slot, and the
    /// spoken name (the string convenience's title or the custom init's
    /// `accessibilityLabel`) names it for VoiceOver so the control reads as
    /// "Guests, 2" rather than a bare "2".
    @ViewBuilder private var nativeStepper: some View {
        let stepper = SwiftUI.Stepper(
            value: $value,
            in: range,
            step: step
        ) {
            Text("\(value)")
                .monospacedDigit()
        }
        .labelsHidden()

        if let accessibilityLabelText {
            stepper.accessibilityLabel(accessibilityLabelText)
        } else {
            stepper
        }
    }
}

// MARK: - String convenience

extension IMStepper where Label == Text {
    /// Creates a stepper with a plain string label, rendered as `Text` with the
    /// fixed headline treatment — the title leads, as in
    /// `SwiftUI.Stepper(_:value:in:step:)`. Use the `@ViewBuilder` init when
    /// the label needs an icon or composite view.
    nonisolated public init(
        _ label: String,
        value: Binding<Int>,
        in range: ClosedRange<Int>,
        step: Int = 1
    ) {
        self._value = value
        self.range = range
        self.step = step
        self.label = Text(label)
        // Carry the string through so the native stepper is named for VoiceOver.
        self.accessibilityLabelText = label
    }
}

// MARK: - Previews

struct StepperPreviewContent: View {
    @Binding var guests: Int
    @Binding var copies: Int

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                IMStepper("Guests", value: $guests, in: 1...12)
                IMStepper("Copies", value: $copies, in: 0...100, step: 5)
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("Stepper") {
    @Previewable @State var guests = 2
    @Previewable @State var copies = 20
    StepperPreviewContent(guests: $guests, copies: $copies)
}

#Preview("Stepper · Dark") {
    @Previewable @State var guests = 2
    @Previewable @State var copies = 20
    StepperPreviewContent(guests: $guests, copies: $copies)
        .preferredColorScheme(.dark)
}
