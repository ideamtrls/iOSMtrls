import SwiftUI
import iOSMtrls

struct BadgePage: View {
    static let entry = ComponentEntry(
        id: "badge",
        category: .dataDisplay,
        title: "Badge",
        summary: "Notification dot or count on a corner",
        systemImage: "bell.badge",
        keywords: ["imBadge", "IMBadge", "notification", "unread", "count", "dot", "pip"],
        related: ["tag", "avatar", "tabs", "socialScene"]
    ) { BadgePage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            HStack(spacing: IMTheme.Spacing.xl) {
                bell.imBadge()
                bell.imBadge(count: 5)
                bell.imBadge(count: 128)
            }
        } playground: {
            BadgePlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Dot") {
                    // example: Dot
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge()
                    // end example
                }
                Example("Count") {
                    // example: Count
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 7)
                    // end example
                }
                Example("Custom tint") {
                    // example: Custom tint
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 7, tint: IMTheme.Semantic.info)
                    // end example
                }
            }

            ExampleGroup("States") {
                Example("Zero is hidden") {
                    // example: Zero is hidden
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 0)
                    // end example
                }
                Example("Over 99") {
                    // example: Over 99
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 250)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("On an avatar") {
                    // example: On an avatar
                    IMAvatar(url: nil, name: "Grace Hopper", size: .lg)
                        .imBadge()
                    // end example
                }
                Example("Bound to a live count") {
                    UnreadCounter()
                }
            }
        }
    }

    private var bell: some View {
        Image(systemName: "bell")
            .font(.title)
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imBadge(tint:)", type: "Color?", default: "nil",
            "Attaches an 8 pt attention dot to the top-trailing corner. `nil` uses the destructive token."
        ),
        .init(
            ".imBadge(count:tint:)", type: "Int, Color?", default: "tint: nil",
            "Attaches a count capsule. Zero or less is hidden and counts over 99 read “99+”, so a live count can be bound without a condition."
        ),
        .init(
            "content", type: "IMBadge.Content",
            "Standalone `IMBadge(content:tint:)` only: `.dot` or `.count(_:)`. Prefer the modifiers, which also position the pip."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("A count badge reads “N notifications”. The dot is hidden from VoiceOver, so tell users about new content some other way, such as the host's label."),
        .dynamicType("The count uses the caption2 style and scales with text size; the capsule has a 16 pt minimum and grows with its digits."),
        .contrast("White text on the destructive color, ringed by the surface color so it stays legible on any host."),
        .reduceMotion("No motion."),
    ]
}

// example: Bound to a live count
private struct UnreadCounter: View {
    @State private var unread = 3

    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            Image(systemName: "tray")
                .font(.title)
                .imBadge(count: unread)
            Button("Mark All Read") { unread = 0 }
                .buttonStyle(.imSecondary)
            Button("New Message") { unread += 1 }
                .buttonStyle(.imSecondary)
        }
    }
}
// end example

/// Dot or count, the count itself, and tint, live.
private struct BadgePlayground: View {
    @State private var kind = Kind.count
    @State private var count = 5
    @State private var usesInfoTint = false

    var body: some View {
        Playground {
            host
        } controls: {
            PlaygroundRow("Kind") {
                IMSegmentedControl(
                    selection: $kind,
                    options: Kind.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            if kind == .count {
                IMStepper("Count", value: $count, in: 0...120)
            }
            Toggle("Info tint", isOn: $usesInfoTint)
                .toggleStyle(.imRow)
        } code: {
            "Image(systemName: \"bell\")"
            "    .imBadge(\(arguments))"
        }
    }

    @ViewBuilder
    private var host: some View {
        let tint: Color? = usesInfoTint ? IMTheme.Semantic.info : nil
        switch kind {
        case .dot:
            Image(systemName: "bell").font(.largeTitle).imBadge(tint: tint)
        case .count:
            Image(systemName: "bell").font(.largeTitle).imBadge(count: count, tint: tint)
        }
    }

    private var arguments: String {
        var args: [String] = []
        if kind == .count { args.append("count: \(count)") }
        if usesInfoTint { args.append("tint: IMTheme.Semantic.info") }
        return args.joined(separator: ", ")
    }

    enum Kind: CaseIterable {
        case dot, count

        var title: String { self == .dot ? "Dot" : "Count" }
    }
}
