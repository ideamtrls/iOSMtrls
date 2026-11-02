import SwiftUI
import iOSMtrls

struct StepperPage: View {
    static let entry = ComponentEntry(
        id: "stepper",
        category: .inputs,
        title: "Stepper",
        summary: "Flat row stepper for whole numbers",
        systemImage: "plusminus.circle",
        keywords: ["IMStepper", "Stepper", "count", "quantity", "guests", "increment"],
        related: ["slider", "toggle", "menuPicker"]
    ) { StepperPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewStepper()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewStepper()
                .imCard()
        } playground: {
            StepperPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Titled") {
                    FlatStepper()
                } card: {
                    CardStepper()
                }
                ExamplePair("Custom step") {
                    FlatStepByFive()
                } card: {
                    CardStepByFive()
                }
                ExamplePair("Stacked") {
                    FlatSteppers()
                } card: {
                    CardSteppers()
                }
            }

            ExampleGroup("Content") {
                Example("Custom label") {
                    IconLabelStepper()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("label", type: "String", "Leading title, like `SwiftUI.Stepper`. Rendered with the headline treatment."),
        .init("value", type: "Binding<Int>", "The current value. Clamped to `range`."),
        .init("range", type: "ClosedRange<Int>", "The `in:` argument. Lowest and highest allowed value."),
        .init("step", type: "Int", default: "1", "How much each tap adds or subtracts."),
        .init(
            "accessibilityLabel", type: "String?", default: "nil",
            "Names the −/+ control for VoiceOver when the label is a custom view. The string init uses its title."
        ),
        .init(
            "label", type: "@ViewBuilder () -> some View",
            "The generic form replacing the string title with any view, such as a `Label`. Built once in `init`."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Re-tunes the row's spacing for everything below it."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The string form reads “Guests, 2, adjustable”; swipe up or down to change it. The `@ViewBuilder` form names the −/+ control with `accessibilityLabel`; hide the custom label with `.accessibilityHidden(true)` so the row reads once."),
        .dynamicType("The title uses the headline style and wraps; the value readout keeps monospaced digits. At accessibility sizes the minus and plus buttons move under the title, aligned with its leading edge. The row grows with the text."),
        .reduceMotion("No motion. Buttons are the system stepper."),
    ]
}

private struct PreviewStepper: View {
    @State private var guests = 2

    var body: some View {
        IMStepper("Guests", value: $guests, in: 1...12)
    }
}

// example: Titled / Flat
private struct FlatStepper: View {
    @State private var guests = 2

    var body: some View {
        IMStepper("Guests", value: $guests, in: 1...12)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Titled / Card
private struct CardStepper: View {
    @State private var guests = 2

    var body: some View {
        IMStepper("Guests", value: $guests, in: 1...12)
            .imCard()
    }
}
// end example

// example: Custom step / Flat
private struct FlatStepByFive: View {
    @State private var minutes = 15

    var body: some View {
        IMStepper("Reminder (min)", value: $minutes, in: 5...60, step: 5)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Custom step / Card
private struct CardStepByFive: View {
    @State private var minutes = 15

    var body: some View {
        IMStepper("Reminder (min)", value: $minutes, in: 5...60, step: 5)
            .imCard()
    }
}
// end example

// example: Stacked / Flat
private struct FlatSteppers: View {
    @State private var adults = 2
    @State private var children = 0
    @State private var rooms = 1

    var body: some View {
        VStack(spacing: 0) {
            IMStepper("Adults", value: $adults, in: 1...8)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMStepper("Children", value: $children, in: 0...6)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMStepper("Rooms", value: $rooms, in: 1...4)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Stacked / Card
private struct CardSteppers: View {
    @State private var adults = 2
    @State private var children = 0
    @State private var rooms = 1

    var body: some View {
        VStack(spacing: 0) {
            IMStepper("Adults", value: $adults, in: 1...8)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMStepper("Children", value: $children, in: 0...6)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMStepper("Rooms", value: $rooms, in: 1...4)
        }
        .imCard()
    }
}
// end example

// example: Custom label
private struct IconLabelStepper: View {
    @State private var cups = 2

    var body: some View {
        IMStepper(value: $cups, in: 0...10, accessibilityLabel: "Coffee") {
            Label("Coffee", systemImage: "cup.and.saucer")
                .accessibilityHidden(true)
        }
        .imCard()
    }
}
// end example

/// Step and upper bound, live.
private struct StepperPlayground: View {
    @State private var step = Step.one
    @State private var upper = Upper.twelve
    @State private var value = 2

    var body: some View {
        Playground {
            IMStepper("Guests", value: $value, in: 0...upper.rawValue, step: step.rawValue)
                .imCard()
        } controls: {
            PlaygroundRow("Step") {
                IMSegmentedControl(
                    selection: $step,
                    options: Step.allCases.map { .init(label: "\($0.rawValue)", value: $0) }
                )
            }
            PlaygroundRow("Maximum") {
                IMSegmentedControl(
                    selection: $upper,
                    options: Upper.allCases.map { .init(label: "\($0.rawValue)", value: $0) }
                )
            }
        } code: {
            "IMStepper("
            "    \"Guests\","
            "    value: $guests,"
            "    in: 0...\(upper.rawValue)" + (step == .one ? "" : ",")
            if step != .one {
                "    step: \(step.rawValue)"
            }
            ")"
        }
    }

    enum Step: Int, CaseIterable { case one = 1, two = 2, five = 5 }
    enum Upper: Int, CaseIterable { case six = 6, twelve = 12, thirty = 30 }
}
