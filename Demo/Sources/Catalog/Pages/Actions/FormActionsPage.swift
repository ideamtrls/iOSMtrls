import SwiftUI
import iOSMtrls

struct FormActionsPage: View {
    static let entry = ComponentEntry(
        id: "formActions",
        category: .actions,
        title: "Form Actions",
        summary: "Save and Delete row that closes a form",
        systemImage: "checkmark.rectangle.stack",
        keywords: ["IMFormActions", "save", "delete", "destructive", "primary", "sheet", "footer", "edit"],
        related: ["buttonStyles", "sheet", "textField", "accountScene"]
    ) { FormActionsPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMFormActions {
                Button("Save", action: save)
            } destructive: {
                Button("Delete", role: .destructive, action: delete)
            }
        } examples: {
            ExampleGroup("Variants") {
                Example("Create") {
                    // example: Create
                    IMFormActions {
                        Button("Save", action: save)
                    }
                    // end example
                }
                Example("Edit") {
                    // example: Edit
                    IMFormActions {
                        Button("Save", action: save)
                    } destructive: {
                        Button("Delete", role: .destructive, action: delete)
                    }
                    // end example
                }
            }

            ExampleGroup("States") {
                Example("Disabled until valid") { CreateForm() }
                Example("Whole row disabled") {
                    // example: Whole row disabled
                    IMFormActions {
                        Button("Save", action: save)
                    } destructive: {
                        Button("Delete", role: .destructive, action: delete)
                    }
                    .disabled(true)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("At the foot of a form") { EditForm() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("elevation", type: "IMElevation", default: ".low", "The shadow under both buttons. `.none` draws them flat, for a sheet or page that carries no shadows."),
        .init("primary", type: "@ViewBuilder () -> some View", "The commit button. Styled `.imPrimary` and placed trailing, or alone across the row."),
        .init("destructive", type: "@ViewBuilder () -> some View", "Optional second button for edit sheets. Styled `.imSecondary` and placed leading at equal width. Give it `role: .destructive` to tint the label."),
        .init(".disabled(_:)", type: "Bool", default: "false", "On a button, disables just that one. On the row, disables both."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the gap between the buttons and the top inset."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Each button is read as its own button, destructive first. The destructive role isn't announced, so name what is destroyed (“Delete Task”). Disabled buttons add “dimmed”."),
        .dynamicType("Labels use the body style and wrap; the buttons keep 22 pt above and below the label and grow with the text. Long labels at large sizes squeeze two side-by-side buttons, so keep them short."),
        .reduceMotion("Press feedback is a short opacity fade with no movement, so it's the same with Reduce Motion on."),
    ]
}

// Stand-ins for your own actions.
private func save() {}
private func delete() {}

// example: Disabled until valid
private struct CreateForm: View {
    @State private var title = ""

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMTextField(text: $title, placeholder: "Task title")
                .imCard()
            IMFormActions {
                Button("Save", action: save)
                    .disabled(title.isEmpty)
            }
        }
    }
}
// end example

// example: At the foot of a form
private struct EditForm: View {
    @State private var title = "Write the quarterly update"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMFieldLabel("Title")
            IMTextField(text: $title, placeholder: "Task title")
                .imCard()
                .imCard()
            IMFormActions {
                Button("Save", action: save)
                    .disabled(title.isEmpty)
            } destructive: {
                Button("Delete", role: .destructive, action: delete)
            }
        }
    }
}
// end example
