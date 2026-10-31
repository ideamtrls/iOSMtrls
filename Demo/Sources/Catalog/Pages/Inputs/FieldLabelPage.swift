import SwiftUI
import iOSMtrls

struct FieldLabelPage: View {
    static let entry = ComponentEntry(
        id: "fieldLabel",
        category: .inputs,
        title: "Field Label",
        summary: "Standing label above an unlabeled input",
        systemImage: "tag",
        keywords: ["IMFieldLabel", "label", "form", "callout", "heading", "input inset"],
        related: ["textField", "textEditor", "segmentedControl", "sectionHeader"]
    ) { FieldLabelPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewLabel()
        } examples: {
            ExampleGroup("Content") {
                Example("Above a text field") {
                    TitleField()
                }
                Example("Above a text editor") {
                    NotesEditor()
                }
                Example("Above a segmented control") {
                    PriorityPicker()
                }
            }

            ExampleGroup("Composition") {
                Example("A form") {
                    EventForm()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "text", type: "String",
            "The label's title, shown as written in section-header type. Pass it unnamed: `IMFieldLabel(\"Title\")`."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "The label's leading padding is `tokens.spacing.lg`, the row recipe's side inset every input uses, so it stays aligned with the first character of an input if you re-tune spacing. Its font is `tokens.typography.sectionHeader`."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the title as plain text, without the heading trait. It isn't linked to the input below it, so keep the two adjacent for VoiceOver's reading order."),
        .dynamicType("Uses the section-header callout type and scales with text size; long titles wrap."),
        .reduceMotion("No motion."),
    ]
}

private struct PreviewLabel: View {
    @State private var title = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel("Title")
            IMTextField(text: $title, placeholder: "Weekly sync")
                .imCard()
        }
    }
}

// example: Above a text field
private struct TitleField: View {
    @State private var title = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel("Title")
            IMTextField(text: $title, placeholder: "Weekly sync")
                .imCard()
        }
    }
}
// end example

// example: Above a text editor
private struct NotesEditor: View {
    @State private var notes = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel("Notes")
            IMTextEditor(text: $notes, placeholder: "Agenda, links, anything to bring")
                .imCard()
        }
    }
}
// end example

// example: Above a segmented control
private struct PriorityPicker: View {
    @State private var priority = "normal"

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMFieldLabel("Priority")
            IMSegmentedControl(
                selection: $priority,
                options: [
                    .init(label: "Low", value: "low"),
                    .init(label: "Normal", value: "normal"),
                    .init(label: "High", value: "high"),
                ]
            )
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
    }
}
// end example

// example: A form
private struct EventForm: View {
    @State private var title = ""
    @State private var location = ""
    @State private var notes = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Title")
                IMTextField(text: $title, placeholder: "Weekly sync", returnKey: .next)
                    .imCard()
            }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Location")
                IMTextField(text: $location, placeholder: "Room 4B or a video link", returnKey: .next)
                    .imCard()
            }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Notes")
                IMTextEditor(text: $notes, placeholder: "Agenda, links, anything to bring")
                    .imCard()
            }
        }
    }
}
// end example
