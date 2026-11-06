import SwiftUI
import iOSMtrls

struct MenuPickerPage: View {
    static let entry = ComponentEntry(
        id: "menuPicker",
        category: .selection,
        title: "Menu Picker",
        summary: "Row that opens a menu of options",
        systemImage: "chevron.up.chevron.down",
        keywords: ["IMMenuPicker", "Picker", "Menu", "dropdown", "sort", "row"]
    ) { MenuPickerPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            SortRow()
                .background(IMTheme.Surface.primary)
        } loaded: {
            PlaybackSettings()
        }
    }

}

private struct SortRow: View {
    @State private var sort = "Newest"

    var body: some View {
        IMMenuPicker(
            "Sort by",
            selection: $sort,
            options: ["Newest", "Oldest", "A–Z"],
            display: { $0 }
        )
    }
}

private struct PlaybackSettings: View {
    @State private var quality = "Standard"
    @State private var sleepTimer = "Off"

    var body: some View {
        VStack(spacing: 0) {
            IMMenuPicker(
                selection: $quality,
                options: ["Low", "Standard", "High"],
                display: { $0 }
            ) {
                Label("Streaming quality", systemImage: "antenna.radiowaves.left.and.right")
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMMenuPicker(
                "Sleep timer",
                selection: $sleepTimer,
                options: ["Off", "15 minutes", "30 minutes", "1 hour"],
                display: { $0 }
            )
            IMDivider(inset: IMTheme.Spacing.lg)
            IMMenuPicker(
                "Download quality",
                selection: .constant("High"),
                options: ["Standard", "High"],
                display: { $0 }
            )
            .disabled(true)
        }
        .imCard()
    }
}
