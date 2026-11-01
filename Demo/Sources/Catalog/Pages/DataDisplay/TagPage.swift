import SwiftUI
import iOSMtrls

struct TagPage: View {
    static let entry = ComponentEntry(
        id: "tag",
        category: .dataDisplay,
        title: "Tag",
        summary: "Capsule pill for status and category",
        systemImage: "tag",
        keywords: ["IMTag", "IMTagTint", "IMFlowLayout", "pill", "status", "label", "chip", "semantic", "wrap", "flow layout"],
        related: ["badge", "chipGroup", "banner", "listRow"]
    ) { TagPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewTags()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewTags()
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
        } playground: {
            TagPlayground()
        } examples: {
            ExampleGroup("Variants") {
                ExamplePair("Tints") {
                    // example: Tints / Flat
                    let tags = Group {
                        IMTag("Draft")
                        IMTag("In Review", tint: .info)
                        IMTag("Live", tint: .success)
                        IMTag("Delayed", tint: .warning)
                        IMTag("Failed", tint: .destructive)
                    }
                    // One row while it fits; a column at large text sizes.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: IMTheme.Spacing.sm) { tags }
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) { tags }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Tints / Card
                    let tags = Group {
                        IMTag("Draft")
                        IMTag("In Review", tint: .info)
                        IMTag("Live", tint: .success)
                        IMTag("Delayed", tint: .warning)
                        IMTag("Failed", tint: .destructive)
                    }
                    // One row while it fits; a column at large text sizes.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: IMTheme.Spacing.sm) { tags }
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) { tags }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("With an icon") {
                    // example: With an icon / Flat
                    let planning = Group {
                        IMTag("Draft", systemImage: "pencil")
                        IMTag("In Review", systemImage: "eye", tint: .info)
                        IMTag("Live", systemImage: "checkmark", tint: .success)
                    }
                    let trouble = Group {
                        IMTag("Delayed", systemImage: "clock", tint: .warning)
                        IMTag("Failed", systemImage: "xmark", tint: .destructive)
                    }
                    // Two rows while they fit; a column at large text sizes.
                    ViewThatFits(in: .horizontal) {
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                            HStack(spacing: IMTheme.Spacing.sm) { planning }
                            HStack(spacing: IMTheme.Spacing.sm) { trouble }
                        }
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                            planning
                            trouble
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: With an icon / Card
                    let planning = Group {
                        IMTag("Draft", systemImage: "pencil")
                        IMTag("In Review", systemImage: "eye", tint: .info)
                        IMTag("Live", systemImage: "checkmark", tint: .success)
                    }
                    let trouble = Group {
                        IMTag("Delayed", systemImage: "clock", tint: .warning)
                        IMTag("Failed", systemImage: "xmark", tint: .destructive)
                    }
                    // Two rows while they fit; a column at large text sizes.
                    ViewThatFits(in: .horizontal) {
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                            HStack(spacing: IMTheme.Spacing.sm) { planning }
                            HStack(spacing: IMTheme.Spacing.sm) { trouble }
                        }
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                            planning
                            trouble
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Custom label") {
                    // example: Custom label / Flat
                    IMTag(tint: .info) {
                        Text("v2.4.1")
                            .monospaced()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Custom label / Card
                    IMTag(tint: .info) {
                        Text("v2.4.1")
                            .monospaced()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("Beside a title") {
                    // example: Beside a title / Flat
                    let title = Text("Spring Launch").font(.headline)
                    let tag = IMTag("Active", systemImage: "checkmark.circle.fill", tint: .success)
                    // Side by side while they fit; stacked at large text sizes.
                    ViewThatFits(in: .horizontal) {
                        HStack {
                            title
                            Spacer()
                            tag
                        }
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                            title
                            tag
                        }
                    }
                    .imRowPadding()
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Beside a title / Card
                    let title = Text("Spring Launch").font(.headline)
                    let tag = IMTag("Active", systemImage: "checkmark.circle.fill", tint: .success)
                    // Side by side while they fit; stacked at large text sizes.
                    ViewThatFits(in: .horizontal) {
                        HStack {
                            title
                            Spacer()
                            tag
                        }
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                            title
                            tag
                        }
                    }
                    .imRowPadding()
                    .imCard()
                    // end example
                }
                ExamplePair("Wrapping") {
                    // example: Wrapping / Flat
                    let topics = ["Science", "History", "Books", "Design", "Travel", "Food", "Technology"]
                    // A new line whenever the next tag doesn't fit.
                    IMFlowLayout {
                        ForEach(topics, id: \.self) { topic in
                            IMTag(topic)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Wrapping / Card
                    let topics = ["Science", "History", "Books", "Design", "Travel", "Food", "Technology"]
                    // A new line whenever the next tag doesn't fit.
                    IMFlowLayout {
                        ForEach(topics, id: \.self) { topic in
                            IMTag(topic)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "text", type: "String",
            "String-convenience form: the label, in caption semibold."
        ),
        .init(
            "systemImage", type: "String?", default: "nil",
            "String-convenience form: an SF Symbol shown before the text."
        ),
        .init(
            "tint", type: "IMTagTint", default: ".neutral",
            "`.neutral`, `.info`, `.success`, `.warning`, or `.destructive`. Charged tints use the same colors as a banner of that role."
        ),
        .init(
            "label", type: "() -> some View",
            "Trailing builder form: any label view inside the capsule. Replaces `text` and `systemImage`."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Re-tunes the capsule padding and the semantic colors for everything below it."
        ),
        .init(
            "IMFlowLayout(spacing:lineSpacing:)", type: "Layout",
            "Wraps a run of tags to the width it's given: `spacing` between neighbors (default `IMTheme.Spacing.sm`), `lineSpacing` between lines (default: `spacing`)."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the label text, preceded by the symbol's own description when one is set. A tag is not interactive. Color alone carries the tint, so make the text say the status (“Blocked”, not just red)."),
        .dynamicType("Text uses the caption style and scales with text size; padding stays fixed, so the capsule grows with its label. The pill stays on one line and never wraps, so a row of tags should wrap itself: `IMFlowLayout` starts a new line when the next tag doesn't fit, and the other examples switch to a column with `ViewThatFits`."),
        .contrast("Charged tints draw the role color as text over a faint wash of the same color. Neutral uses primary text on the neutral fill."),
        .reduceMotion("No motion."),
    ]
}

private struct PreviewTags: View {
    var body: some View {
        let tags = Group {
            IMTag("Draft")
            IMTag("Active", systemImage: "checkmark.circle.fill", tint: .success)
            IMTag("Blocked", systemImage: "xmark.octagon.fill", tint: .destructive)
        }
        // Tags never wrap, so the row does: a column at large text sizes.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: IMTheme.Spacing.sm) { tags }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) { tags }
        }
    }
}

/// Tint, icon, and label, live.
private struct TagPlayground: View {
    @State private var tint = Tint.success
    @State private var showsIcon = true
    @State private var text = "Active"

    var body: some View {
        Playground {
            IMTag(text, systemImage: showsIcon ? "checkmark.circle.fill" : nil, tint: tint.value)
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
        } controls: {
            IMMenuPicker("Tint", selection: $tint, options: Tint.allCases, display: \.title)
            Toggle("Icon", isOn: $showsIcon)
                .toggleStyle(.imRow)
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Text")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $text, placeholder: "Tag text", autocapitalization: .words)
            }
        } code: {
            codeText
        }
    }

    private var codeText: String {
        var args = [text.swiftLiteral]
        if showsIcon { args.append("systemImage: \"checkmark.circle.fill\"") }
        if let argument = tint.argument { args.append(argument) }
        return "IMTag(" + args.joined(separator: ", ") + ")"
    }

    enum Tint: CaseIterable {
        case neutral, info, success, warning, destructive

        var title: String {
            switch self {
            case .neutral: "Neutral"
            case .info: "Info"
            case .success: "Success"
            case .warning: "Warning"
            case .destructive: "Destructive"
            }
        }

        var value: IMTagTint {
            switch self {
            case .neutral: .neutral
            case .info: .info
            case .success: .success
            case .warning: .warning
            case .destructive: .destructive
            }
        }

        /// `nil` at the default (`.neutral`).
        var argument: String? {
            switch self {
            case .neutral: nil
            case .info: "tint: .info"
            case .success: "tint: .success"
            case .warning: "tint: .warning"
            case .destructive: "tint: .destructive"
            }
        }
    }
}
