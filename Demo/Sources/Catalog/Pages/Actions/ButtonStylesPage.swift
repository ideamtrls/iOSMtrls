import SwiftUI
import iOSMtrls

struct ButtonStylesPage: View {
    static let entry = ComponentEntry(
        id: "buttonStyles",
        category: .actions,
        title: "Button Styles",
        summary: "Primary, secondary, and ghost button styles",
        systemImage: "button.horizontal.top.press",
        keywords: ["imPrimary", "imSecondary", "imGhost", "ButtonStyle", "buttonStyle", "CTA", "destructive", "disabled", "frosted", "glass", "IMSurfaceFill"],
        related: ["iconButton", "cardButton", "formActions", "accountScene", "musicScene"]
    ) { ButtonStylesPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewButtons()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewButtons()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .imCard()
        } playground: {
            ButtonStylesPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Primary") {
                    // example: Primary
                    Button("Save", action: save)
                        .buttonStyle(.imPrimary)
                    // end example
                }
                Example("Secondary") {
                    // example: Secondary
                    Button("Save Draft", action: saveDraft)
                        .buttonStyle(.imSecondary)
                    // end example
                }
                ExamplePair("Ghost") {
                    FlatGhost()
                } card: {
                    CardGhost()
                }
                Example("Frosted") {
                    // example: Frosted
                    ZStack {
                        IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/800"), cornerRadius: IMTheme.Radius.lg)
                        HStack(spacing: IMTheme.Spacing.md) {
                            Button("Play", action: play)
                                .buttonStyle(.imPrimary(fill: .frosted))
                            Button("Shuffle", action: shuffle)
                                .buttonStyle(.imSecondary(fill: .frosted))
                        }
                        .padding(IMTheme.Spacing.lg)
                    }
                    .frame(height: 200)
                    // end example
                }
            }

            ExampleGroup("States") {
                ExamplePair("Disabled") {
                    FlatDisabled()
                } card: {
                    CardDisabled()
                }
                ExamplePair("Destructive") {
                    FlatDestructive()
                } card: {
                    CardDestructive()
                }
                Example("Enabled by a condition") {
                    TermsGate()
                }
            }

            ExampleGroup("Layouts") {
                Example("Side by side") {
                    // example: Side by side
                    HStack(spacing: IMTheme.Spacing.md) {
                        Button("Not Now", action: cancel)
                            .buttonStyle(.imSecondary)
                        Button("Continue", action: save)
                            .buttonStyle(.imPrimary)
                    }
                    // end example
                }
                ExamplePair("Stacked with ghost") {
                    FlatStackedGhost()
                } card: {
                    CardStackedGhost()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".buttonStyle(_:)", type: "some ButtonStyle",
            "Picks the weight: `.imPrimary` (filled, semibold label), `.imSecondary` (filled, regular label), or `.imGhost` (label only). Applies to every `Button` below it."
        ),
        .init(
            "elevation", type: "IMElevation", default: ".low",
            "The shadow of the filled surface card, set with `.imPrimary(elevation:)` or `.imSecondary(elevation:)`. `.none` draws a flat card for a page that carries no shadows; the dark-mode hairline stays."
        ),
        .init(
            "fill", type: "IMSurfaceFill", default: ".solid",
            "The filled surface, set with `.imPrimary(fill:)` or `.imSecondary(fill:)`. `.frosted` is glass for buttons over artwork or photos: a backdrop blur under a half-opacity fill with a light edge, its shadow outside the button only. The press wash shows over either fill."
        ),
        .init(
            "role", type: "ButtonRole?", default: "nil",
            "The `Button`'s own role. `.destructive` switches the label to the destructive tint; other roles look the same as `nil`."
        ),
        .init(
            ".disabled(_:)", type: "Bool", default: "false",
            "SwiftUI's enabled environment. Dims the label to `IMTheme.Icon.disabled` and stops taps; filled styles keep their surface."
        ),
        .init(
            "label", type: "some View",
            "Any `Button` label: text, a `Label`, or a custom view. Filled styles stretch to the available width; ghost hugs its label."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Re-tunes spacing, corner radius, press fade, and the destructive tint for everything below it."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the label as a button and adds “dimmed” when disabled. The destructive role isn't announced, so make the label say what it destroys (“Delete Project”)."),
        .dynamicType("Labels use the body style and scale with text size. Filled buttons keep 22 pt above and below their label and grow with it; long labels wrap."),
        .touchTarget("Filled buttons are row height. Ghost buttons draw about 38 pt tall at the default size and take taps across at least 44 pt, without changing layout."),
        .reduceMotion("Press feedback is a short opacity fade with no movement, so it's the same with Reduce Motion on."),
        .contrast("A frosted button takes its contrast from what's behind it, so check its label over the real artwork."),
    ]
}

// Stand-ins for your own actions.
private func save() {}
private func saveDraft() {}
private func cancel() {}
private func delete() {}
private func play() {}
private func shuffle() {}

