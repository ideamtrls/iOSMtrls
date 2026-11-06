import SwiftUI
import iOSMtrls

struct SwipeableRowPage: View {
    static let entry = ComponentEntry(
        id: "swipeableRow",
        category: .lists,
        title: "Swipeable Row",
        summary: "Trailing swipe actions for any row",
        systemImage: "hand.draw",
        keywords: ["IMSwipeableRow", "IMSwipeAction", "swipeActions", "swipe", "isOpen", "delete", "archive"]
    ) { SwipeableRowPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewRow()
                .background(IMTheme.Surface.primary)
        } loaded: {
            Inbox()
        }
    }

}

// Stand-ins for your own actions.
private func archive() {}
private func delete() {}
private func flag() {}

private struct PreviewRow: View {
    var body: some View {
        IMSwipeableRow(actions: [
            IMSwipeAction("Archive", systemImage: "archivebox.fill", tint: IMTheme.Semantic.info, action: archive),
            IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete),
        ]) {
            IMListRow(title: "Weekly digest", subtitle: "3 new highlights", leading: {
                Image(systemName: "envelope.fill")
                    .foregroundStyle(IMTheme.Semantic.info)
                    .frame(width: 28)
            })
        }
    }
}

/// Rows with different trays in one card: the top and bottom trays round
/// to the card's corners.
private struct Inbox: View {
    var body: some View {
        VStack(spacing: 0) {
            IMSwipeableRow(actions: [
                IMSwipeAction("Archive", systemImage: "archivebox.fill", tint: IMTheme.Semantic.info, action: archive),
                IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete),
            ]) {
                IMListRow(title: "Grace commented", subtitle: "On \u{201C}Cache policies\u{201D}", leading: {
                    Image(systemName: "bubble.left.fill")
                        .foregroundStyle(IMTheme.Semantic.info)
                        .frame(width: 28)
                })
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSwipeableRow(actions: [
                IMSwipeAction("Flag", systemImage: "flag.fill", tint: IMTheme.Semantic.warning, action: flag),
            ]) {
                IMListRow(title: "Build succeeded", subtitle: "iOSMtrls · 2m ago", leading: {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(IMTheme.Semantic.success)
                        .frame(width: 28)
                })
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSwipeableRow(actions: [
                IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete),
            ]) {
                IMListRow(title: "Storage almost full", subtitle: "1.2 GB remaining", leading: {
                    Image(systemName: "externaldrive.fill")
                        .foregroundStyle(IMTheme.Semantic.warning)
                        .frame(width: 28)
                })
            }
        }
        .imCard()
    }
}
