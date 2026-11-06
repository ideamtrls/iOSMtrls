import SwiftUI
import iOSMtrls

struct CardButtonPage: View {
    static let entry = ComponentEntry(
        id: "cardButton",
        category: .actions,
        title: "Card Button",
        summary: "Quiet icon and count for card action rows",
        systemImage: "heart",
        keywords: ["IMCardButton", "like", "reply", "repost", "count", "social", "active", "activeTint", "feed"]
    ) { CardButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewActions()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(IMTheme.Surface.primary)
        } loaded: {
            PostCard()
        }
    }

}

// Stand-ins for your own actions.
private func reply() {}
private func repost() {}
private func like() {}
private func share() {}
private func more() {}

private struct PreviewActions: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
            IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like", action: like)
            IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
        }
    }
}

private struct PostCard: View {
    @State private var isLiked = true
    @State private var likeCount = 49

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text("Ada Lovelace")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
            Text("The engine weaves algebraic patterns the way the loom weaves flowers and leaves.")
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.primary)
            IMCardActionRow {
                IMCardButton(accessibilityLabel: "Comments, 1.2 thousand", action: reply) {
                    Image(systemName: "bubble.left.and.bubble.right")
                    Text("1.2K")
                }
                IMCardButton(systemImage: "arrow.2.squarepath", label: "4", active: true, accessibilityLabel: "Reposted", action: repost)
                IMCardButton(
                    systemImage: isLiked ? "heart.fill" : "heart",
                    label: "\(likeCount)",
                    active: isLiked,
                    activeTint: IMTheme.destructive,
                    accessibilityLabel: isLiked ? "Liked" : "Like"
                ) {
                    isLiked.toggle()
                    likeCount += isLiked ? 1 : -1
                }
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
