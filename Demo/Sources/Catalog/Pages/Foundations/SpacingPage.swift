import SwiftUI
import iOSMtrls

struct SpacingPage: View {
    static let entry = ComponentEntry(
        id: "spacing",
        category: .foundations,
        title: "Spacing",
        summary: "A 4 pt scale from xs to xxl",
        systemImage: "arrow.left.and.right",
        keywords: ["IMTheme.Spacing", "IMTokens.Spacing", "padding", "gap", "4pt grid", "xs", "sm", "md", "lg", "xl", "xxl"]
    ) { SpacingPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            HStack(alignment: .bottom, spacing: IMTheme.Spacing.md) {
                FoundationsSpacingChip(name: "xxl", value: IMTheme.Spacing.xxl)
                FoundationsSpacingChip(name: "xl", value: IMTheme.Spacing.xl)
                FoundationsSpacingChip(name: "lg", value: IMTheme.Spacing.lg)
                FoundationsSpacingChip(name: "md", value: IMTheme.Spacing.md)
                FoundationsSpacingChip(name: "sm", value: IMTheme.Spacing.sm)
                FoundationsSpacingChip(name: "xs", value: IMTheme.Spacing.xs)
            }
            .foundationsStrip()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: catalogPhoto(.ada, 144), name: "Ada Lovelace")
                        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                            Text("Ada Lovelace")
                                .font(.headline)
                                .foregroundStyle(IMTheme.Text.primary)
                            HStack(spacing: IMTheme.Spacing.xs) {
                                Image(systemName: "mappin.circle.fill")
                                Text("Lisbon")
                            }
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                        }
                    }
                    HStack(spacing: IMTheme.Spacing.sm) {
                        IMTag("Design")
                        IMTag("Travel")
                        IMTag("Photography")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)

                VStack(spacing: 0) {
                    Text("Wi-Fi")
                        .imRowPadding()
                    IMDivider(inset: IMTheme.Spacing.lg)
                    Text("Bluetooth")
                        .imRowPadding()
                    IMDivider(inset: IMTheme.Spacing.lg)
                    Text("Cellular")
                        .imRowPadding()
                }
                .imCard()
            }
        }
    }

}
