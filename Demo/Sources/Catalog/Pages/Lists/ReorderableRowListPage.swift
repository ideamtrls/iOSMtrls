import SwiftUI
import iOSMtrls

struct ReorderableRowListPage: View {
    static let entry = ComponentEntry(
        id: "reorderableRowList",
        category: .lists,
        title: "Reorderable Row List",
        summary: "Drag-to-reorder list of flat rows",
        systemImage: "line.3.horizontal",
        keywords: ["IMReorderableRowList", "reorder", "drag", "onMove", "editMode", "EditMode", "List", "rowInsets", "swipeActions", "IMSwipeAction", "swipe", "remove"]
    ) { ReorderableRowListPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            FlatLongPress()
        } loaded: {
            EditableQueue()
        }
    }

}

// Stand-in for your own action.
private func favorite() {}

private struct Track: Identifiable {
    let id: Int
    let title: String
    let show: String
}

private extension [Track] {
    static let queue: [Track] = [
        .init(id: 1, title: "Reasoning about reasoning", show: "Latent Notes"),
        .init(id: 2, title: "Cache-warm policies", show: "Distributed Diaries"),
        .init(id: 3, title: "What \"agentic\" really means", show: "Latent Notes"),
    ]

    static let upNext: [Track] = queue + [
        .init(id: 4, title: "Shipping on a Friday", show: "Distributed Diaries"),
    ]
}

private struct FlatLongPress: View {
    @State private var queue: [Track] = .queue

    var body: some View {
        IMReorderableRowList($queue) { track in
            IMListRow(title: track.title, subtitle: track.show)
        }
        .frame(height: 252)
        .background(IMTheme.Surface.primary)
    }
}

/// Edit/Done drives the handles; each row swipes to Favorite or Remove.
private struct EditableQueue: View {
    @State private var queue: [Track] = .upNext
    @State private var editMode: EditMode = .inactive

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                Button(editMode.isEditing ? "Done" : "Edit") {
                    editMode = editMode.isEditing ? .inactive : .active
                }
                .buttonStyle(.imGhost)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.vertical, IMTheme.Spacing.sm)
            IMReorderableRowList($queue, editMode: $editMode, actions: { track in
                [
                    IMSwipeAction("Favorite", systemImage: "star.fill", tint: IMTheme.Semantic.warning, action: favorite),
                    IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
                        queue.removeAll { $0.id == track.id }
                    },
                ]
            }) { track in
                IMListRow(title: track.title, subtitle: track.show, leading: {
                    Image(systemName: "waveform")
                        .foregroundStyle(IMTheme.Semantic.info)
                        .frame(width: 28)
                })
            }
            .frame(height: 336)
        }
        .imCard()
    }
}
