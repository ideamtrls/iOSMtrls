import SwiftUI
import iOSMtrls

struct SectionPage: View {
    static let entry = ComponentEntry(
        id: "section",
        category: .layout,
        title: "Section",
        summary: "A titled group: header, card or flat block, footer",
        systemImage: "rectangle.grid.1x2",
        keywords: ["IMSection", "group", "header", "footer", "card", "flat", "rows", "inset", "settings", "frosted", "frost", "IMSurfaceFill", "lazy", "LazyVStack", "long list", "episodes"]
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
            FrostedSettings()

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

            Episodes()
        }
    }
}

/// A podcast's episodes, too many to lay out at once: one section in a
/// scrolling area of its own height, whose rows lay out only as they come
/// on screen.
private struct Episodes: View {
    private static let count = 240

    /// A season's topics, which the episode titles cycle through.
    private static let topics = [
        "Mapping the harbor floor",
        "A week without meetings",
        "The night shift at the observatory",
        "Small teams, long roadmaps",
        "Field notes from the valley",
        "What the tide tables know",
        "Writing for the second reader",
        "Building the quiet office",
        "Letters from the archive",
        "Rain, roofs and gutters",
        "The weekly review, revisited",
        "Ferries and timetables",
    ]

    var body: some View {
        ScrollView {
            IMSection("Episodes", footer: "\(Self.count) episodes, newest first.", style: .rows, inset: false) {
                LazyVStack(spacing: 0) {
                    ForEach((1...Self.count).reversed(), id: \.self) { number in
                        if number < Self.count {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                        IMListRow(
                            title: Self.topics[number % Self.topics.count],
                            subtitle: "Episode \(number) · \(28 + (number * 7) % 33) min"
                        )
                    }
                }
            }
        }
        .frame(height: 560)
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

/// The settings group over a photo: its card frosted.
private struct FrostedSettings: View {
    @State private var pushAlerts = true
    @State private var emailDigest = false

    var body: some View {
        FrostedOverArt {
            IMSection(style: .rows, inset: false) {
                Toggle("Push alerts", isOn: $pushAlerts)
                IMDivider(inset: IMTheme.Spacing.lg)
                Toggle("Email digest", isOn: $emailDigest)
            } header: {
                // The header stands on the photo itself, so it takes the art's text.
                Text("Notifications")
                    .font(.subheadline.weight(.semibold))
                    .imArtText()
            }
            .toggleStyle(.imRow)
        }
    }
}
