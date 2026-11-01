import SwiftUI
import iOSMtrls

struct TextEditorPage: View {
    static let entry = ComponentEntry(
        id: "textEditor",
        category: .inputs,
        title: "Text Editor",
        summary: "Multiline input that grows with its text",
        systemImage: "text.alignleft",
        keywords: ["IMTextEditor", "TextEditor", "multiline", "notes", "compose", "placeholder", "auto-grow"],
        related: ["textField", "fieldLabel", "sheet"]
    ) { TextEditorPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewEditor()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewEditor()
                .imCard()
        } playground: {
            TextEditorPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair {
                    FlatEditor()
                } card: {
                    CardEditor()
                }
            }

            ExampleGroup("Sizes") {
                Example("Taller minimum") {
                    TallEditor()
                }
                Example("Capped height") {
                    CappedEditor()
                }
            }

            ExampleGroup("Composition") {
                Example("With a field label") {
                    LabeledEditor()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("text", type: "Binding<String>", "The text being edited."),
        .init(
            "placeholder", type: "String", default: "\"\"",
            "Hint shown over the first line while the editor is empty. An empty string shows none."
        ),
        .init("minHeight", type: "CGFloat", default: "100", "The shortest the editor gets, in points."),
        .init("maxHeight", type: "CGFloat", default: "240", "The tallest the editor gets. Longer text scrolls inside it."),
        .init(
            "autofocus", type: "Bool", default: "false",
            "`true` focuses the editor and raises the keyboard as it appears, as in a compose sheet."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the current text as a text editor, named by its placeholder whether the editor is empty or filled. The placeholder is drawn over the editor but ignores touches and is hidden from VoiceOver, so it is one element, not two. With no placeholder the editor has no name, so pair it with an `IMFieldLabel`."),
        .dynamicType("Text uses the body style and scales with text size. The editor's height range is in fixed points, so very large text scrolls sooner."),
        .touchTarget("Tapping anywhere in the block, including its padding and the placeholder, focuses the editor."),
        .reduceMotion("No motion."),
    ]
}

private struct PreviewEditor: View {
    @State private var notes = ""

    var body: some View {
        IMTextEditor(text: $notes, placeholder: "Write a note…")
    }
}

// example: Flat
private struct FlatEditor: View {
    @State private var notes = ""

    var body: some View {
        IMTextEditor(text: $notes, placeholder: "Write a note…")
            .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Card
private struct CardEditor: View {
    @State private var notes = ""

    var body: some View {
        IMTextEditor(text: $notes, placeholder: "Write a note…")
            .imCard()
    }
}
// end example

// example: Taller minimum
private struct TallEditor: View {
    @State private var message = ""

    var body: some View {
        IMTextEditor(text: $message, placeholder: "Your message", minHeight: 180)
            .imCard()
    }
}
// end example

// example: Capped height
private struct CappedEditor: View {
    @State private var summary = """
    Shipped the new onboarding flow, fixed the keyboard avoidance bug on small phones, \
    and reviewed three pull requests. Next week: accessibility pass on the settings screens, \
    then start on the sharing sheet. Blocked on final copy for the empty states.
    """

    var body: some View {
        IMTextEditor(text: $summary, placeholder: "Summary", minHeight: 60, maxHeight: 120)
            .imCard()
    }
}
// end example

// example: With a field label
private struct LabeledEditor: View {
    @State private var notes = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel("Notes")
            IMTextEditor(text: $notes, placeholder: "Anything the team should know")
                .imCard()
        }
    }
}
// end example

/// Placeholder and height range, live.
private struct TextEditorPlayground: View {
    @State private var text = ""
    @State private var placeholder = "Write a note…"
    @State private var minHeight = MinHeight.standard
    @State private var maxHeight = MaxHeight.standard

    var body: some View {
        Playground {
            IMTextEditor(
                text: $text,
                placeholder: placeholder,
                minHeight: minHeight.rawValue,
                maxHeight: max(maxHeight.rawValue, minHeight.rawValue)
            )
            .imCard()
        } controls: {
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Placeholder")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $placeholder, placeholder: "Placeholder text")
            }
            PlaygroundRow("Min height") {
                IMSegmentedControl(
                    selection: $minHeight,
                    options: MinHeight.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Max height") {
                IMSegmentedControl(
                    selection: $maxHeight,
                    options: MaxHeight.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "IMTextEditor("
            for argument in arguments {
                "    \(argument)"
            }
            ")"
            ".imCard()"
        }
    }

    /// Init arguments in source order, with defaults left out.
    private var arguments: [String] {
        var lines = ["text: $text", "placeholder: \(placeholder.swiftLiteral)"]
        if minHeight != .standard { lines.append("minHeight: \(Int(minHeight.rawValue))") }
        if maxHeight != .standard { lines.append("maxHeight: \(Int(max(maxHeight.rawValue, minHeight.rawValue)))") }
        return lines.enumerated().map { $0.offset < lines.count - 1 ? $0.element + "," : $0.element }
    }

    enum MinHeight: CGFloat, CaseIterable {
        case compact = 60, standard = 100, tall = 180

        var title: String { "\(Int(rawValue))" }
    }

    enum MaxHeight: CGFloat, CaseIterable {
        case short = 140, standard = 240, tall = 360

        var title: String { "\(Int(rawValue))" }
    }
}
