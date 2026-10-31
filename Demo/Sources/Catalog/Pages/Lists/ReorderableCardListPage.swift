import SwiftUI
import iOSMtrls

struct ReorderableCardListPage: View {
    static let entry = ComponentEntry(
        id: "reorderableCardList",
        category: .lists,
        title: "Reorderable Card List",
        summary: "Drag-to-reorder list of cards",
        systemImage: "rectangle.stack",
        keywords: ["IMReorderableCardList", "reorder", "drag", "UICollectionView", "cards", "move"],
        related: ["listCard", "reorderableRowList", "swipeableRow", "card"]
    ) { ReorderableCardListPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            TaskBoard()
        } examples: {
            ExampleGroup("Variants") {
                Example("Task cards") {
                    TaskBoard()
                }
                Example("Title-only cards") {
                    SimpleCards()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("items", type: "Binding<[Item]>", "The ordered items. A committed drop writes the new order back."),
        .init("id", type: "KeyPath<Item, ID>", "Stable identity per item (`Hashable & Sendable`). Omit it when `Item` is `Identifiable`."),
        .init("content", type: "(Item) -> some View", "Builds one card, typically an `IMListCard`. Cards don't shift sideways while dragging."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the margins around each card for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Each card reads as its own content. Reordering is a drag gesture, so offer another way to move items if your app needs one."),
        .dynamicType("Cards size to their content, and the list scrolls inside whatever frame you give it."),
        .reduceMotion("No custom motion. Lift, neighbor shifts, and drop use UIKit's native reorder animation."),
    ]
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
        .init(id: 4, title: "Send conference abstract", due: "Fri", tint: .info),
        .init(id: 5, title: "Reply to Marcus", due: "Aug 14", tint: .info),
    ]
}

// example: Task cards
private struct TaskBoard: View {
    @State private var tasks: [TaskItem] = .board

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text("Long-press a card, then drag it.")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
            IMReorderableCardList($tasks) { task in
                IMListCard {
                    Text(task.title).font(.headline)
                    IMTag(task.due, systemImage: "calendar", tint: task.tint)
                }
            }
            .frame(height: 420)
        }
    }
}
// end example

// example: Title-only cards
private struct SimpleCards: View {
    @State private var names = ["Inbox", "Today", "Upcoming", "Someday"]

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text("Long-press a card, then drag it.")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
            IMReorderableCardList($names, id: \.self) { name in
                IMListCard {
                    Text(name).font(.headline)
                }
            }
            .frame(height: 280)
        }
    }
}
// end example
