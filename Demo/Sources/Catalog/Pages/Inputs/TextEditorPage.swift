import SwiftUI
import iOSMtrls

struct TextEditorPage: View {
    static let entry = ComponentEntry(
        id: "textEditor",
        category: .inputs,
        title: "Text Editor",
        summary: "Multiline input that grows with its text",
        systemImage: "text.alignleft",
        keywords: ["IMTextEditor", "TextEditor", "multiline", "notes", "compose", "placeholder", "auto-grow", "reply", "frosted", "frost", "IMSurfaceFill"]
    ) { TextEditorPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewEditor()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedNoteCard()

                WeeklyUpdate()

                Reply()
            }
        }
    }

}

private struct PreviewEditor: View {
    @State private var notes = ""

    var body: some View {
        IMTextEditor(text: $notes, placeholder: "Write a note…")
    }
}

/// A note over a photo: the editor in a frosted card, two lines tall.
private struct FrostedNoteCard: View {
    @State private var note = "Pick up the keys before noon."

    var body: some View {
        FrostedOverArt {
            IMTextEditor(text: $note, placeholder: "Note", minHeight: 60)
                .imCard()
        }
    }
}

private struct WeeklyUpdate: View {
    @State private var summary = """
    Shipped the new onboarding flow, fixed the keyboard covering the form on small phones, \
    and reviewed three pull requests. Next week: an accessibility pass on the settings screens, \
    then start on the share sheet.
    """
    @State private var blockers = ""

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("This week")
                IMTextEditor(text: $summary, placeholder: "Summary", minHeight: 60)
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

/// A reply written straight on its card: your avatar beside the editor, with
/// room to write under the line it holds.
private struct Reply: View {
    @State private var reply = "Count me in for Thursday. I'll bring the slides."

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            IMAvatar(url: nil, name: "Ada Lovelace", size: .sm)
                .padding(.leading, IMTheme.Spacing.lg)
                // Level with the editor's first line.
                .padding(.top, IMTheme.Spacing.lg)
                .accessibilityHidden(true)
            // 160 pt tall with the editor's own padding above and below.
            IMTextEditor(text: $reply, placeholder: "Write a reply", minHeight: 144, maxHeight: 144)
        }
        .imCard()
    }
}
