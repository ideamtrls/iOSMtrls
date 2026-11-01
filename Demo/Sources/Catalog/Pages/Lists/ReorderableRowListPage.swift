import SwiftUI
import iOSMtrls

struct ReorderableRowListPage: View {
    static let entry = ComponentEntry(
        id: "reorderableRowList",
        category: .lists,
        title: "Reorderable Row List",
        summary: "Drag-to-reorder list of flat rows",
        systemImage: "line.3.horizontal",
        keywords: ["IMReorderableRowList", "reorder", "drag", "onMove", "editMode", "EditMode", "List", "rowInsets", "swipeActions", "IMSwipeAction", "swipe", "remove"],
        related: ["listRow", "reorderableCardList", "swipeableRow", "nowPlayingScene"]
    ) { ReorderableRowListPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            FlatLongPress()
        } card: {
            CardLongPress()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Long-press to reorder") {
                    FlatLongPress()
                } card: {
                    CardLongPress()
                }
                ExamplePair("Edit button") {
                    FlatEdit()
                } card: {
                    CardEdit()
                }
                ExamplePair("Swipe to remove") {
                    FlatSwipeToRemove()
                } card: {
                    CardSwipeToRemove()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("items", type: "Binding<[Item]>", "The ordered items. A committed move writes the new order back."),
        .init("id", type: "KeyPath<Item, ID>", "Stable identity per item. Omit it when `Item` is `Identifiable`."),
        .init("editMode", type: "Binding<EditMode>?", default: "nil", "Drives edit state from your own Edit/Done button. Omitted, state stays internal and a long press reorders with no handles."),
        .init("rowInsets", type: "EdgeInsets", default: "EdgeInsets()", "Insets around each row. Zero lets full-bleed rows touch the edges."),
        .init("actions", type: "(Item) -> [IMSwipeAction]", default: "{ _ in [] }", "Each row's trailing swipe actions, in visual order: the last sits at the trailing edge and runs on a full swipe when it's destructive. A destructive action's closure must remove its item from `items`. No actions, no swipe."),
        .init("content", type: "(Item) -> some View", "Builds one row. Pair it with `IMListRow`, not `IMListCard`."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Backed by SwiftUI's `List` with `.onMove`, so VoiceOver offers the system's move up and move down actions on each row. Swipe actions appear in the VoiceOver actions rotor. Rows read as their own content."),
        .dynamicType("Rows scale as `IMListRow` does; the list scrolls inside whatever frame you give it."),
        .reduceMotion("No custom motion. Lift and drop use the system's native reorder animation."),
    ]
}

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
        .init(id: 4, title: "Long context vs. retrieval", show: "Distributed Diaries"),
        .init(id: 5, title: "Speculative decoding, plain", show: "The Inference Hour"),
    ]
}

// example: Long-press to reorder / Flat
private struct FlatLongPress: View {
    @State private var queue: [Track] = .queue

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Long-press a row, then drag it.")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.sm)
            IMReorderableRowList($queue) { track in
                IMListRow(title: track.title, subtitle: track.show)
            }
            .frame(height: 340)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Long-press to reorder / Card
private struct CardLongPress: View {
    @State private var queue: [Track] = .queue

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Long-press a row, then drag it.")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.sm)
            IMReorderableRowList($queue) { track in
                IMListRow(title: track.title, subtitle: track.show)
            }
            .frame(height: 340)
        }
        .imCard()
    }
}
// end example

// example: Edit button / Flat
private struct FlatEdit: View {
    @State private var queue: [Track] = .queue
    @State private var editMode: EditMode = .inactive

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Tap Edit, then drag the handles.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                Spacer()
                Button(editMode.isEditing ? "Done" : "Edit") {
                    editMode = editMode.isEditing ? .inactive : .active
                }
                .buttonStyle(.imGhost)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.vertical, IMTheme.Spacing.sm)
            IMReorderableRowList($queue, editMode: $editMode) { track in
                IMListRow(title: track.title, subtitle: track.show)
            }
            .frame(height: 340)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Edit button / Card
private struct CardEdit: View {
    @State private var queue: [Track] = .queue
    @State private var editMode: EditMode = .inactive

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Tap Edit, then drag the handles.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                Spacer()
                Button(editMode.isEditing ? "Done" : "Edit") {
                    editMode = editMode.isEditing ? .inactive : .active
                }
                .buttonStyle(.imGhost)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.vertical, IMTheme.Spacing.sm)
            IMReorderableRowList($queue, editMode: $editMode) { track in
                IMListRow(title: track.title, subtitle: track.show)
            }
            .frame(height: 340)
        }
        .imCard()
    }
}
// end example

// example: Swipe to remove / Flat
private struct FlatSwipeToRemove: View {
    @State private var queue: [Track] = .queue

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Swipe a row left to remove it.")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.sm)
            IMReorderableRowList($queue, actions: { track in
                [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
                    queue.removeAll { $0.id == track.id }
                }]
            }) { track in
                IMListRow(title: track.title, subtitle: track.show)
            }
            .frame(height: 340)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Swipe to remove / Card
private struct CardSwipeToRemove: View {
    @State private var queue: [Track] = .queue

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Swipe a row left to remove it.")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.sm)
            IMReorderableRowList($queue, actions: { track in
                [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
                    queue.removeAll { $0.id == track.id }
                }]
            }) { track in
                IMListRow(title: track.title, subtitle: track.show)
            }
            .frame(height: 340)
        }
        .imCard()
    }
}
// end example
