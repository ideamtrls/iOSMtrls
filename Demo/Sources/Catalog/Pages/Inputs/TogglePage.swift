import SwiftUI
import iOSMtrls

struct TogglePage: View {
    static let entry = ComponentEntry(
        id: "toggle",
        category: .inputs,
        title: "Toggle",
        summary: "Flat settings row with a trailing switch",
        systemImage: "switch.2",
        keywords: ["IMRowToggleStyle", "imRow", "toggleStyle", "Toggle", "switch", "settings", "preference"],
        related: ["datePicker", "stepper", "menuPicker", "accountScene"]
    ) { TogglePage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewToggle()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewToggle()
                .imCard()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Single row") {
                    FlatToggle()
                } card: {
                    CardToggle()
                }
                ExamplePair("Stacked") {
                    FlatToggles()
                } card: {
                    CardToggles()
                }
            }

            ExampleGroup("States") {
                Example("Disabled") {
                    // example: Disabled
                    Toggle("Sync over Cellular", isOn: .constant(true))
                        .toggleStyle(.imRow)
                        .disabled(true)
                        .imCard()
                    // end example
                }
            }

            ExampleGroup("Content") {
                Example("Title and detail") {
                    DetailedToggle()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(".toggleStyle(_:)", type: "IMRowToggleStyle", "Pass `.imRow`. Lays out the label leading and the switch trailing, with 22 pt above and below the switch."),
        .init("titleKey", type: "String", "The `Toggle`'s own title. Shown as a headline; also names the switch for VoiceOver."),
        .init("isOn", type: "Binding<Bool>", "Whether the switch is on."),
        .init(
            "label", type: "@ViewBuilder () -> some View",
            "The `Toggle { }` form, for a multi-line label such as a title with a caption below it."
        ),
        .init(".disabled(_:)", type: "Bool", default: "false", "SwiftUI's enabled environment. Dims the switch and stops taps."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the row's spacing for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("One element: reads the label once, “on” or “off”, and “switch button”; “dimmed” when disabled. The label is passed to the native switch, which speaks it, and the drawn label is hidden from VoiceOver so it isn't read twice."),
        .dynamicType("The label uses the headline style and wraps; the row grows with it, keeping 22 pt above and below."),
        .touchTarget("The system switch keeps its standard size and hit area."),
        .reduceMotion("No motion beyond the system switch's own."),
    ]
}

private struct PreviewToggle: View {
    @State private var isOn = true

    var body: some View {
        Toggle("Notifications", isOn: $isOn)
            .toggleStyle(.imRow)
    }
}

// example: Single row / Flat
private struct FlatToggle: View {
    @State private var isOn = true

    var body: some View {
        Toggle("Airplane Mode", isOn: $isOn)
            .toggleStyle(.imRow)
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Single row / Card
private struct CardToggle: View {
    @State private var isOn = true

    var body: some View {
        Toggle("Airplane Mode", isOn: $isOn)
            .toggleStyle(.imRow)
            .imCard()
    }
}
// end example

// example: Stacked / Flat
private struct FlatToggles: View {
    @State private var push = true
    @State private var email = false
    @State private var sounds = true

    var body: some View {
        VStack(spacing: 0) {
            Toggle("Push Notifications", isOn: $push)
            IMDivider(inset: IMTheme.Spacing.lg)
            Toggle("Email Digest", isOn: $email)
            IMDivider(inset: IMTheme.Spacing.lg)
            Toggle("Sounds", isOn: $sounds)
        }
        .toggleStyle(.imRow)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Stacked / Card
private struct CardToggles: View {
    @State private var push = true
    @State private var email = false
    @State private var sounds = true

    var body: some View {
        VStack(spacing: 0) {
            Toggle("Push Notifications", isOn: $push)
            IMDivider(inset: IMTheme.Spacing.lg)
            Toggle("Email Digest", isOn: $email)
            IMDivider(inset: IMTheme.Spacing.lg)
            Toggle("Sounds", isOn: $sounds)
        }
        .toggleStyle(.imRow)
        .imCard()
    }
}
// end example

// example: Title and detail
private struct DetailedToggle: View {
    @State private var isOn = false

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Low Data Mode")
                    .font(.headline)
                Text("Pause automatic updates and downloads")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        .toggleStyle(.imRow)
        .imCard()
    }
}
// end example
