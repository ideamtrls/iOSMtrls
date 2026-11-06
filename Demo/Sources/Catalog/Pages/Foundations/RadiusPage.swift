import SwiftUI
import iOSMtrls

struct RadiusPage: View {
    static let entry = ComponentEntry(
        id: "radius",
        category: .foundations,
        title: "Radius",
        summary: "Three corner radii: sm, md, and lg",
        systemImage: "square.on.square.squareshape.controlhandles",
        keywords: ["IMTheme.Radius", "IMTokens.Radius", "corner radius", "RoundedRectangle", "continuous", "sm", "md", "lg"]
    ) { RadiusPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            HStack(alignment: .top, spacing: IMTheme.Spacing.xl) {
                FoundationsRadiusChip(name: "lg", value: IMTheme.Radius.lg)
                FoundationsRadiusChip(name: "md", value: IMTheme.Radius.md)
                FoundationsRadiusChip(name: "sm", value: IMTheme.Radius.sm)
            }
        } loaded: {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Weekend Trip")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("Lisbon · 3 nights")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    Spacer(minLength: IMTheme.Spacing.sm)
                    Text("Draft")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.primary)
                        .padding(.horizontal, IMTheme.Spacing.md)
                        .padding(.vertical, IMTheme.Spacing.xs)
                        .background(
                            IMTheme.neutralFill,
                            in: RoundedRectangle(cornerRadius: IMTheme.Radius.sm, style: .continuous)
                        )
                }
                Label("Check-in Friday, 3 PM", systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .imRowPadding()
                    .background(
                        IMTheme.neutralFill,
                        in: RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: .imBlock)
        }
    }

}
