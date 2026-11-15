import SwiftUI
import iOSMtrls

struct ReorderableCardListPage: View {
    static let entry = ComponentEntry(
        id: "reorderableCardList",
        category: .lists,
        title: "Reorderable Card List",
        summary: "Drag-to-reorder list of cards",
        systemImage: "rectangle.stack",
        keywords: ["IMReorderableCardList", "reorder", "drag", "UICollectionView", "cards", "move", "scrollDisabled", "page", "frosted", "frost", "IMSurfaceFill"]
    ) { ReorderableCardListPage() }

    var body: some View {
        // The list's cells carry the page gutter as their own margins, so it
        // runs edge to edge (`.wide`) and its cards land on the gutters.
        ComponentPage(Self.entry, previewLayout: .wide, loadedLayout: .wide) {
            TaskBoard()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedTodayList()
                    .padding(.horizontal, StageLayout.pageGutter)

                TodayList()
            }
        }
    }

}

private struct TaskItem: Identifiable {
    let id: Int
    let title: String
    let due: String
    let tint: IMTagTint
}

private extension [TaskItem] {
    static let board: [TaskItem] = [
        .init(id: 1, title: "Draft inference-hour outline", due: "Today", tint: .destructive),
        .init(id: 2, title: "Review beta build cutlist", due: "Mon", tint: .warning),
        .init(id: 3, title: "Coffee with Grace", due: "Wed", tint: .info),
    ]

    static let today: [TaskItem] = [
        .init(id: 1, title: "Send conference abstract", due: "9:00 AM", tint: .destructive),
        .init(id: 2, title: "Review beta build cutlist", due: "10:30 AM", tint: .warning),
        .init(id: 3, title: "Coffee with Grace", due: "Noon", tint: .info),
        .init(id: 4, title: "Draft inference-hour outline", due: "2:00 PM", tint: .info),
    ]
}

private struct TaskBoard: View {
    @State private var tasks: [TaskItem] = .board

    var body: some View {
        IMReorderableCardList($tasks) { task in
            IMListCard {
                Text(task.title).font(.headline)
                IMTag(task.due, systemImage: "calendar", tint: task.tint)
            }
        }
        .scrollDisabled(true)
        .accessibilityHint("Long-press a card, then drag it.")
    }
}

/// Today's tasks, timed; long-press a card to drag it.
private struct TodayList: View {
    @State private var tasks: [TaskItem] = .today

    var body: some View {
        // Scrolling off: the list is as tall as its cards and
        // scrolls with the page.
        IMReorderableCardList($tasks) { task in
            IMListCard {
                Text(task.title).font(.headline)
                IMTag(task.due, systemImage: "clock", tint: task.tint)
            }
        }
        .scrollDisabled(true)
        .accessibilityHint("Long-press a card, then drag it.")
    }
}

/// Today's tasks over a photo: the cards frosted.
private struct FrostedTodayList: View {
    @State private var tasks: [TaskItem] = Array([TaskItem].today.prefix(3))

    var body: some View {
        FrostedOverArt {
            IMReorderableCardList($tasks) { task in
                IMListCard {
                    Text(task.title).font(.headline)
                    IMTag(task.due, systemImage: "clock", tint: task.tint)
                }
            }
            .scrollDisabled(true)
            .accessibilityHint("Long-press a card, then drag it.")
        }
    }
}
