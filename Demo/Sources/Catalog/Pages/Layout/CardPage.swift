import SwiftUI
import iOSMtrls

struct CardPage: View {
    static let entry = ComponentEntry(
        id: "card",
        category: .layout,
        title: "Card",
        summary: "The elevated surface every container builds on",
        systemImage: "rectangle.portrait",
        keywords: ["imCard", "imRowPadding", "surface", "container", "elevation", "padding", "row", "radius", "shadow", "imSurfaceStyle", "nested", "fill", "frosted", "frost", "IMSurfaceFill"]
    ) { CardPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            ProjectSummary()
        } loaded: {
            ProjectDetail()
        }
    }

}

private struct ProjectSummary: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Project Atlas")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
            Text("12 tasks open, 3 due this week")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .imRowPadding()
        .imCard()
    }
}

private struct ProjectDetail: View {
    @State private var sendsReport = true
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            ZStack {
                IMRemoteImage(url: CatalogArt.valley.url(for: colorScheme), cornerRadius: IMTheme.Radius.lg)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Project Atlas")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Harbor survey · 12 tasks open")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                .imRowPadding()
                .imCard()
                .imTokens { $0.surfaceFill = .frosted }
                .padding(IMTheme.Spacing.lg)
            }
            .frame(height: 200)

            Text("Atlas keeps every survey, task, and deadline in one place so nothing slips between site visits.")
                .font(.body)
                .foregroundStyle(IMTheme.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly report")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Sent every Monday at 9:00 AM")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                .imRowPadding()
                IMDivider(inset: IMTheme.Spacing.lg)
                Toggle("Send weekly report", isOn: $sendsReport)
                    .toggleStyle(.imRow)
            }
            .imCard()
        }
    }
}
