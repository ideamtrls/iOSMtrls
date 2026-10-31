import SwiftUI
import iOSMtrls

struct ToolbarButtonPage: View {
    static let entry = ComponentEntry(
        id: "toolbarButton",
        category: .navigation,
        title: "Toolbar Button",
        summary: "Round surface chip for toolbar actions",
        systemImage: "circle.circle",
        keywords: ["IMToolbarButton", "IMToolbarButtonSize", "chip", "regular", "prominent", "icon", "play", "transport"],
        related: ["toolbar", "iconButton", "panel", "nowPlayingScene"]
    ) { ToolbarButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
        } playground: {
            ToolbarButtonPlayground()
        } examples: {
            ExampleGroup("Sizes") {
                Example("Prominent") {
                    // example: Prominent
                    IMToolbarButton(
                        systemImage: "play.fill",
                        size: .prominent,
                        accessibilityLabel: "Play",
                        action: play
                    )
                    // end example
                }
                Example("Regular") {
                    // example: Regular
                    IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
                    // end example
                }
            }

            ExampleGroup("States") {
                Example("Destructive") {
                    // example: Destructive
                    IMToolbarButton(
                        systemImage: "trash",
                        role: .destructive,
                        accessibilityLabel: "Delete",
                        action: delete
                    )
                    // end example
                }
                Example("Disabled") {
                    // example: Disabled
                    IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose unavailable", action: compose)
                        .disabled(true)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("In a toolbar", layout: .fullBleed) {
                    // example: In a toolbar
                    IMToolbar(title: "Photos") {
                        IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: goBack)
                    } trailing: {
                        IMToolbarButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: compose)
                    }
                    .background(IMTheme.Surface.primary)
                    // end example
                }
                Example("Media transport") {
                    // example: Media transport
                    HStack(spacing: IMTheme.Spacing.lg) {
                        IMToolbarButton(systemImage: "backward.fill", accessibilityLabel: "Previous", action: goBack)
                        IMToolbarButton(systemImage: "play.fill", size: .prominent, accessibilityLabel: "Play", action: play)
                        IMToolbarButton(systemImage: "forward.fill", accessibilityLabel: "Next", action: play)
                    }
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("systemImage", type: "String", "SF Symbol name for the glyph."),
        .init(
            "size", type: "IMToolbarButtonSize", default: ".regular",
            "`.regular` is a 36 pt chip with an 18 pt glyph; `.prominent` is a 60 pt circle with a 30 pt glyph for a hero action."
        ),
        .init(
            "role", type: "ButtonRole?", default: "nil",
            "`.destructive` tints the glyph with the destructive color; other roles look the same as `nil`."
        ),
        .init(
            "accessibilityLabel", type: "String",
            "Required. The chip shows only a glyph, so this is what VoiceOver reads."
        ),
        .init("action", type: "() -> Void", "Runs on tap. Unlabeled trailing closure."),
        .init(
            ".disabled(_:)", type: "Bool", default: "false",
            "SwiftUI's enabled environment. Greys the glyph to `IMTheme.Icon.disabled` and stops taps; the chip keeps its surface."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Supplies the destructive color the glyph uses."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads `accessibilityLabel` as a button, and adds “dimmed” when disabled. There is no fallback to the symbol name, so the label is required."),
        .dynamicType("The chip is a fixed 36 or 60 pt and doesn't scale with text size. At accessibility sizes, a long press shows the symbol and `accessibilityLabel` in the Large Content Viewer."),
        .touchTarget("Both sizes take taps across at least 44 × 44 pt. The 36 pt `.regular` chip extends its hit area invisibly past the circle, without changing layout."),
        .reduceMotion("No motion."),
    ]
}

// Stand-ins for your own actions.
private func compose() {}
private func play() {}
private func delete() {}
private func goBack() {}

/// Size, role, and disabled state, live.
private struct ToolbarButtonPlayground: View {
    @State private var size = Size.regular
    @State private var role = Role.noRole
    @State private var isDisabled = false

    var body: some View {
        Playground {
            IMToolbarButton(
                systemImage: size.symbol,
                size: size.value,
                role: role.buttonRole,
                accessibilityLabel: "Play",
                action: play
            )
            .disabled(isDisabled)
        } controls: {
            PlaygroundRow("Size") {
                IMSegmentedControl(
                    selection: $size,
                    options: Size.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            IMMenuPicker("Role", selection: $role, options: Role.allCases, display: \.title)
            Toggle("Disabled", isOn: $isDisabled)
                .toggleStyle(.imRow)
        } code: {
            "IMToolbarButton("
            "    systemImage: \"\(size.symbol)\","
            if let argument = size.argument {
                "    \(argument),"
            }
            if let argument = role.argument {
                "    \(argument),"
            }
            "    accessibilityLabel: \"Play\""
            ") {"
            "    // action"
            "}"
            if isDisabled {
                ".disabled(true)"
            }
        }
    }

    enum Size: CaseIterable {
        case regular, prominent

        var title: String {
            switch self {
            case .regular: "Regular"
            case .prominent: "Prominent"
            }
        }

        var symbol: String { "play.fill" }

        var value: IMToolbarButtonSize {
            switch self {
            case .regular: .regular
            case .prominent: .prominent
            }
        }

        var argument: String? {
            switch self {
            case .regular: nil
            case .prominent: "size: .prominent"
            }
        }
    }

    enum Role: CaseIterable {
        case noRole, destructive

        var title: String {
            switch self {
            case .noRole: "None"
            case .destructive: "Destructive"
            }
        }

        var buttonRole: ButtonRole? {
            switch self {
            case .noRole: nil
            case .destructive: .destructive
            }
        }

        var argument: String? {
            switch self {
            case .noRole: nil
            case .destructive: "role: .destructive"
            }
        }
    }
}
