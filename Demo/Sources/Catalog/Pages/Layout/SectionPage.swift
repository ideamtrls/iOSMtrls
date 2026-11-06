import SwiftUI
import iOSMtrls

struct SectionPage: View {
    static let entry = ComponentEntry(
        id: "section",
        category: .layout,
        title: "Section",
        summary: "A titled group: header, card or flat block, footer",
        systemImage: "rectangle.grid.1x2",
        keywords: ["IMSection", "group", "header", "footer", "card", "flat", "rows", "inset", "settings"]
    ) { SectionPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            IMSection("Account", footer: "Changes take effect at next sign-in.", style: .flat) {
                AccountFields()
            }
            .padding(.vertical, IMTheme.Spacing.md)
            .background(IMTheme.Surface.primary)
        } loaded: {
            WorkspaceSettings()
        }
    }

}

private struct WorkspaceSettings: View {
    @State private var pushAlerts = true
    @State private var emailDigest = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            IMSection("Notifications", footer: "Email digest sends one summary a day.", style: .rows, inset: false) {
                Toggle("Push alerts", isOn: $pushAlerts)
                IMDivider(inset: IMTheme.Spacing.lg)
                Toggle("Email digest", isOn: $emailDigest)
            }
            .toggleStyle(.imRow)

            IMSection("Team", style: .rows, inset: false) {
                TeamMember(name: "Ada Lovelace", role: "Owner")
                IMDivider(inset: IMTheme.Spacing.lg)
                TeamMember(name: "Grace Hopper", role: "Editor")
            }

            IMSection("About", elevation: .none, inset: false) {
                Text("Atlas keeps every project, task, and deadline in one place so nothing slips between meetings.")
                    .font(.body)
                    .foregroundStyle(IMTheme.Text.primary)
            }
        }
    }
}

private struct TeamMember: View {
    let name: String
    let role: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name)
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
            Text(role)
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .imRowPadding()
    }
}

/// The display name as a block.
private struct AccountFields: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            Text("Display name")
                .font(.footnote)
                .foregroundStyle(IMTheme.Text.secondary)
            Text("Ada Lovelace")
                .font(.body)
                .foregroundStyle(IMTheme.Text.primary)
        }
    }
}
