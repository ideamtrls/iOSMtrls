import SwiftUI
import iOSMtrls

struct ListCardPage: View {
    static let entry = ComponentEntry(
        id: "listCard",
        category: .lists,
        title: "List Card",
        summary: "Card-shaped list item with row padding",
        systemImage: "rectangle.on.rectangle",
        keywords: ["IMListCard", "card", "imCard", "padding", "imRowPadding", "row", "cell", "frosted", "frost", "IMSurfaceFill"]
    ) { ListCardPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            IMListCard {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Write the release notes")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Due Friday · Docs")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedTaskCards()

                VStack(spacing: IMTheme.Spacing.md) {
                    IMListCard {
                        Text("Recompute Mercury trajectory")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        HStack(spacing: IMTheme.Spacing.md) {
                            IMCardButton(systemImage: "circle", accessibilityLabel: "Mark done", action: markDone)
                            IMTag("Mon", systemImage: "calendar", tint: .warning)
                            Spacer()
                            IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: showMore)
                        }
                    }
                    IMListCard {
                        Text("Cache-warm policies")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        HStack(spacing: IMTheme.Spacing.sm) {
                            IMTag("Draft")
                            IMTag("Infra", tint: .info)
                            IMTag("P2", tint: .warning)
                        }
                    }
                    IMListCard {
                        Text("Field survey wrapped early")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("The rain held off until evening, which gave the crew a clean window to finish the eastern fence line.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
            }
        }
    }

}

// Stand-ins for your own actions.
private func markDone() {}
private func showMore() {}

/// Two task cards over a photo: frosted.
private struct FrostedTaskCards: View {
    var body: some View {
        FrostedOverArt {
            VStack(spacing: IMTheme.Spacing.md) {
                IMListCard {
                    Text("Recompute Mercury trajectory")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMCardButton(systemImage: "circle", accessibilityLabel: "Mark done", action: markDone)
                        IMTag("Mon", systemImage: "calendar", tint: .warning)
                        Spacer()
                        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: showMore)
                    }
                }
                IMListCard {
                    Text("Cache-warm policies")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    HStack(spacing: IMTheme.Spacing.sm) {
                        IMTag("Draft")
                        IMTag("Infra", tint: .info)
                    }
                }
            }
        }
    }
}
