import SwiftUI
import iOSMtrls

struct CardActionRowPage: View {
    static let entry = ComponentEntry(
        id: "cardActionRow",
        category: .actions,
        title: "Card Action Row",
        summary: "The fixed bottom row of a card's actions",
        systemImage: "rectangle.bottomthird.inset.filled",
        keywords: ["IMCardActionRow", "IMCardButton", "feed", "post", "share", "ellipsis", "layout rule"]
    ) { CardActionRowPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("Shipped the new catalog today. Every component has a page now.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                IMCardActionRow {
                    IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
                    IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like", action: like)
                    Spacer()
                    IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                    IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
                }
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.md) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    Text("Ada Lovelace")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Notes on the engine are up. The appendix runs longer than the paper.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                    IMCardActionRow {
                        IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
                        IMCardButton(systemImage: "arrow.2.squarepath", label: "4", active: true, accessibilityLabel: "Reposted", action: repost)
                        IMCardButton(
                            systemImage: "heart.fill",
                            label: "49",
                            active: true,
                            activeTint: IMTheme.destructive,
                            accessibilityLabel: "Liked",
                            action: like
                        )
                        Spacer()
                        IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard()

                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    Text("Catalog")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Version 2 is out, with a page for every component.")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.primary)
                    IMCardActionRow {
                        Spacer()
                        IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard()
            }
        }
    }

}

// Stand-ins for your own actions.
private func reply() {}
private func repost() {}
private func like() {}
private func share() {}
private func more() {}
