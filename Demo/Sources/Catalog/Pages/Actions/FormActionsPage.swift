import SwiftUI
import iOSMtrls

struct FormActionsPage: View {
    static let entry = ComponentEntry(
        id: "formActions",
        category: .actions,
        title: "Form Actions",
        summary: "Save and Delete row that closes a form",
        systemImage: "checkmark.rectangle.stack",
        keywords: ["IMFormActions", "save", "delete", "destructive", "primary", "sheet", "footer", "edit", "frosted", "frost", "IMSurfaceFill"]
    ) { FormActionsPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            IMFormActions {
                Button("Save", action: save)
            } destructive: {
                Button("Delete", role: .destructive, action: delete)
            }
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedEditTask()

                EditTaskForm()
            }
        }
    }

}

// Stand-ins for your own actions.
private func save() {}
private func delete() {}

private struct EditTaskForm: View {
    @State private var title = "Write the quarterly update"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                IMFieldLabel("Title")
                IMTextField(text: $title, placeholder: "Task title")
                    .imCard()
            }
            IMFormActions {
                Button("Save", action: save)
                    .disabled(title.isEmpty)
            } destructive: {
                Button("Delete", role: .destructive, action: delete)
            }
        }
    }
}

/// The task form's actions over a photo: Save in the frosted primary, Delete in the frosted destructive.
private struct FrostedEditTask: View {
    @State private var title = "Write the quarterly update"

    var body: some View {
        FrostedOverArt {
            VStack(spacing: IMTheme.Spacing.md) {
                IMTextField(text: $title, placeholder: "Task title")
                    .imCard()
                IMFormActions {
                    Button("Save", action: save)
                } destructive: {
                    Button("Delete", role: .destructive, action: delete)
                }
            }
        }
    }
}
