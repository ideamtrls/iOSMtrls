import SwiftUI
import iOSMtrls

struct MenuPickerPage: View {
    static let entry = ComponentEntry(
        id: "menuPicker",
        category: .selection,
        title: "Menu Picker",
        summary: "Row that opens a menu of options",
        systemImage: "chevron.up.chevron.down",
        keywords: ["IMMenuPicker", "Picker", "Menu", "dropdown", "sort", "row", "spotlight", "imPickerSpotlight", "IMPickerOptions", "speed"]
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
            "Sort By",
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
                Label("Streaming Quality", systemImage: "antenna.radiowaves.left.and.right")
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMMenuPicker(
                "Sleep Timer",
                selection: $sleepTimer,
                options: ["Off", "15 minutes", "30 minutes", "1 hour"],
                display: { $0 }
            )
            IMDivider(inset: IMTheme.Spacing.lg)
            IMMenuPicker(
                "Download Quality",
                selection: .constant("High"),
                options: ["Standard", "High"],
                display: { $0 }
            )
            .disabled(true)
            IMDivider(inset: IMTheme.Spacing.lg)
            SpeedRow()
        }
        .imCard()
    }
}

/// A speed that isn't a picker row: a text button showing it, which opens
/// the same options in the spotlight.
private struct SpeedRow: View {
    @State private var speed = "1.0"
    @State private var choosingSpeed = false

    private static let speeds = ["0.75", "1.0", "1.25", "1.5", "2.0"]

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            Text("Speed")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            IMIconButton(label: "\(speed)×", size: .small, accessibilityLabel: "Playback speed, \(speed) times") {
                choosingSpeed = true
            }
            .imPickerSpotlight(isPresented: $choosingSpeed, title: "Speed") {
                IMPickerOptions(selection: $speed, options: Self.speeds) { "\($0)×" }
            }
        }
        .imRowPadding()
    }
}
