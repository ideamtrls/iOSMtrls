import SwiftUI

/// Flat row slider widget with optional leading/trailing decoration slots
/// and an optional headline label above the track. A flat row widget —
/// the caller's card/section provides the surface.
///
/// Wraps `SwiftUI.Slider` with the library's spacing, typography, and icon
/// treatment.
///
/// The generic `Leading` / `Trailing` slots take any decorative `View` to
/// flank the track; each builder runs once in `init` and the slider stores
/// the built view. Both slots are hidden from VoiceOver, so they must not
/// hold controls (a mute or step button there can't be reached). Omit a side (via the no-decoration
/// convenience inits) when it is unused. For the common icon/text cases use
/// the convenience initializer that takes one `IMSliderDecoration` per side
/// (`.icon(_)` or `.text(_)`) — it applies the fixed styling and makes the
/// "both icon and text on one side" state unrepresentable.
///
/// VoiceOver reads the row as one element, the native slider, named
/// `accessibilityLabel ?? label`. The visible label and both decorations are
/// hidden; the slider speaks for them. So a slider with no visible label
/// takes an `accessibilityLabel`, and one whose readouts carry its value
/// (a media scrubber's elapsed and remaining times) takes an
/// `accessibilityValue`, spoken in place of the percentage.
///
/// `onEditingChanged` is called with `true` when a drag on the thumb begins
/// and `false` when it ends, as on `SwiftUI.Slider`, so a media scrubber can
/// hold its position while the finger moves and seek once on release.
///
/// ```swift
/// IMSlider(
///     value: $volume,
///     in: 0...1,
///     label: "Volume",
///     leading: .icon("speaker.fill"),
///     trailing: .icon("speaker.wave.3.fill")
/// )
/// ```
public struct IMSlider<Leading: View, Trailing: View>: View {
    /// Nested spelling of `IMSliderDecoration` for contexts where `IMSlider`'s
    /// generic parameters are known.
    public typealias Decoration = IMSliderDecoration

    @Binding public var value: Double
    public let range: ClosedRange<Double>
    public let label: String?
    public let accessibilityValue: String?
    public let accessibilityLabel: String?
    /// Called with `true` when a drag on the thumb begins and `false` when
    /// it ends.
    public let onEditingChanged: (Bool) -> Void
    public let leading: Leading
    public let trailing: Trailing

    @Environment(\.imTokens) private var tokens

    /// Creates a slider with custom leading and trailing decoration views
    /// flanking the track. `label`, when non-nil, renders as a headline above
    /// the track row. `accessibilityLabel` names the slider for VoiceOver in
    /// place of `label`; `accessibilityValue` is spoken in place of the
    /// percentage. `onEditingChanged` is called with `true` when a drag
    /// begins and `false` when it ends.
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        label: String? = nil,
        accessibilityValue: String? = nil,
        accessibilityLabel: String? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self._value = value
        self.range = range
        self.label = label
        self.accessibilityValue = accessibilityValue
        self.accessibilityLabel = accessibilityLabel
        self.onEditingChanged = onEditingChanged
        self.leading = leading()
        self.trailing = trailing()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: tokens.spacing.sm) {
            // Bespoke above-track label — headline, no leading-frame — since it
            // lives in the VStack rather than the row's leading slot. The
            // slider speaks it, so it is not read again on its own.
            if let label {
                Text(label)
                    .font(tokens.typography.rowTitle)
                    .foregroundStyle(IMTheme.Text.primary)
                    .accessibilityHidden(true)
            }
            HStack(spacing: tokens.spacing.sm) {
                leading
                    .accessibilityHidden(true)
                slider
                trailing
                    .accessibilityHidden(true)
            }
        }
        .imPickerRow()
    }

    /// The native slider, the row's one VoiceOver element. It is named
    /// `accessibilityLabel ?? label` ("Volume, 50%, adjustable") and stays
    /// unnamed when both are nil, so the announcement isn't blanked; a
    /// non-nil `accessibilityValue` is spoken in place of the percentage.
    private var slider: some View {
        let name = accessibilityLabel ?? label
        return SwiftUI.Slider(value: $value, in: range, onEditingChanged: onEditingChanged)
            .accessibilityLabel(name ?? "", isEnabled: name != nil)
            .accessibilityValue(accessibilityValue ?? "", isEnabled: accessibilityValue != nil)
    }
}

// MARK: - EmptyView defaults

extension IMSlider where Leading == EmptyView, Trailing == EmptyView {
    /// Creates a slider with no leading or trailing decoration.
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        label: String? = nil,
        accessibilityValue: String? = nil,
        accessibilityLabel: String? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: value,
            in: range,
            label: label,
            accessibilityValue: accessibilityValue,
            accessibilityLabel: accessibilityLabel,
            onEditingChanged: onEditingChanged,
            leading: { EmptyView() },
            trailing: { EmptyView() }
        )
    }
}

