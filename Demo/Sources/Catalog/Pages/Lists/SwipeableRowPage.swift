import SwiftUI
import iOSMtrls

struct SwipeableRowPage: View {
    static let entry = ComponentEntry(
        id: "swipeableRow",
        category: .lists,
        title: "Swipeable Row",
        summary: "Trailing swipe actions for any row",
        systemImage: "hand.draw",
        keywords: ["IMSwipeableRow", "IMSwipeAction", "swipeActions", "swipe", "isOpen", "delete", "archive", "flag", "remove"]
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

/// A message in the inbox, and which swipes it offers.
private struct Message: Identifiable {
    enum Swipes {
        case archiveOrDelete, flag, delete
    }

    let id: Int
    let title: String
    let detail: String
    let systemImage: String
    let tint: Color
    let swipes: Swipes
}

private let inboxMessages = [
    Message(id: 1, title: "Grace commented", detail: "On \u{201C}Cache policies\u{201D}", systemImage: "bubble.left.fill", tint: IMTheme.Semantic.info, swipes: .archiveOrDelete),
    Message(id: 2, title: "Build succeeded", detail: "iOSMtrls · 2m ago", systemImage: "checkmark.seal.fill", tint: IMTheme.Semantic.success, swipes: .flag),
    Message(id: 3, title: "Storage almost full", detail: "1.2 GB remaining", systemImage: "externaldrive.fill", tint: IMTheme.Semantic.warning, swipes: .delete),
]

/// Rows with different trays in one card: the top and bottom trays round
/// to the card's corners. Archive and Delete take a message away; Flag
/// marks it, and unflags it again.
private struct Inbox: View {
    @State private var messages = inboxMessages
    @State private var flagged: Set<Int> = []

    var body: some View {
        if !messages.isEmpty {
            VStack(spacing: 0) {
                ForEach(messages) { message in
                    if message.id != messages.first?.id {
                        IMDivider(inset: IMTheme.Spacing.lg)
                    }
                    IMSwipeableRow(actions: actions(for: message)) {
                        IMListRow(title: message.title, subtitle: message.detail, leading: {
                            Image(systemName: message.systemImage)
                                .foregroundStyle(message.tint)
                                .frame(width: 28)
                        }, trailing: {
                            if flagged.contains(message.id) {
                                Image(systemName: "flag.fill")
                                    .foregroundStyle(IMTheme.Semantic.warning)
                                    .accessibilityLabel("Flagged")
                            }
                        })
                    }
                }
            }
            .imCard()
        }
    }

    private func actions(for message: Message) -> [IMSwipeAction] {
        let remove = IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive) {
            messages.removeAll { $0.id == message.id }
        }
        switch message.swipes {
        case .archiveOrDelete:
            return [
                IMSwipeAction("Archive", systemImage: "archivebox.fill", tint: IMTheme.Semantic.info) {
                    messages.removeAll { $0.id == message.id }
                },
                remove,
            ]
        case .flag:
            let isFlagged = flagged.contains(message.id)
            return [
                IMSwipeAction(
                    isFlagged ? "Unflag" : "Flag",
                    systemImage: isFlagged ? "flag.slash.fill" : "flag.fill",
                    tint: IMTheme.Semantic.warning
                ) {
                    if isFlagged {
                        flagged.remove(message.id)
                    } else {
                        flagged.insert(message.id)
                    }
                },
            ]
        case .delete:
            return [remove]
        }
    }
}
