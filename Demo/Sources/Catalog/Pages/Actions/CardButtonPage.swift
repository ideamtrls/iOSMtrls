import SwiftUI
import iOSMtrls

struct CardButtonPage: View {
    static let entry = ComponentEntry(
        id: "cardButton",
        category: .actions,
        title: "Card Button",
        summary: "Quiet icon and count for card action rows",
        systemImage: "heart",
        keywords: ["IMCardButton", "like", "reply", "repost", "count", "social", "active", "activeTint", "feed"],
        related: ["cardActionRow", "iconButton", "card", "socialScene"]
    ) { CardButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewActions()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewActions()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard()
        } playground: {
            CardButtonPlayground()
        } examples: {
            ExampleGroup("Variants") {
                ExamplePair("Icon with count") {
                    FlatCount()
                } card: {
                    CardCount()
                }
                ExamplePair("Icon only") {
                    FlatIconOnly()
                } card: {
                    CardIconOnly()
                }
                ExamplePair("Custom label") {
                    FlatCustom()
                } card: {
                    CardCustom()
                }
            }

            ExampleGroup("States") {
                ExamplePair("Active") {
                    FlatActive()
                } card: {
                    CardActive()
                }
                ExamplePair("Toggled by tapping") {
                    FlatToggled()
                } card: {
                    CardToggled()
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("Row of actions") {
                    FlatRow()
                } card: {
                    CardRow()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("systemImage", type: "String", "SF Symbol name. String convenience init only."),
        .init("label", type: "String?", default: "nil", "Trailing text, usually a count, set in monospaced digits. String convenience init only."),
        .init("active", type: "Bool", default: "false", "`true` colors the icon and count with `activeTint` to mark a toggled-on action like a like or repost."),
        .init("activeTint", type: "Color", default: "IMTheme.Semantic.info", "Color used when `active` is `true`. Pass `IMTheme.destructive` for a filled heart."),
        .init("accessibilityLabel", type: "String", "What VoiceOver reads. Required."),
        .init("action", type: "() -> Void", "Runs when the button is tapped."),
        .init("label", type: "@ViewBuilder () -> some View", "Custom content in place of `systemImage` and `label`. Caption font, muted or active color, and press dimming still apply."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads `accessibilityLabel` as a button and ignores the visible count, so fold the count in when it matters (“Like, 48”). The `active` state isn't announced; reflect it in the label (“Liked”)."),
        .dynamicType("The icon and count use the caption style and scale with text size up to `.xxxLarge`, the largest non-accessibility size, then stop, always on one line at their ideal width, so a count never wraps or clips. At accessibility sizes, a long press shows the symbol and count (or `accessibilityLabel`, when icon-only) in the Large Content Viewer; a custom label shows its own content."),
        .touchTarget("The button draws only as large as its icon and count (an icon-only “•••” is about 13 × 3 pt) but takes taps across at least 44 × 44 pt centered on it, without changing layout."),
        .reduceMotion("Press feedback is a short opacity fade with no movement, so it's the same with Reduce Motion on."),
    ]
}

// Stand-ins for your own actions.
private func reply() {}
private func repost() {}
private func like() {}
private func share() {}
private func more() {}

private struct PreviewActions: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
            IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like", action: like)
            IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
        }
    }
}

// example: Icon with count / Flat
private struct FlatCount: View {
    var body: some View {
        IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Icon with count / Card
private struct CardCount: View {
    var body: some View {
        IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard()
    }
}
// end example

// example: Icon only / Flat
private struct FlatIconOnly: View {
    var body: some View {
        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Icon only / Card
private struct CardIconOnly: View {
    var body: some View {
        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard()
    }
}
// end example

// example: Custom label / Flat
private struct FlatCustom: View {
    var body: some View {
        IMCardButton(accessibilityLabel: "Comments, 1.2 thousand", action: reply) {
            Image(systemName: "bubble.left.and.bubble.right")
            Text("1.2K")
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Custom label / Card
private struct CardCustom: View {
    var body: some View {
        IMCardButton(accessibilityLabel: "Comments, 1.2 thousand", action: reply) {
            Image(systemName: "bubble.left.and.bubble.right")
            Text("1.2K")
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard()
    }
}
// end example

// example: Active / Flat
private struct FlatActive: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            IMCardButton(
                systemImage: "arrow.2.squarepath",
                label: "4",
                active: true,
                accessibilityLabel: "Reposted",
                action: repost
            )
            IMCardButton(
                systemImage: "heart.fill",
                label: "49",
                active: true,
                activeTint: IMTheme.destructive,
                accessibilityLabel: "Liked",
                action: like
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Active / Card
private struct CardActive: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            IMCardButton(
                systemImage: "arrow.2.squarepath",
                label: "4",
                active: true,
                accessibilityLabel: "Reposted",
                action: repost
            )
            IMCardButton(
                systemImage: "heart.fill",
                label: "49",
                active: true,
                activeTint: IMTheme.destructive,
                accessibilityLabel: "Liked",
                action: like
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard()
    }
}
// end example

// example: Toggled by tapping / Flat
private struct FlatToggled: View {
    @State private var isLiked = false
    @State private var likeCount = 48

    var body: some View {
        IMCardButton(
            systemImage: isLiked ? "heart.fill" : "heart",
            label: "\(likeCount)",
            active: isLiked,
            activeTint: IMTheme.destructive,
            accessibilityLabel: isLiked ? "Liked" : "Like"
        ) {
            isLiked.toggle()
            likeCount += isLiked ? 1 : -1
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Toggled by tapping / Card
private struct CardToggled: View {
    @State private var isLiked = false
    @State private var likeCount = 48

    var body: some View {
        IMCardButton(
            systemImage: isLiked ? "heart.fill" : "heart",
            label: "\(likeCount)",
            active: isLiked,
            activeTint: IMTheme.destructive,
            accessibilityLabel: isLiked ? "Liked" : "Like"
        ) {
            isLiked.toggle()
            likeCount += isLiked ? 1 : -1
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard()
    }
}
// end example

// example: Row of actions / Flat
private struct FlatRow: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
            IMCardButton(systemImage: "arrow.2.squarepath", label: "3", accessibilityLabel: "Repost", action: repost)
            IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like", action: like)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Row of actions / Card
private struct CardRow: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
            IMCardButton(systemImage: "arrow.2.squarepath", label: "3", accessibilityLabel: "Repost", action: repost)
            IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like", action: like)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard()
    }
}
// end example

/// Count, active, and tint, live.
private struct CardButtonPlayground: View {
    @State private var showsCount = true
    @State private var isActive = false
    @State private var tint = Tint.info

    var body: some View {
        Playground {
            IMCardButton(
                systemImage: "heart.fill",
                label: showsCount ? "48" : nil,
                active: isActive,
                activeTint: tint.color,
                accessibilityLabel: "Like",
                action: like
            )
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard()
        } controls: {
            Toggle("Count", isOn: $showsCount)
                .toggleStyle(.imRow)
            Toggle("Active", isOn: $isActive)
                .toggleStyle(.imRow)
            PlaygroundRow("Active tint") {
                IMSegmentedControl(
                    selection: $tint,
                    options: Tint.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "IMCardButton("
            "    systemImage: \"heart.fill\","
            if showsCount {
                "    label: \"48\","
            }
            if isActive {
                "    active: true,"
                if tint != .info {
                    "    activeTint: \(tint.accessor),"
                }
            }
            "    accessibilityLabel: \"Like\""
            ") {"
            "    // action"
            "}"
        }
    }

    enum Tint: CaseIterable {
        case info, destructive

        var title: String {
            switch self {
            case .info: "Info"
            case .destructive: "Destructive"
            }
        }

        var color: Color {
            switch self {
            case .info: IMTheme.Semantic.info
            case .destructive: IMTheme.destructive
            }
        }

        var accessor: String {
            switch self {
            case .info: "IMTheme.Semantic.info"
            case .destructive: "IMTheme.destructive"
            }
        }
    }
}