extension IMSlider where Trailing == EmptyView {
    /// Creates a slider with a leading decoration and no trailing decoration.
    /// Disfavored so a lone unlabeled closure fills the trailing slot; spell
    /// `leading:` to use this form.
    @_disfavoredOverload
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        label: String? = nil,
        accessibilityValue: String? = nil,
        accessibilityLabel: String? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder leading: () -> Leading
    ) {
        self.init(
            value: value,
            in: range,
            label: label,
            accessibilityValue: accessibilityValue,
            accessibilityLabel: accessibilityLabel,
            onEditingChanged: onEditingChanged,
            leading: leading,
            trailing: { EmptyView() }
        )
    }
}

extension IMSlider where Leading == EmptyView {
    /// Creates a slider with a trailing decoration and no leading decoration.
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        label: String? = nil,
        accessibilityValue: String? = nil,
        accessibilityLabel: String? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in },
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(
            value: value,
            in: range,
            label: label,
            accessibilityValue: accessibilityValue,
            accessibilityLabel: accessibilityLabel,
            onEditingChanged: onEditingChanged,
            leading: { EmptyView() },
            trailing: trailing
        )
    }
}

// MARK: - Slider decoration

/// A single decoration flanking a slider track — an SF Symbol or a short text
/// readout. Modeling each side as one optional value (rather than separate
/// icon/text optionals) makes the ambiguous "both supplied for one side" state
/// unrepresentable: a side is an `.icon` or a `.text`, never both.
public enum IMSliderDecoration: Sendable, Hashable {
    /// An SF Symbol name, rendered in the muted icon color.
    case icon(String)
    /// A short text readout, rendered `.caption.monospacedDigit()` in secondary.
    case text(String)
}

/// One side's decoration as the icon/text convenience renders it — an
/// `IMSliderDecoration` with the fixed styling (muted SF Symbol; caption
/// monospaced-digit secondary text), or nothing when the side is omitted.
///
/// Public only so `IMSlider`'s icon/text initializer can name it in its
/// `where` clause; it has no public initializer. Pass an `IMSliderDecoration`
/// to `IMSlider(value:in:label:leading:trailing:accessibilityValue:accessibilityLabel:onEditingChanged:)`
/// instead of building one.
public struct IMSliderDecorationView: View {
    let decoration: IMSliderDecoration?
    @Environment(\.imTokens) private var tokens

    public var body: some View {
        if let decoration {
            switch decoration {
            case .icon(let name):
                Image(systemName: name)
                    .foregroundStyle(IMTheme.Icon.muted)
            case .text(let string):
                Text(string)
                    .font(tokens.typography.caption.monospacedDigit())
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
    }
}

// MARK: - Icon/text convenience

extension IMSlider where Leading == IMSliderDecorationView, Trailing == IMSliderDecorationView {
    /// Creates a slider whose leading/trailing decorations are SF Symbols or
    /// short text readouts. Each side is one optional `IMSliderDecoration`
    /// (`.icon(_)` or `.text(_)`), so a side can never carry both an icon and
    /// text at once. Omit a side for no decoration.
    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        label: String? = nil,
        leading: IMSliderDecoration? = nil,
        trailing: IMSliderDecoration? = nil,
        accessibilityValue: String? = nil,
        accessibilityLabel: String? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.init(
            value: value,
            in: range,
            label: label,
            accessibilityValue: accessibilityValue,
            accessibilityLabel: accessibilityLabel,
            onEditingChanged: onEditingChanged,
            leading: { IMSliderDecorationView(decoration: leading) },
            trailing: { IMSliderDecorationView(decoration: trailing) }
        )
    }
}

// MARK: - Previews

struct SliderPreviewContent: View {
    @Binding var volume: Double
    @Binding var brightness: Double

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                IMSlider(value: $volume, in: 0...1, label: "Volume")
                IMSlider(
                    value: $volume,
                    in: 0...1,
                    leading: .icon("speaker.fill"),
                    trailing: .icon("speaker.wave.3.fill"),
                    accessibilityLabel: "Volume"
                )
                IMSlider(
                    value: $brightness,
                    in: 0...100,
                    label: "Brightness",
                    leading: .text("0"),
                    trailing: .text("100")
                )
            }
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("Slider") {
    @Previewable @State var volume = 0.6
    @Previewable @State var brightness = 40.0
    SliderPreviewContent(volume: $volume, brightness: $brightness)
}

#Preview("Slider · Dark") {
    @Previewable @State var volume = 0.6
    @Previewable @State var brightness = 40.0
    SliderPreviewContent(volume: $volume, brightness: $brightness)
        .preferredColorScheme(.dark)
}
