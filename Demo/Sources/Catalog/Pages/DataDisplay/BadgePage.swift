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
            PreviewBadges()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewBadges()
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
        } playground: {
            BadgePlayground()
        } examples: {
            ExampleGroup("Variants") {
                ExamplePair("Dot") {
                    // example: Dot / Flat
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Dot / Card
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Count") {
                    // example: Count / Flat
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 7)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Count / Card
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 7)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Custom tint") {
                    // example: Custom tint / Flat
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 7, tint: IMTheme.Semantic.info)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Custom tint / Card
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 7, tint: IMTheme.Semantic.info)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("States") {
                ExamplePair("Zero is hidden") {
                    // example: Zero is hidden / Flat
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 0)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Zero is hidden / Card
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 0)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Over 99") {
                    // example: Over 99 / Flat
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 250)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Over 99 / Card
                    Image(systemName: "envelope")
                        .font(.title)
                        .imBadge(count: 250)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("On an avatar") {
                    // example: On an avatar / Flat
                    IMAvatar(url: nil, name: "Grace Hopper", size: .lg)
                        .imBadge()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: On an avatar / Card
                    IMAvatar(url: nil, name: "Grace Hopper", size: .lg)
                        .imBadge()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Bound to a live count") {
                    FlatUnreadCounter()
                } card: {
                    CardUnreadCounter()
                }
            }
        }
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
        .dynamicType("A badge is chrome sized to the glyph it marks, so it stays at the default text size while the text around it grows. The count uses the caption2 style in a capsule with a 16 pt minimum that widens with its digits and never truncates, so “99+” always shows in full."),
        .contrast("The number is black on a light tint and white on a dark one (black once the tint's relative luminance passes 0.5), so it reads on any `tint`. A ring in the surface color keeps the badge legible on any host."),
        .reduceMotion("No motion."),
    ]
}

// example: Bound to a live count / Flat
private struct FlatUnreadCounter: View {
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.imBlock)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Bound to a live count / Card
private struct CardUnreadCounter: View {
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: .imBlock)
    }
}
// end example

private struct PreviewBadges: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            bell.imBadge()
            bell.imBadge(count: 5)
            bell.imBadge(count: 128)
        }
    }

    private var bell: some View {
        Image(systemName: "bell")
            .font(.title)
    }
}

/// Dot or count, the count itself, and tint, live.
private struct BadgePlayground: View {
    @State private var kind = Kind.count
    @State private var count = 5
    @State private var usesInfoTint = false

    var body: some View {
        Playground {
            host
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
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
