import SwiftUI
import iOSMtrls

struct TextEditorPage: View {
    static let entry = ComponentEntry(
        id: "textEditor",
        category: .inputs,
        title: "Text Editor",
        summary: "Multiline input that grows with its text",
        systemImage: "text.alignleft",
        keywords: ["IMTextEditor", "TextEditor", "multiline", "notes", "compose", "placeholder", "auto-grow"]
    ) { TextEditorPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewEditor()
                .background(IMTheme.Surface.primary)
        } loaded: {
            WeeklyUpdate()
        }
    }

}

private struct PreviewEditor: View {
    @State private var notes = ""

    var body: some View {
        IMTextEditor(text: $notes, placeholder: "Write a note…")
    }
}

private struct WeeklyUpdate: View {
    @State private var summary = """
    Shipped the new onboarding flow, fixed the keyboard avoidance bug on small phones, \
    and reviewed three pull requests. Next week: accessibility pass on the settings screens, \
    then start on the sharing sheet.
    """
    @State private var blockers = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("This week")
                IMTextEditor(text: $summary, placeholder: "Summary", minHeight: 60, maxHeight: 120)
                    .imCard()
            }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Blockers")
                IMTextEditor(text: $blockers, placeholder: "Anything the team should know")
                    .imCard()
            }
        }
    }
}
