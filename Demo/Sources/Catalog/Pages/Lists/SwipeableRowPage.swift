import SwiftUI
import iOSMtrls

struct SwipeableRowPage: View {
    static let entry = ComponentEntry(
        id: "swipeableRow",
        category: .lists,
        title: "Swipeable Row",
        summary: "Trailing swipe actions for any row",
        systemImage: "hand.draw",
        keywords: ["IMSwipeableRow", "IMSwipeAction", "swipeActions", "swipe", "isOpen", "delete", "archive"],
        related: ["listRow", "reorderableRowList", "listCard", "socialScene"]
    ) { SwipeableRowPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewRow()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewRow()
                .imCard()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Single action") {
                    FlatSingleAction()
                } card: {
                    CardSingleAction()
                }
                ExamplePair("Archive and delete") {
                    FlatArchiveDelete()
                } card: {
                    CardArchiveDelete()
                }
                ExamplePair("Stacked rows") {
                    FlatStacked()
                } card: {
                    CardStacked()
                }
                ExamplePair("Observing open state") {
                    FlatObserved()
                } card: {
                    CardObserved()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("actions", type: "[IMSwipeAction]", "Buttons behind the row, in visual order: the first sits closest to the row, the last at the trailing edge. Empty adds no gesture."),
        .init("isOpen", type: "Binding<Bool>?", default: "nil", "Reads or forces the open state from outside. Omitted, the row tracks it internally."),
        .init("content", type: "() -> some View", "The row to wrap, usually an `IMListRow`."),
        .init("IMSwipeAction.title", type: "String", "The unlabeled first argument: the verb under the glyph, also the VoiceOver action name."),
        .init("IMSwipeAction.systemImage", type: "String", "SF Symbol shown above the title."),
        .init("IMSwipeAction.role", type: "IMSwipeAction.Role", default: ".normal", "`.destructive` fills with the destructive tint; `.normal` uses gray unless `tint` is set."),
        .init("IMSwipeAction.tint", type: "Color?", default: "nil", "Fill color that overrides the role's default."),
        .init("IMSwipeAction.action", type: "@MainActor () -> Void", "Runs after the row closes when the button is tapped."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Each action is exposed as a VoiceOver custom action named by its title, so the swipe isn't required. The closed tray is hidden from the reading order."),
        .dynamicType("Action buttons are a fixed width and don't scale; the row itself grows with its content."),
        .touchTarget("Each action button is 74 pt wide and as tall as the row."),
        .reduceMotion("Dragging still follows the finger 1:1. The snap-open and snap-shut spring softens to a short fade."),
    ]
}

// Stand-ins for your own actions.
private func archive() {}
private func delete() {}
private func flag() {}

private struct Message: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
}

private struct PreviewRow: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Swipe the row left to reveal its actions.")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.sm)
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
}

// example: Single action / Flat
private struct FlatSingleAction: View {
    var body: some View {
        IMSwipeableRow(actions: [
            IMSwipeAction("Flag", systemImage: "flag.fill", tint: IMTheme.Semantic.warning, action: flag),
        ]) {
            IMListRow(title: "Build succeeded", subtitle: "iOSMtrls · 2m ago")
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Single action / Card
private struct CardSingleAction: View {
    var body: some View {
        IMSwipeableRow(actions: [
            IMSwipeAction("Flag", systemImage: "flag.fill", tint: IMTheme.Semantic.warning, action: flag),
        ]) {
            IMListRow(title: "Build succeeded", subtitle: "iOSMtrls · 2m ago")
        }
        .imCard()
    }
}
// end example

// example: Archive and delete / Flat
private struct FlatArchiveDelete: View {
    var body: some View {
        IMSwipeableRow(actions: [
            IMSwipeAction("Archive", systemImage: "archivebox.fill", tint: IMTheme.Semantic.info, action: archive),
            IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete),
        ]) {
            IMListRow(title: "Grace commented", subtitle: "On \u{201C}Cache policies\u{201D}")
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Archive and delete / Card
private struct CardArchiveDelete: View {
    var body: some View {
        IMSwipeableRow(actions: [
            IMSwipeAction("Archive", systemImage: "archivebox.fill", tint: IMTheme.Semantic.info, action: archive),
            IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete),
        ]) {
            IMListRow(title: "Grace commented", subtitle: "On \u{201C}Cache policies\u{201D}")
        }
        .imCard()
    }
}
// end example

// example: Stacked rows / Flat
private struct FlatStacked: View {
    private let messages: [Message] = [
        .init(id: 1, title: "Weekly digest", subtitle: "3 new highlights"),
        .init(id: 2, title: "Build succeeded", subtitle: "iOSMtrls · 2m ago"),
        .init(id: 3, title: "Storage almost full", subtitle: "1.2 GB remaining"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(messages) { message in
                IMSwipeableRow(actions: [
                    IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete),
                ]) {
                    IMListRow(title: message.title, subtitle: message.subtitle)
                }
                if message.id != messages.last?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
            }
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Stacked rows / Card
private struct CardStacked: View {
    private let messages: [Message] = [
        .init(id: 1, title: "Weekly digest", subtitle: "3 new highlights"),
        .init(id: 2, title: "Build succeeded", subtitle: "iOSMtrls · 2m ago"),
        .init(id: 3, title: "Storage almost full", subtitle: "1.2 GB remaining"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(messages) { message in
                IMSwipeableRow(actions: [
                    IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete),
                ]) {
                    IMListRow(title: message.title, subtitle: message.subtitle)
                }
                if message.id != messages.last?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
            }
        }
        .imCard()
    }
}
// end example

// example: Observing open state / Flat
private struct FlatObserved: View {
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 0) {
            Text(isOpen ? "Open" : "Closed")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.sm)
            IMSwipeableRow(
                actions: [IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete)],
                isOpen: $isOpen
            ) {
                IMListRow(title: "Storage almost full", subtitle: "1.2 GB remaining")
            }
            Button("Close") { isOpen = false }
                .buttonStyle(.imGhost)
                .disabled(!isOpen)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Observing open state / Card
private struct CardObserved: View {
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 0) {
            Text(isOpen ? "Open" : "Closed")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.sm)
            IMSwipeableRow(
                actions: [IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive, action: delete)],
                isOpen: $isOpen
            ) {
                IMListRow(title: "Storage almost full", subtitle: "1.2 GB remaining")
            }
            Button("Close") { isOpen = false }
                .buttonStyle(.imGhost)
                .disabled(!isOpen)
        }
        .imCard()
    }
}
// end example
