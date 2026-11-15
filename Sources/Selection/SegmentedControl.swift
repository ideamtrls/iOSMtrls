import SwiftUI

/// One choice from a few short options, shown side by side as segments of
/// one track. A wrapper view rather than a picker style: SwiftUI's
/// `PickerStyle` isn't publicly conformable.
///
/// It draws its own track and segments, so it follows the app's surface
/// setting (`IMTokens.surfaceFill`) like a chip, in the look it resolves
/// where it sits:
///
/// - Solid (a solid app, or under Reduce Transparency): a quiet
///   `IMTheme.neutralFill` track, and the chosen segment an opaque pill on
///   it with no shadow — white in light mode, gray in dark mode — its label
///   in the mode's text color.
/// - Frosted (a frosted app, on the backdrop layer) and tinted (on frost):
///   the track is frost or the tint with the frosted edge and no shadow,
///   and the chosen segment is the accent with a white label, as a selected
///   chip.
///
/// Every other label is `IMTheme.Text.primary` where the track leaves it.
/// Each segment is a button, and the chosen one is selected for VoiceOver.
/// A segment draws about 26 pt tall, in a track about 30 pt tall, and takes
/// taps 44 pt tall. Labels grow with Dynamic Type and wrap rather than
/// truncate (a word wider than its segment breaks inside the word, so keep
/// labels short); every segment takes an equal width and the tallest one's
/// height. The first option sits at the leading end, so right to left it is
/// at the right. The chosen pill slides to a new choice, and moves without
/// the slide under Reduce Motion.
///
/// Not wrapped in `.imCard()`: the track is its own chrome, and a card
/// around it would frame it twice. Pad from the screen edges at the call
/// site.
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

    /// Space between the track's edge and the thumb.
    private static var trackInset: CGFloat { 2 }
    /// A segment's vertical padding beyond `spacing.xs`, as a chip's, so the thumb is a chip's height.
    private static var verticalPadBoost: CGFloat { 2 }
    /// The chosen label on the accent: white, as on a selected chip.
    private static var labelOnAccent: Color { .white }

    @Environment(\.imTokens) private var tokens
    @Environment(\.imSurfaceLook) private var look
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var thumbSpace

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(options) { option in
                let isChosen = option.value == selection
                let onSolidThumb = isChosen && look == .solid
                Button { selection = option.value } label: {
                    Text(option.label)
                        .font(tokens.typography.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(isChosen && !onSolidThumb
                            ? AnyShapeStyle(Self.labelOnAccent) : AnyShapeStyle(IMTheme.Text.primary))
                        // On the solid thumb the chosen label takes the mode's text color, even over art.
                        .transformEnvironment(\.imContentBackground) { if onSolidThumb { $0 = .surface } }
                        .padding(.horizontal, tokens.spacing.sm)
                        .padding(.vertical, tokens.spacing.xs + Self.verticalPadBoost)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background {
                            if isChosen {
                                SegmentThumb(look: look).matchedGeometryEffect(id: "thumb", in: thumbSpace)
                            }
                        }
                        // A segment draws about 26 pt tall; it takes taps 44 pt tall.
                        .imMinimumHitArea()
                }
                .buttonStyle(.plain)
                // The chosen segment reports itself as selected, so VoiceOver
                // announces the choice, not just a row of buttons.
                .accessibilityAddTraits(isChosen ? .isSelected : [])
            }
        }
        // Every segment as tall as the tallest, so a wrapped label grows the whole strip.
        .fixedSize(horizontal: false, vertical: true)
        .padding(Self.trackInset)
        .modifier(SegmentTrack(look: look))
        // The thumb slides to the new choice; under Reduce Motion it moves
        // without the slide.
        .animation(tokens.motion.resolvedOrNil(tokens.motion.snapSpring, reduceMotion: reduceMotion), value: selection)
    }
}

// An `Option` only stores a `String` label and a `Value`, so it is safe to
// send across actors whenever the selected `Value` is. Conditional so the
// conformance tracks the caller's value type rather than being forced.
extension IMSegmentedControl.Option: Sendable where Value: Sendable {}

/// The track behind every segment: the quiet `neutralFill` with no outline
/// when the look is solid, else frost or the tint with the frosted edge and
/// no shadow, as an unselected chip.
private struct SegmentTrack: ViewModifier {
    let look: IMSurfaceLook

    @ViewBuilder
    func body(content: Content) -> some View {
        if look == .solid {
            content.background(Capsule(style: .continuous).fill(IMTheme.neutralFill))
        } else {
            content.imElevatedSurface(Capsule(style: .continuous), elevation: .none, look: look)
        }
    }
}

/// The chosen segment's pill: an opaque `segmentThumbFill` capsule on the
/// solid track, flat like the track it sits in, else the accent, as a
/// selected chip. Neither casts a shadow.
private struct SegmentThumb: View {
    let look: IMSurfaceLook

    var body: some View {
        if look == .solid {
            Capsule(style: .continuous).fill(IMTheme.segmentThumbFill)
        } else {
            Capsule(style: .continuous).fill(Color.accentColor)
        }
    }
}

// MARK: - Previews

struct SegmentedControlPreviewContent: View {
    @Binding var range: String

    private static let ranges: [IMSegmentedControl<String>.Option] = [
        .init(label: "Day", value: "day"),
        .init(label: "Week", value: "week"),
        .init(label: "Month", value: "month"),
    ]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMSegmentedControl(selection: $range, options: Self.ranges)
            // The same control in a frosted app: a frosted track, the choice in the accent.
            IMSegmentedControl(selection: $range, options: Self.ranges)
                .imTokens { $0.surfaceFill = .frosted }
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
