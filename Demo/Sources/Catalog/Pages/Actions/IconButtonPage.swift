import SwiftUI
import iOSMtrls

struct IconButtonPage: View {
    static let entry = ComponentEntry(
        id: "iconButton",
        category: .actions,
        title: "Icon Button",
        summary: "Bare SF Symbol with a proper tap target",
        systemImage: "play.circle",
        keywords: ["IMIconButton", "IMIconButtonSize", "glyph", "transport", "badge", "active", "muted", "toggle"],
        related: ["cardButton", "buttonStyles", "toolbarButton", "nowPlayingScene"]
    ) { IconButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewControls()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewControls()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .imCard()
        } playground: {
            IconButtonPlayground()
        } examples: {
            ExampleGroup("Sizes") {
                ExamplePair("Large, medium, small") {
                    FlatSizes()
                } card: {
                    CardSizes()
                }
            }

            ExampleGroup("States") {
                ExamplePair("Active, inactive, disabled") {
                    FlatStates()
                } card: {
                    CardStates()
                }
                ExamplePair("Toggled by tapping") {
                    FlatToggled()
                } card: {
                    CardToggled()
                }
            }

            ExampleGroup("Badges") {
                ExamplePair("State marker") {
                    FlatMarker()
                } card: {
                    CardMarker()
                }
                ExamplePair("Notification count") {
                    FlatNotifications()
                } card: {
                    CardNotifications()
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("Transport controls") {
                    FlatTransport()
                } card: {
                    CardTransport()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("systemImage", type: "String", "SF Symbol name for the glyph."),
        .init("size", type: "IMIconButtonSize", default: ".medium", "Tap target and glyph: `.large` (56 / 28 pt), `.medium` (44 / 22 pt), or `.small` (32 / 16 pt)."),
        .init("active", type: "Bool", default: "true", "`true` draws the plain glyph; `false` mutes it to `IMTheme.Icon.muted` as a toggled-off marker without disabling the button."),
        .init("badge", type: "IMBadge.Content?", default: "nil", "A `.dot` or `.count(_:)` anchored to the glyph's top trailing corner."),
        .init("badgeTint", type: "Color", default: "IMTheme.Text.primary", "Badge color. Pass `IMTheme.destructive` for notification counts."),
        .init("accessibilityLabel", type: "String", "What VoiceOver reads. Required, since the button has no visible text."),
        .init("action", type: "() -> Void", "Runs when the button is tapped."),
        .init(".disabled(_:)", type: "Bool", default: "false", "SwiftUI's enabled environment. Greys the glyph to `IMTheme.Icon.disabled` and stops taps."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads `accessibilityLabel` as a button. A badge isn't announced separately, so put the count in the label (“Notifications, 3 unread”). The `active` state isn't announced either; reflect it in the label (“Shuffle off”)."),
        .dynamicType("The glyph is sized in points and doesn't scale with text size, and its badge stays at the default text size. At accessibility sizes, a long press shows the symbol and `accessibilityLabel` in the Large Content Viewer."),
        .touchTarget("Every size takes taps across at least 44 × 44 pt. Small draws a 32 pt frame and extends its hit area invisibly to 44 pt, without changing layout."),
        .reduceMotion("Press feedback is a short opacity fade with no movement, so it's the same with Reduce Motion on."),
    ]
}

// Stand-ins for your own actions.
private func previous() {}
private func play() {}
private func next() {}
private func shuffle() {}
private func repeatOne() {}
private func openNotifications() {}
private func openInbox() {}

private struct PreviewControls: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous", action: previous)
            IMIconButton(systemImage: "play.fill", size: .large, accessibilityLabel: "Play", action: play)
            IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next", action: next)
        }
    }
}

// example: Large, medium, small / Flat
private struct FlatSizes: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "play.fill", size: .large, accessibilityLabel: "Play", action: play)
            IMIconButton(systemImage: "play.fill", size: .medium, accessibilityLabel: "Play", action: play)
            IMIconButton(systemImage: "play.fill", size: .small, accessibilityLabel: "Play", action: play)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Large, medium, small / Card
private struct CardSizes: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "play.fill", size: .large, accessibilityLabel: "Play", action: play)
            IMIconButton(systemImage: "play.fill", size: .medium, accessibilityLabel: "Play", action: play)
            IMIconButton(systemImage: "play.fill", size: .small, accessibilityLabel: "Play", action: play)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Active, inactive, disabled / Flat
private struct FlatStates: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle on", action: shuffle)
            IMIconButton(systemImage: "shuffle", active: false, accessibilityLabel: "Shuffle off", action: shuffle)
            IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle unavailable", action: shuffle)
                .disabled(true)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Active, inactive, disabled / Card
private struct CardStates: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle on", action: shuffle)
            IMIconButton(systemImage: "shuffle", active: false, accessibilityLabel: "Shuffle off", action: shuffle)
            IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle unavailable", action: shuffle)
                .disabled(true)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Toggled by tapping / Flat
private struct FlatToggled: View {
    @State private var isShuffling = true

