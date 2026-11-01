import SwiftUI
import iOSMtrls

struct ProgressPage: View {
    static let entry = ComponentEntry(
        id: "progress",
        category: .feedback,
        title: "Progress",
        summary: "Spinner and linear bar progress styles",
        systemImage: "progress.indicator",
        keywords: ["imSpinner", "imBar", "IMSpinnerProgressViewStyle", "IMBarProgressViewStyle", "ProgressView", "progressViewStyle", "loading", "determinate", "indeterminate"],
        related: ["loadingOverlay", "skeleton", "emptyState", "accountScene"]
    ) { ProgressPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewProgress()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewProgress()
                .imCard()
        } playground: {
            ProgressPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Spinner") {
                    // example: Spinner
                    ProgressView { Text("Loading messages") }
                        .progressViewStyle(.imSpinner)
                    // end example
                }
                ExamplePair("Compact spinner") {
                    // example: Compact spinner / Flat
                    VStack(spacing: IMTheme.Spacing.md) {
                        Text("Inbox")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        ProgressView { Text("Checking for new mail") }
                            .progressViewStyle(.imSpinner(compact: true))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Compact spinner / Card
                    VStack(spacing: IMTheme.Spacing.md) {
                        Text("Inbox")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        ProgressView { Text("Checking for new mail") }
                            .progressViewStyle(.imSpinner(compact: true))
                    }
                    .frame(maxWidth: .infinity)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Bar") {
                    // example: Bar / Flat
                    ProgressView(value: 0.6) {
                        Text("Uploading photos")
                    } currentValueLabel: {
                        Text("6 of 10")
                    }
                    .progressViewStyle(.imBar)
                    // end example
                } card: {
                    // example: Bar / Card
                    ProgressView(value: 0.6) {
                        Text("Uploading photos")
                    } currentValueLabel: {
                        Text("6 of 10")
                    }
                    .progressViewStyle(.imBar)
                        .imCard()
                    // end example
                }
            }

