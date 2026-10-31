import SwiftUI
import iOSMtrls

struct AlertPage: View {
    static let entry = ComponentEntry(
        id: "alert",
        category: .overlays,
        title: "Alert",
        summary: "Blocking confirmation card",
        systemImage: "exclamationmark.bubble",
        keywords: ["imAlert", "IMAlert", "IMAlert.Item", "IMAlert.Action", "confirm", "destructive", "dialog"],
        related: ["sheet", "actionsOverlay", "loadingOverlay", "toast"]
    ) { AlertPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            OverlayDemoLauncher("Open Alert Demo") { TwoButtonAlertScreen() }
        } examples: {
            ExampleGroup("Variants") {
                Example("One button") {
                    OverlayDemoLauncher { OneButtonAlertScreen() }
                }
                Example("Two buttons") {
                    OverlayDemoLauncher { TwoButtonAlertScreen() }
                }
                Example("Destructive") {
                    OverlayDemoLauncher { DestructiveAlertScreen() }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "item", type: "Binding<IMAlert.Item?>",
            "Presents the alert while non-nil. Each button runs its action, then the modifier sets the item back to `nil`. Replacing it with a new item re-fires the pop-in."
        ),
        .init("id", type: "UUID", default: "UUID()", "`IMAlert.Item` identity. Animations and the pop-in key off it."),
        .init("title", type: "String", "Bold headline in the card."),
        .init("message", type: "String?", default: "nil", "Supporting copy under the title."),
        .init("confirm", type: "IMAlert.Action", "The primary button (`.imPrimary`)."),
        .init("cancel", type: "IMAlert.Action?", default: "nil", "The secondary button (`.imSecondary`). Omit for a one-button alert."),
        .init("label", type: "String", "`IMAlert.Action` button text."),
        .init("role", type: "ButtonRole?", default: "nil", "`IMAlert.Action` role. `.destructive` renders the button in the destructive tint."),
        .init("action", type: "@MainActor () -> Void", default: "{}", "`IMAlert.Action` closure, run on tap before the alert dismisses. It can touch view state directly."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The backdrop is marked modal, so VoiceOver skips everything behind the alert. Buttons read as buttons with their labels. The destructive role isn't announced, so word the label to say what it destroys (“Delete Project”)."),
        .dynamicType("The card is capped at 320 pt wide and grows taller as the title, message, and button labels scale."),
        .reduceMotion("The scale-and-fade pop-in becomes a plain fade. Alerts are blocking on purpose: there is no tap-outside or escape dismissal, so the user must choose a button."),
    ]
}

// MARK: - Examples

// example: One button
private struct OneButtonAlertScreen: View {
    @State private var alert: IMAlert.Item?

    var body: some View {
        Button("Show Storage Notice") {
            alert = IMAlert.Item(
                title: "Storage Almost Full",
                message: "Free up space to keep syncing your photos.",
                confirm: IMAlert.Action(label: "OK")
            )
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imAlert(item: $alert)
    }
}
// end example

// example: Two buttons
private struct TwoButtonAlertScreen: View {
    @State private var alert: IMAlert.Item?
    @State private var status = "Not published"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text(status)
                .foregroundStyle(IMTheme.Text.secondary)
            Button("Publish Draft") {
                alert = IMAlert.Item(
                    title: "Publish Draft?",
                    message: "Everyone with the link will be able to read it.",
                    confirm: IMAlert.Action(label: "Publish") { status = "Published" },
                    cancel: IMAlert.Action(label: "Not Now")
                )
            }
            .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imAlert(item: $alert)
    }
}
// end example

// example: Destructive
private struct DestructiveAlertScreen: View {
    @State private var alert: IMAlert.Item?
    @State private var status = "Project exists"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text(status)
                .foregroundStyle(IMTheme.Text.secondary)
            Button("Delete Project", role: .destructive) {
                alert = IMAlert.Item(
                    title: "Delete Project?",
                    message: "This can't be undone.",
                    confirm: IMAlert.Action(label: "Delete", role: .destructive) {
                        status = "Project deleted"
                    },
                    cancel: IMAlert.Action(label: "Keep")
                )
            }
            .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imAlert(item: $alert)
    }
}
// end example