private struct PreviewButtons: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Button("Continue", action: save)
                .buttonStyle(.imPrimary)
            Button("Save Draft", action: saveDraft)
                .buttonStyle(.imSecondary)
            Button("Cancel", action: cancel)
                .buttonStyle(.imGhost)
        }
    }
}

// example: Ghost / Flat
private struct FlatGhost: View {
    var body: some View {
        Button("Cancel", action: cancel)
            .buttonStyle(.imGhost)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Ghost / Card
private struct CardGhost: View {
    var body: some View {
        Button("Cancel", action: cancel)
            .buttonStyle(.imGhost)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Disabled / Flat
private struct FlatDisabled: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Button("Save", action: save)
                .buttonStyle(.imPrimary)
            Button("Save Draft", action: saveDraft)
                .buttonStyle(.imSecondary)
            Button("Cancel", action: cancel)
                .buttonStyle(.imGhost)
        }
        .disabled(true)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Disabled / Card
private struct CardDisabled: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Button("Save", action: save)
                .buttonStyle(.imPrimary)
            Button("Save Draft", action: saveDraft)
                .buttonStyle(.imSecondary)
            Button("Cancel", action: cancel)
                .buttonStyle(.imGhost)
        }
        .disabled(true)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Destructive / Flat
private struct FlatDestructive: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Button("Delete Project", role: .destructive, action: delete)
                .buttonStyle(.imPrimary)
            Button("Remove", role: .destructive, action: delete)
                .buttonStyle(.imGhost)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Destructive / Card
private struct CardDestructive: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Button("Delete Project", role: .destructive, action: delete)
                .buttonStyle(.imPrimary)
            Button("Remove", role: .destructive, action: delete)
                .buttonStyle(.imGhost)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Stacked with ghost / Flat
private struct FlatStackedGhost: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.sm) {
            Button("Create Account", action: save)
                .buttonStyle(.imPrimary)
            Button("I Already Have an Account", action: cancel)
                .buttonStyle(.imGhost)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Stacked with ghost / Card
private struct CardStackedGhost: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.sm) {
            Button("Create Account", action: save)
                .buttonStyle(.imPrimary)
            Button("I Already Have an Account", action: cancel)
                .buttonStyle(.imGhost)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Enabled by a condition
private struct TermsGate: View {
    @State private var hasAgreed = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Toggle("I agree to the terms", isOn: $hasAgreed)
                .toggleStyle(.imRow)
                .imCard()
            Button("Continue", action: save)
                .buttonStyle(.imPrimary)
                .disabled(!hasAgreed)
        }
    }
}
// end example

/// Style, role, disabled, and label, live.
private struct ButtonStylesPlayground: View {
    @State private var style = Style.primary
    @State private var role = Role.noRole
    @State private var isDisabled = false
    @State private var label = "Continue"

    var body: some View {
        Playground {
            styled(Button(label, role: role.buttonRole, action: save))
                .disabled(isDisabled)
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .imCard()
        } controls: {
            PlaygroundRow("Style") {
                IMSegmentedControl(
                    selection: $style,
                    options: Style.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            IMMenuPicker("Role", selection: $role, options: Role.allCases, display: \.title)
            Toggle("Disabled", isOn: $isDisabled)
                .toggleStyle(.imRow)
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Label")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $label, placeholder: "Button label", autocapitalization: .words)
            }
        } code: {
            "Button(\(label.swiftLiteral)\(role.argument)) {"
            "    // action"
            "}"
            ".buttonStyle(.\(style.accessor))"
            if isDisabled {
                ".disabled(true)"
            }
        }
    }

    @ViewBuilder
    private func styled(_ button: Button<Text>) -> some View {
        switch style {
        case .primary: button.buttonStyle(.imPrimary)
        case .secondary: button.buttonStyle(.imSecondary)
        case .ghost: button.buttonStyle(.imGhost)
        }
    }

    enum Style: CaseIterable {
        case primary, secondary, ghost

        var title: String {
            switch self {
            case .primary: "Primary"
            case .secondary: "Secondary"
            case .ghost: "Ghost"
            }
        }

        var accessor: String {
            switch self {
            case .primary: "imPrimary"
            case .secondary: "imSecondary"
            case .ghost: "imGhost"
            }
        }
    }

    enum Role: CaseIterable {
        case noRole, cancel, destructive

        var title: String {
            switch self {
            case .noRole: "None"
            case .cancel: "Cancel"
            case .destructive: "Destructive"
            }
        }

        var buttonRole: ButtonRole? {
            switch self {
            case .noRole: nil
            case .cancel: .cancel
            case .destructive: .destructive
            }
        }

        /// The `role:` argument as it appears in code.
        var argument: String {
            switch self {
            case .noRole: ""
            case .cancel: ", role: .cancel"
            case .destructive: ", role: .destructive"
            }
        }
    }
}
