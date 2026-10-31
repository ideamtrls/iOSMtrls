import SwiftUI
import iOSMtrls

struct SliderPage: View {
    static let entry = ComponentEntry(
        id: "slider",
        category: .inputs,
        title: "Slider",
        summary: "Flat row slider with icon or text ends",
        systemImage: "slider.horizontal.3",
        keywords: ["IMSlider", "IMSliderDecoration", "Slider", "range", "volume", "brightness"],
        related: ["stepper", "toggle", "nowPlayingScene"]
    ) { SliderPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewSlider()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewSlider()
                .imCard()
        } playground: {
            SliderPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Labeled") {
                    FlatLabeledSlider()
                } card: {
                    CardLabeledSlider()
                }
                ExamplePair("Icon ends") {
                    FlatIconSlider()
                } card: {
                    CardIconSlider()
                }
                ExamplePair("Text ends") {
                    FlatTextSlider()
                } card: {
                    CardTextSlider()
                }
                ExamplePair("Stacked") {
                    FlatSliders()
                } card: {
                    CardSliders()
                }
            }

            ExampleGroup("Content") {
                Example("Custom decoration") {
                    CustomDecorationSlider()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("value", type: "Binding<Double>", "The current value."),
        .init("range", type: "ClosedRange<Double>", "The `in:` argument. Lowest and highest value of the track."),
        .init("label", type: "String?", default: "nil", "Headline above the track. Also names the slider for VoiceOver."),
        .init(
            "leading", type: "IMSliderDecoration?", default: "nil",
            "Decoration left of the track: `.icon(_)` (muted SF Symbol) or `.text(_)` (caption, monospaced digits). One per side, never both."
        ),
        .init("trailing", type: "IMSliderDecoration?", default: "nil", "Decoration right of the track. Same options as `leading`."),
        .init(
            "leading / trailing", type: "@ViewBuilder () -> some View", default: "EmptyView",
            "The generic form. Any view flanks the track; each builder runs once in `init`. Omit a side for no decoration."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Re-tunes the row's spacing for everything below it."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("With a label, reads “Volume, 50%, adjustable”. Without one, only the percentage is read, so pass a label whenever the surrounding row doesn't name the slider. Decoration icons are not hidden from VoiceOver."),
        .dynamicType("The label uses the headline style and the row grows with it. Text decorations use caption and scale too; the track keeps its width."),
        .reduceMotion("No motion. The thumb is the system slider."),
    ]
}

private struct PreviewSlider: View {
    @State private var volume = 0.6

    var body: some View {
        IMSlider(value: $volume, in: 0...1, label: "Volume", leading: .icon("speaker.fill"), trailing: .icon("speaker.wave.3.fill"))
    }
}

// example: Labeled / Flat
private struct FlatLabeledSlider: View {
    @State private var volume = 0.6

    var body: some View {
        IMSlider(value: $volume, in: 0...1, label: "Volume")
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Labeled / Card
private struct CardLabeledSlider: View {
    @State private var volume = 0.6

    var body: some View {
        IMSlider(value: $volume, in: 0...1, label: "Volume")
            .imCard()
    }
}
// end example

// example: Icon ends / Flat
private struct FlatIconSlider: View {
    @State private var brightness = 0.4

    var body: some View {
        IMSlider(
            value: $brightness,
            in: 0...1,
            leading: .icon("sun.min"),
            trailing: .icon("sun.max.fill")
        )
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Icon ends / Card
private struct CardIconSlider: View {
    @State private var brightness = 0.4

    var body: some View {
        IMSlider(
            value: $brightness,
            in: 0...1,
            leading: .icon("sun.min"),
            trailing: .icon("sun.max.fill")
        )
        .imCard()
    }
}
// end example

// example: Text ends / Flat
private struct FlatTextSlider: View {
    @State private var radius = 40.0

    var body: some View {
        IMSlider(
            value: $radius,
            in: 0...100,
            label: "Search Radius",
            leading: .text("0 km"),
            trailing: .text("100 km")
        )
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Text ends / Card
private struct CardTextSlider: View {
    @State private var radius = 40.0

    var body: some View {
        IMSlider(
            value: $radius,
            in: 0...100,
            label: "Search Radius",
            leading: .text("0 km"),
            trailing: .text("100 km")
        )
        .imCard()
    }
}
// end example

// example: Stacked / Flat
private struct FlatSliders: View {
    @State private var volume = 0.6
    @State private var bass = 30.0
    @State private var treble = 70.0

    var body: some View {
        VStack(spacing: 0) {
            IMSlider(value: $volume, in: 0...1, label: "Volume", leading: .icon("speaker.fill"), trailing: .icon("speaker.wave.3.fill"))
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSlider(value: $bass, in: 0...100, label: "Bass", leading: .text("0"), trailing: .text("100"))
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSlider(value: $treble, in: 0...100, label: "Treble", leading: .text("0"), trailing: .text("100"))
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Stacked / Card
private struct CardSliders: View {
    @State private var volume = 0.6
    @State private var bass = 30.0
    @State private var treble = 70.0

    var body: some View {
        VStack(spacing: 0) {
            IMSlider(value: $volume, in: 0...1, label: "Volume", leading: .icon("speaker.fill"), trailing: .icon("speaker.wave.3.fill"))
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSlider(value: $bass, in: 0...100, label: "Bass", leading: .text("0"), trailing: .text("100"))
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSlider(value: $treble, in: 0...100, label: "Treble", leading: .text("0"), trailing: .text("100"))
        }
        .imCard()
    }
}
// end example

// example: Custom decoration
private struct CustomDecorationSlider: View {
    @State private var temperature = 21.0

    var body: some View {
        IMSlider(value: $temperature, in: 16...30, label: "Thermostat") {
            Image(systemName: "snowflake")
                .foregroundStyle(IMTheme.Semantic.info)
        } trailing: {
            Text("\(Int(temperature))°")
                .font(.headline.monospacedDigit())
        }
        .imCard()
    }
}
// end example

/// Label and both ends, live.
private struct SliderPlayground: View {
    @State private var hasLabel = true
    @State private var leading = End.icon
    @State private var trailing = End.icon
    @State private var value = 0.5

    var body: some View {
        Playground {
            IMSlider(
                value: $value,
                in: 0...1,
                label: hasLabel ? "Volume" : nil,
                leading: leading.decoration(icon: "speaker.fill", text: "0"),
                trailing: trailing.decoration(icon: "speaker.wave.3.fill", text: "100")
            )
            .imCard()
        } controls: {
            Toggle("Label", isOn: $hasLabel)
                .toggleStyle(.imRow)
            PlaygroundRow("Leading") {
                IMSegmentedControl(
                    selection: $leading,
                    options: End.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Trailing") {
                IMSegmentedControl(
                    selection: $trailing,
                    options: End.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "IMSlider("
            "    value: $volume,"
            "    in: 0...1" + (hasLabel || leading != .none || trailing != .none ? "," : "")
            if hasLabel {
                "    label: \"Volume\"" + (leading != .none || trailing != .none ? "," : "")
            }
            if leading != .none {
                "    leading: \(leading.code(icon: "speaker.fill", text: "0"))" + (trailing != .none ? "," : "")
            }
            if trailing != .none {
                "    trailing: \(trailing.code(icon: "speaker.wave.3.fill", text: "100"))"
            }
            ")"
        }
    }

    enum End: CaseIterable {
        case none, icon, text

        var title: String {
            switch self {
            case .none: "None"
            case .icon: "Icon"
            case .text: "Text"
            }
        }

        func decoration(icon: String, text: String) -> IMSliderDecoration? {
            switch self {
            case .none: nil
            case .icon: .icon(icon)
            case .text: .text(text)
            }
        }

        func code(icon: String, text: String) -> String {
            switch self {
            case .none: ""
            case .icon: ".icon(\(icon.swiftLiteral))"
            case .text: ".text(\(text.swiftLiteral))"
            }
        }
    }
}
