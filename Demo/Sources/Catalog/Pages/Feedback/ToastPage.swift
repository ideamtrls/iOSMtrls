import SwiftUI
import iOSMtrls

struct ToastPage: View {
    static let entry = ComponentEntry(
        id: "toast",
        category: .feedback,
        title: "Toast",
        summary: "Small neutral pill for quick confirmations",
        systemImage: "capsule.bottomhalf.filled",
        keywords: ["imToast", "IMToast", "IMToast.Item", "IMToast.Anchor", "snackbar", "confirmation", "copied", "transient", "frosted", "frost", "IMSurfaceFill"]
    ) { ToastPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            ShowToast()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedQueue()

                QueueCard()
            }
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

/// Two tracks, one row each.
private struct Tracks: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Harbor Lights", subtitle: "The Lanterns")
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Low Tide", subtitle: "Marlow Fields")
        }
        .imCard()
    }
}

/// The tracks over a photo, their confirmation already up as a toast on the
/// photo under them: the card and the pill draw their frost over the art.
private struct FrostedQueue: View {
    @State private var toast: IMToast.Item? = IMToast.Item(
        text: "Added to queue",
        systemImage: "text.badge.plus",
        duration: .seconds(3600)
    )

    var body: some View {
        FrostedOverArt {
            // Room under the card for the pill, at any text size.
            Tracks()
                .padding(.bottom, 88)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .frame(minHeight: 320)
        // The toast rises on the stage, frosted like the rest of it and kept
        // inside the photo's corners.
        .imToast(item: $toast)
        .imTokens { $0.surfaceFill = .frosted }
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}

private struct QueueCard: View {
    @State private var overlay = CatalogOverlay()
    @State private var toast: IMToast.Item?

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Tracks()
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
