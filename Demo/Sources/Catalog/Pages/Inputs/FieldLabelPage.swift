import SwiftUI
import iOSMtrls

struct FieldLabelPage: View {
    static let entry = ComponentEntry(
        id: "fieldLabel",
        category: .inputs,
        title: "Field Label",
        summary: "Standing label above an unlabeled input",
        systemImage: "tag",
        keywords: ["IMFieldLabel", "label", "form", "callout", "heading", "input inset"]
    ) { FieldLabelPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            PreviewLabel()
        } loaded: {
            EventForm()
        }
    }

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

private struct EventForm: View {
    @State private var title = "Design review"
    @State private var location = ""
    @State private var priority = "normal"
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
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Notes")
                IMTextEditor(text: $notes, placeholder: "Agenda, links, anything to bring")
                    .imCard()
            }
        }
    }
}
