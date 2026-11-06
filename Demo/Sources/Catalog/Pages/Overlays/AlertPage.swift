import SwiftUI
import iOSMtrls

struct AlertPage: View {
    static let entry = ComponentEntry(
        id: "alert",
        category: .overlays,
        title: "Alert",
        summary: "Blocking confirmation card",
        systemImage: "exclamationmark.bubble",
        keywords: ["imAlert", "IMAlert", "IMAlert.Item", "IMAlert.Action", "confirm", "destructive", "dialog"]
    ) { AlertPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            OverlayDemoLauncher("Open Alert Demo") { TwoButtonAlertScreen() }
        } loaded: {
            OverlayDemoLauncher("Open Delete Demo") { DestructiveAlertScreen() }
        }
    }

}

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
