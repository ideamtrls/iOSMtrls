import SwiftUI
import iOSMtrls

struct ToastPage: View {
    static let entry = ComponentEntry(
        id: "toast",
        category: .feedback,
        title: "Toast",
        summary: "Small neutral pill for quick confirmations",
        systemImage: "capsule.bottomhalf.filled",
        keywords: ["imToast", "IMToast", "IMToast.Item", "IMToast.Anchor", "snackbar", "confirmation", "copied", "transient"]
    ) { ToastPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            ShowToast()
        } loaded: {
            QueueCard()
        }
    }

}

private struct ShowToast: View {
    @State private var overlay = CatalogOverlay()
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Show Toast") {
            overlay.show { toast = IMToast.Item(text: "Link copied", systemImage: "link") }
        }
        .buttonStyle(.imPrimary)
        .catalogOverlay(overlay, isActive: toast != nil) {
            Color.clear.imToast(item: $toast)
        }
    }
}

private struct QueueCard: View {
    @State private var overlay = CatalogOverlay()
    @State private var toast: IMToast.Item?

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                IMListRow(title: "Harbor Lights", subtitle: "The Lanterns")
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "Low Tide", subtitle: "Marlow Fields")
            }
            .imCard()
            Button("Add to Queue") {
                overlay.show {
                    toast = IMToast.Item(
                        text: "Added to queue",
                        systemImage: "text.badge.plus",
                        duration: .seconds(4)
                    )
                }
            }
            .buttonStyle(.imPrimary)
        }
        .catalogOverlay(overlay, isActive: toast != nil) {
            Color.clear.imToast(item: $toast, anchor: .trailing)
        }
    }
}
