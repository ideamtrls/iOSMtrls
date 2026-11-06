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
            ShowAlert()
        } loaded: {
            DeleteProject()
        }
    }

}

private struct ShowAlert: View {
    @State private var overlay = CatalogOverlay()
    @State private var alert: IMAlert.Item?

    var body: some View {
        Button("Show Alert") {
            overlay.show {
                alert = IMAlert.Item(
                    title: "Publish Draft?",
                    message: "Everyone with the link will be able to read it.",
                    confirm: IMAlert.Action(label: "Publish") {},
                    cancel: IMAlert.Action(label: "Not Now")
                )
            }
        }
        .buttonStyle(.imPrimary)
        .catalogOverlay(overlay, isActive: alert != nil) {
            Color.clear.imAlert(item: $alert)
        }
    }
}

/// A project card over its Delete button; confirming marks it deleted.
private struct DeleteProject: View {
    @State private var overlay = CatalogOverlay()
    @State private var alert: IMAlert.Item?
    @State private var status = "12 tasks open"

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMListRow(title: "Harbor Survey", subtitle: status)
                .imCard()
            Button("Delete Project", role: .destructive) {
                overlay.show {
                    alert = IMAlert.Item(
                        title: "Delete Project?",
                        message: "This can't be undone.",
                        confirm: IMAlert.Action(label: "Delete", role: .destructive) {
                            status = "Deleted"
                        },
                        cancel: IMAlert.Action(label: "Keep")
                    )
                }
            }
            .buttonStyle(.imPrimary)
        }
        .catalogOverlay(overlay, isActive: alert != nil) {
            Color.clear.imAlert(item: $alert)
        }
    }
}