    var body: some View {
        IMIconButton(
            systemImage: "shuffle",
            active: isShuffling,
            accessibilityLabel: isShuffling ? "Shuffle on" : "Shuffle off"
        ) {
            isShuffling.toggle()
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Toggled by tapping / Card
private struct CardToggled: View {
    @State private var isShuffling = true

    var body: some View {
        IMIconButton(
            systemImage: "shuffle",
            active: isShuffling,
            accessibilityLabel: isShuffling ? "Shuffle on" : "Shuffle off"
        ) {
            isShuffling.toggle()
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: State marker / Flat
private struct FlatMarker: View {
    var body: some View {
        IMIconButton(
            systemImage: "repeat",
            badge: .count(1),
            accessibilityLabel: "Repeat one",
            action: repeatOne
        )
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: State marker / Card
private struct CardMarker: View {
    var body: some View {
        IMIconButton(
            systemImage: "repeat",
            badge: .count(1),
            accessibilityLabel: "Repeat one",
            action: repeatOne
        )
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Notification count / Flat
private struct FlatNotifications: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(
                systemImage: "bell",
                badge: .count(3),
                badgeTint: IMTheme.destructive,
                accessibilityLabel: "Notifications, 3 unread",
                action: openNotifications
            )
            IMIconButton(
                systemImage: "tray",
                badge: .dot,
                badgeTint: IMTheme.destructive,
                accessibilityLabel: "Inbox, new items",
                action: openInbox
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Notification count / Card
private struct CardNotifications: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(
                systemImage: "bell",
                badge: .count(3),
                badgeTint: IMTheme.destructive,
                accessibilityLabel: "Notifications, 3 unread",
                action: openNotifications
            )
            IMIconButton(
                systemImage: "tray",
                badge: .dot,
                badgeTint: IMTheme.destructive,
                accessibilityLabel: "Inbox, new items",
                action: openInbox
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

// example: Transport controls / Flat
private struct FlatTransport: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMIconButton(systemImage: "shuffle", size: .small, active: false, accessibilityLabel: "Shuffle", action: shuffle)
            IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous", action: previous)
            IMIconButton(systemImage: "pause.fill", size: .large, accessibilityLabel: "Pause", action: play)
            IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next", action: next)
            IMIconButton(systemImage: "repeat", size: .small, accessibilityLabel: "Repeat", action: repeatOne)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Transport controls / Card
private struct CardTransport: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMIconButton(systemImage: "shuffle", size: .small, active: false, accessibilityLabel: "Shuffle", action: shuffle)
            IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous", action: previous)
            IMIconButton(systemImage: "pause.fill", size: .large, accessibilityLabel: "Pause", action: play)
            IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next", action: next)
            IMIconButton(systemImage: "repeat", size: .small, accessibilityLabel: "Repeat", action: repeatOne)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
// end example

/// Size, active, disabled, and badge, live.
private struct IconButtonPlayground: View {
    @State private var size = Size.medium
    @State private var isActive = true
    @State private var isDisabled = false
    @State private var badge = Badge.none

    var body: some View {
        Playground {
            IMIconButton(
                systemImage: "bell",
                size: size.value,
                active: isActive,
                badge: badge.content,
                badgeTint: IMTheme.destructive,
                accessibilityLabel: "Notifications",
                action: openNotifications
            )
            .disabled(isDisabled)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity)
            .imCard()
        } controls: {
            PlaygroundRow("Size") {
                IMSegmentedControl(
                    selection: $size,
                    options: Size.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            IMMenuPicker("Badge", selection: $badge, options: Badge.allCases, display: \.title)
            Toggle("Active", isOn: $isActive)
                .toggleStyle(.imRow)
            Toggle("Disabled", isOn: $isDisabled)
                .toggleStyle(.imRow)
        } code: {
            "IMIconButton("
            "    systemImage: \"bell\","
            if size != .medium {
                "    size: .\(size.accessor),"
            }
            if !isActive {
                "    active: false,"
            }
            if let argument = badge.argument {
                "    badge: \(argument),"
                "    badgeTint: IMTheme.destructive,"
            }
            "    accessibilityLabel: \"Notifications\""
            ") {"
            "    // action"
            "}"
            if isDisabled {
                ".disabled(true)"
            }
        }
    }

    enum Size: CaseIterable {
        case large, medium, small

        var title: String {
            switch self {
            case .large: "Large"
            case .medium: "Medium"
            case .small: "Small"
            }
        }

        var accessor: String {
            switch self {
            case .large: "large"
            case .medium: "medium"
            case .small: "small"
            }
        }

        var value: IMIconButtonSize {
            switch self {
            case .large: .large
            case .medium: .medium
            case .small: .small
            }
        }
    }

    enum Badge: CaseIterable {
        case none, dot, count

        var title: String {
            switch self {
            case .none: "None"
            case .dot: "Dot"
            case .count: "Count"
            }
        }

        var content: IMBadge.Content? {
            switch self {
            case .none: nil
            case .dot: .dot
            case .count: .count(3)
            }
        }

        var argument: String? {
            switch self {
            case .none: nil
            case .dot: ".dot"
            case .count: ".count(3)"
            }
        }
    }
}
