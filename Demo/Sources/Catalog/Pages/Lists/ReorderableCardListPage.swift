import SwiftUI
import iOSMtrls

struct ReorderableCardListPage: View {
    static let entry = ComponentEntry(
        id: "reorderableCardList",
        category: .lists,
        title: "Reorderable Card List",
        summary: "Drag-to-reorder list of cards",
        systemImage: "rectangle.stack",
        keywords: ["IMReorderableCardList", "reorder", "drag", "UICollectionView", "cards", "move", "scrollDisabled", "page"]
    ) { ReorderableCardListPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            TaskBoard()
        } loaded: {
            // The demo screen starts below the launcher's Close Demo button.
            OverlayDemoLauncher("Open Today Demo") {
                TodayScreen()
                    .safeAreaPadding(.top, 44)
            }
        }
    }

}

private struct TaskItem: Identifiable {
    let id: Int
    let title: String
    let due: String
    let tint: IMTagTint
    var isDone = false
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

private struct TodayScreen: View {
    @State private var tasks: [TaskItem] = .today

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMPageHeader("Today")
                    .padding(.horizontal, IMTheme.Spacing.lg)
                // Scrolling off: the list is as tall as its cards and
                // scrolls with the page, header and all.
                IMReorderableCardList($tasks) { task in
                    IMListCard {
                        HStack {
                            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                                Text(task.title)
                                    .font(.headline)
                                    .strikethrough(task.isDone)
                                    .foregroundStyle(task.isDone ? IMTheme.Text.secondary : IMTheme.Text.primary)
                                if !task.isDone {
                                    IMTag(task.due, systemImage: "clock", tint: task.tint)
                                }
                            }
                            Spacer()
                            IMIconButton(
                                systemImage: task.isDone ? "checkmark.circle.fill" : "circle",
                                accessibilityLabel: task.isDone ? "Mark as Not Done" : "Mark as Done"
                            ) {
                                toggle(task)
                            }
                        }
                    }
                }
                .scrollDisabled(true)
                .accessibilityHint("Long-press a card, then drag it.")
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
        // The header scrolls away with the cards, so there is no bar above
        // them: soften what scrolls under the status bar.
        .imStatusBarEdge()
    }

    private func toggle(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isDone.toggle()
    }
}