            ExampleGroup("States") {
                ExamplePair("Empty bar") {
                    // example: Empty bar / Flat
                    ProgressView(value: 0.0) {
                        Text("Starting download")
                    } currentValueLabel: {
                        Text("0%")
                    }
                    .progressViewStyle(.imBar)
                    // end example
                } card: {
                    // example: Empty bar / Card
                    ProgressView(value: 0.0) {
                        Text("Starting download")
                    } currentValueLabel: {
                        Text("0%")
                    }
                    .progressViewStyle(.imBar)
                        .imCard()
                    // end example
                }
                ExamplePair("Complete bar") {
                    // example: Complete bar / Flat
                    ProgressView(value: 1.0) {
                        Text("Backup complete")
                    } currentValueLabel: {
                        Text("100%")
                    }
                    .progressViewStyle(.imBar)
                    // end example
                } card: {
                    // example: Complete bar / Card
                    ProgressView(value: 1.0) {
                        Text("Backup complete")
                    } currentValueLabel: {
                        Text("100%")
                    }
                    .progressViewStyle(.imBar)
                        .imCard()
                    // end example
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("Stacked bars") {
                    // example: Stacked bars / Flat
                    VStack(spacing: 0) {
                        ProgressView(value: 0.82) {
                            Text("Photos")
                        } currentValueLabel: {
                            Text("82%")
                        }
                        IMDivider()
                        ProgressView(value: 0.35) {
                            Text("Videos")
                        } currentValueLabel: {
                            Text("35%")
                        }
                    }
                    .progressViewStyle(.imBar)
                    // end example
                } card: {
                    // example: Stacked bars / Card
                    VStack(spacing: 0) {
                        ProgressView(value: 0.82) {
                            Text("Photos")
                        } currentValueLabel: {
                            Text("82%")
                        }
                        IMDivider()
                        ProgressView(value: 0.35) {
                            Text("Videos")
                        } currentValueLabel: {
                            Text("35%")
                        }
                    }
                    .progressViewStyle(.imBar)
                        .imCard()
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".progressViewStyle(.imSpinner)", type: "IMSpinnerProgressViewStyle",
            "Centered circular spinner with the label's caption below, framed in an `.imCard()`. Use it for a full-screen or page-level loading state."
        ),
        .init(
            "compact", type: "Bool", default: "false",
            "`.imSpinner(compact: true)` drops the card so the spinner sits inside a container you already have."
        ),
        .init(
            ".progressViewStyle(.imBar)", type: "IMBarProgressViewStyle",
            "Linear determinate bar with a 6 pt track. The label is the title, the current value label trails it, and the row fills a `Surface.primary` background."
        ),
        .init(
            "value", type: "Double?", default: "nil",
            "The `ProgressView`'s own fraction completed, from 0 to 1. The bar fills to it; the spinner ignores it."
        ),
        .init(
            "label", type: "some View",
            "The `ProgressView`'s label: the spinner's caption, or the bar's title."
        ),
        .init(
            "currentValueLabel", type: "some View",
            "The bar's trailing readout, such as “60%”. The spinner doesn't show it."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Both styles are built on the system `ProgressView`, which supplies its progress semantics. The label and the bar's trailing value text are ordinary text, so keep the label meaningful on its own (“Uploading photos”, not “Progress”)."),
        .dynamicType("Labels scale with text size: the spinner caption uses the caption style, the bar title headline and its readout subheadline. The 6 pt bar track keeps its height."),
        .reduceMotion("The spinner is the system activity indicator and follows system behavior. The bar has no animation of its own; it only moves when your value changes."),
    ]
}

private struct PreviewProgress: View {
    var body: some View {
        VStack(spacing: 0) {
            ProgressView { Text("Checking for new mail") }
                .progressViewStyle(.imSpinner(compact: true))
                .frame(maxWidth: .infinity)
                .padding(.imBlock)
            ProgressView(value: 0.6) {
                Text("Uploading")
            } currentValueLabel: {
                Text("60%")
            }
            .progressViewStyle(.imBar)
        }
    }
}

/// Style, label, and bar value, live.
private struct ProgressPlayground: View {
    @State private var style = Style.spinner
    @State private var label = "Loading"
    @State private var value = 0.6

    var body: some View {
        Playground {
            switch style {
            case .spinner:
                ProgressView { Text(label) }
                    .progressViewStyle(.imSpinner)
            case .compact:
                ProgressView { Text(label) }
                    .progressViewStyle(.imSpinner(compact: true))
                    .frame(maxWidth: .infinity)
                    .imCard(padding: .imBlock)
            case .bar:
                ProgressView(value: value) {
                    Text(label)
                } currentValueLabel: {
                    Text(percent)
                }
                .progressViewStyle(.imBar)
                .imCard()
            }
        } controls: {
            PlaygroundRow("Style") {
                IMSegmentedControl(
                    selection: $style,
                    options: Style.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Label")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $label, placeholder: "Label", autocapitalization: .sentences)
            }
            if style == .bar {
                IMSlider(value: $value, in: 0...1, label: "Value")
            }
        } code: {
            switch style {
            case .spinner:
                "ProgressView { Text(\(label.swiftLiteral)) }"
                "    .progressViewStyle(.imSpinner)"
            case .compact:
                "ProgressView { Text(\(label.swiftLiteral)) }"
                "    .progressViewStyle(.imSpinner(compact: true))"
            case .bar:
                "ProgressView(value: \(String(format: "%.2f", value))) {"
                "    Text(\(label.swiftLiteral))"
                "} currentValueLabel: {"
                "    Text(\(percent.swiftLiteral))"
                "}"
                ".progressViewStyle(.imBar)"
            }
        }
    }

    private var percent: String { "\(Int((value * 100).rounded()))%" }

    enum Style: CaseIterable {
        case spinner, compact, bar

        var title: String {
            switch self {
            case .spinner: "Spinner"
            case .compact: "Compact"
            case .bar: "Bar"
            }
        }
    }
}
