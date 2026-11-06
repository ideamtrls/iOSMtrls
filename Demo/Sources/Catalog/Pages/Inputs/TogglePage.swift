import SwiftUI
import iOSMtrls

struct TogglePage: View {
    static let entry = ComponentEntry(
        id: "toggle",
        category: .inputs,
        title: "Toggle",
        summary: "Flat settings row with a trailing switch",
        systemImage: "switch.2",
        keywords: ["IMRowToggleStyle", "imRow", "toggleStyle", "Toggle", "switch", "settings", "preference"]
    ) { TogglePage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewToggle()
                .background(IMTheme.Surface.primary)
        } loaded: {
            NotificationSettings()
        }
    }

}

private struct PreviewToggle: View {
    @State private var isOn = true

    var body: some View {
        Toggle("Notifications", isOn: $isOn)
            .toggleStyle(.imRow)
    }
}

private struct NotificationSettings: View {
    @State private var push = true
    @State private var email = false
    @State private var lowData = false

    var body: some View {
        VStack(spacing: 0) {
            Toggle("Push Notifications", isOn: $push)
            IMDivider(inset: IMTheme.Spacing.lg)
            Toggle("Email Digest", isOn: $email)
            IMDivider(inset: IMTheme.Spacing.lg)
            Toggle(isOn: $lowData) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Low Data Mode")
                        .font(.headline)
                    Text("Pause automatic updates and downloads")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            Toggle("Sync over Cellular", isOn: .constant(true))
                .disabled(true)
        }
        .toggleStyle(.imRow)
        .imCard()
    }
}
