import SwiftUI
import iOSMtrls

struct ReorderableCardListPage: View {
    static let entry = ComponentEntry(
        id: "reorderableCardList",
        category: .lists,
        title: "Reorderable Card List",
        summary: "Drag-to-reorder list of cards",
        systemImage: "rectangle.stack",
        keywords: ["IMReorderableCardList", "reorder", "drag", "UICollectionView", "cards", "move", "scrollDisabled", "page"],
        related: ["listCard", "reorderableRowList", "swipeableRow", "card"]
    ) { ReorderableCardListPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            TaskBoard()
        } examples: {
            ExampleGroup("Variants") {
                Example("Long-press a card to reorder") {
                    TaskBoard()
                }
                Example("Title-only cards") {
                    SimpleCards()
                }
            }
            ExampleGroup("Composition") {
                Example("Inside a scrolling page") {
                    // The demo screen starts below the launcher's Close Demo
                    // button.
                    OverlayDemoLauncher {
                        TodayScreen()
                            .safeAreaPadding(.top, 44)
                    }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("items", type: "Binding<[Item]>", "The ordered items. A committed drop writes the new order back."),
        .init("id", type: "KeyPath<Item, ID>", "Stable identity per item (`Hashable & Sendable`). Omit it when `Item` is `Identifiable`."),
        .init("content", type: "(Item) -> some View", "Builds one card, typically an `IMListCard`. Cards don't shift sideways while dragging."),
        .init(".scrollDisabled(_:)", type: "Bool", default: "false", "`true` makes the list as tall as its cards and leaves scrolling to your page's `ScrollView`; keep it for lists that fit the screen, since a drag can't scroll toward a far position."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the margins around each card for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Each card reads as its own content. Reordering is a drag gesture, so offer another way to move items if your app needs one."),
        .dynamicType("Cards size to their content. The list scrolls inside whatever frame you give it; with `.scrollDisabled(true)` it grows with its cards at larger text sizes, and your page scrolls instead."),
        .reduceMotion("No custom motion. Lift, neighbor shifts, and drop use UIKit's native reorder animation."),
    ]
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
        .init(id: 4, title: "Send conference abstract", due: "Fri", tint: .info),
        .init(id: 5, title: "Reply to Marcus", due: "Aug 14", tint: .info),
    ]

    static let today: [TaskItem] = [
        .init(id: 1, title: "Send conference abstract", due: "9:00 AM", tint: .destructive),
        .init(id: 2, title: "Review beta build cutlist", due: "10:30 AM", tint: .warning),
        .init(id: 3, title: "Coffee with Grace", due: "Noon", tint: .info),
        .init(id: 4, title: "Draft inference-hour outline", due: "2:00 PM", tint: .info),
        .init(id: 5, title: "Reply to Marcus", due: "3:30 PM", tint: .info),
        .init(id: 6, title: "Book flights for October", due: "5:00 PM", tint: .info),
        .init(id: 7, title: "Water the plants", due: "Evening", tint: .info),
    ]
}

// example: Long-press a card to reorder
private struct TaskBoard: View {
    @State private var tasks: [TaskItem] = .board

    var body: some View {
        IMReorderableCardList($tasks) { task in
            IMListCard {
                Text(task.title).font(.headline)
                IMTag(task.due, systemImage: "calendar", tint: task.tint)
            }
        }
        .frame(height: 420)
        .accessibilityHint("Long-press a card, then drag it.")
    }
}
// end example

// example: Title-only cards
private struct SimpleCards: View {
    @State private var names = ["Inbox", "Today", "Upcoming", "Someday"]

    var body: some View {
        IMReorderableCardList($names, id: \.self) { name in
            IMListCard {
                Text(name).font(.headline)
            }
        }
        .frame(height: 280)
        .accessibilityHint("Long-press a card, then drag it.")
    }
}
// end example

// example: Inside a scrolling page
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
                Text("Long-press a card, then drag it to change the order.")
                    .font(.footnote)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .padding(.horizontal, IMTheme.Spacing.lg)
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
// end example
