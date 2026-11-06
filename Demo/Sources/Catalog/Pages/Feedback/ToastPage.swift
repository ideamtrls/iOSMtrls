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
            OverlayDemoLauncher("Open Toast Demo") { ShareScreen() }
        } loaded: {
            OverlayDemoLauncher("Open Queue Demo") { QueueScreen() }
        }
    }

}

private struct ShareScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Show Toast") {
            toast = IMToast.Item(text: "Link copied", systemImage: "link")
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast)
    }
}

private struct QueueScreen: View {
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
                toast = IMToast.Item(
                    text: "Added to queue",
                    systemImage: "text.badge.plus",
                    duration: .seconds(4)
                )
            }
            .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast, anchor: .trailing)
    }
}
