import SwiftUI
import iOSMtrls

struct LegacyIMListRowPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imListRow",
        section: .lists,
        title: "List Row",
        tileTitle: "Row",
        subtitle: "Flat list row",
        intro: "Flat row for vertical lists. Fills the available width with Surface.primary, no rounded corners, no shadow — meant to sit flush against neighboring rows. Composes a leading icon, a title (and optional subtitle), and a trailing accessory.",
        systemImage: "rectangle.grid.1x2"
    ) { LegacyIMListRowPage() }

    private let rows: [Row] = [
        .init(id: 1, title: "Title only",          subtitle: nil,                                  systemImage: "circle.fill",           tint: .accentColor, isSelected: false),
        .init(id: 2, title: "Title with subtitle", subtitle: "Longer secondary text",              systemImage: "star.fill",             tint: .yellow,      isSelected: false),
        .init(id: 3, title: "Selected row",        subtitle: "isSelected = true",                  systemImage: "checkmark.circle.fill", tint: .green,       isSelected: true),
        .init(id: 4, title: "Row after selected",  subtitle: "Shows the selection ring boundary",  systemImage: "circle.fill",           tint: .accentColor, isSelected: false),
    ]

    private let navRows: [Row] = [
        .init(id: 1, title: "Account",       subtitle: "jdennis@example.com",   systemImage: "person.crop.circle.fill", tint: .accentColor, isSelected: false),
        .init(id: 2, title: "Notifications", subtitle: "All sounds on",         systemImage: "bell.fill",               tint: .red,         isSelected: false),
        .init(id: 3, title: "Storage",       subtitle: "Downloads & cache",     systemImage: "internaldrive.fill",      tint: .indigo,      isSelected: false),
        .init(id: 4, title: "About",         subtitle: nil,                     systemImage: "info.circle.fill",        tint: .secondary,   isSelected: false),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Variants") {
                VStack(spacing: 0) {
                    ForEach(rows, id: \.id) { row in
                        IMListRow(
                            title: row.title,
                            subtitle: row.subtitle,
                            isSelected: row.isSelected,
                            leading: { Image(systemName: row.systemImage).foregroundStyle(row.tint) }
                        )
                    }
                }
            }

            legacyCatalogGroup(title: "With chevron") {
                VStack(spacing: 0) {
                    ForEach(navRows, id: \.id) { row in
                        IMListRow(
                            title: row.title,
                            subtitle: row.subtitle,
                            showsChevron: true,
                            leading: { Image(systemName: row.systemImage).foregroundStyle(row.tint) }
                        )
                    }
                }
            }
        }
    }

    private struct Row: Identifiable {
        let id: Int
        let title: String
        let subtitle: String?
        let systemImage: String
        let tint: Color
        let isSelected: Bool
    }
}

struct LegacyIMListCardPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imListCard",
        section: .lists,
        title: "List Card",
        tileTitle: "Card",
        subtitle: "Card-shaped list row",
        intro: "Card-shaped row primitive — sibling to IMListRow. Wraps content in .imCard() with .imBlock padding and a greedy width, so each card spans its container.",
        systemImage: "rectangle.on.rectangle"
    ) { LegacyIMListCardPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Variants") {
                VStack(spacing: IMTheme.Spacing.md) {
                    // Title + subtitle (note style)
                    IMListCard {
                        Text("Reasoning about reasoning")
                            .font(.headline)
                        Text("Notes on second-order metacognition.")
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }

                    // Title + body paragraph (article style)
                    IMListCard {
                        Text("Field survey wrapped early")
                            .font(.headline)
                        Text("The rain held off until evening, which gave the crew a clean window to finish the eastern fence line before the first drops landed.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // Title + metadata tags
                    IMListCard {
                        Text("Cache-warm policies")
                            .font(.headline)
                        HStack(spacing: IMTheme.Spacing.sm) {
                            IMTag("Draft")
                            IMTag("Infra", tint: .info)
                            IMTag("P2", tint: .warning)
                            Spacer()
                        }
                        .padding(.top, 2)
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "With action row") {
                IMListCard {
                    Text("Recompute Mercury trajectory")
                        .font(.headline)
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMCardButton(systemImage: "circle", accessibilityLabel: "Mark done") {}
                        IMTag("Mon", systemImage: "calendar", tint: .warning)
                        Spacer()
                        IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
                    }
                    .padding(.top, 2)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMReorderableRowListPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imReorderableRowList",
        section: .lists,
        title: "Reorderable Row List",
        tileTitle: "Reorder",
        subtitle: "Drag-to-reorder rows",
        intro: "SwiftUI List + .onMove for row-style content. Native iOS edit-mode UX: long-press anywhere to reorder, or drive an external Edit/Done button via the editMode binding.",
        systemImage: "line.3.horizontal"
    ) { LegacyIMReorderableRowListPage() }

    @State private var queue: [QueueItem] = [
        .init(id: 1, title: "Reasoning about reasoning",   show: "Latent Notes"),
        .init(id: 2, title: "Cache-warm policies",          show: "Distributed Diaries"),
        .init(id: 3, title: "What \"agentic\" really means", show: "Latent Notes"),
        .init(id: 4, title: "Long context vs. retrieval",   show: "Distributed Diaries"),
        .init(id: 5, title: "Speculative decoding, plain",  show: "The Inference Hour"),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                Text("Long-press a row, then drag to reorder.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .padding(.horizontal, IMTheme.Spacing.lg)
                IMReorderableRowList($queue) { item in
                    IMListRow(title: item.title, subtitle: item.show)
                }
                .frame(minHeight: 320)
            }
        }
    }

    private struct QueueItem: Identifiable {
        let id: Int
        let title: String
        let show: String
    }
}

struct LegacyIMReorderableCardListPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imReorderableCardList",
        section: .lists,
        title: "Reorderable Card List",
        tileTitle: "Move",
        subtitle: "Drag-to-reorder cards",
        intro: "UICollectionView-backed reorderable list for card-shaped content. Long-press lifts a card; neighbors animate to make room; cards never shift to accommodate chrome.",
        systemImage: "rectangle.stack"
    ) { LegacyIMReorderableCardListPage() }

    @State private var tasks: [TaskCardItem] = [
        .init(id: 1, title: "Draft inference-hour outline", due: "Today",  tint: .destructive),
        .init(id: 2, title: "Review beta build cutlist",    due: "Mon",    tint: .warning),
        .init(id: 3, title: "Coffee with Grace",            due: "Wed",    tint: .info),
        .init(id: 4, title: "Send conference abstract",     due: "Fri",    tint: .info),
        .init(id: 5, title: "Reply to Marcus",              due: "Aug 14", tint: .info),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                Text("Long-press a card, then drag to reorder.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .padding(.horizontal, IMTheme.Spacing.lg)
                IMReorderableCardList($tasks) { task in
                    IMListCard {
                        Text(task.title)
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HStack(spacing: IMTheme.Spacing.md) {
                            IMTag(task.due, systemImage: "calendar", tint: task.tint)
                            Spacer()
                        }
                        .padding(.top, 2)
                    }
                }
                .frame(minHeight: 420)
            }
        }
    }

    private struct TaskCardItem: Identifiable {
        let id: Int
        let title: String
        let due: String
        let tint: IMTagTint
    }
}

struct LegacyIMSwipeableRowPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imSwipeableRow",
        section: .lists,
        title: "Swipeable Row",
        tileTitle: "Swipe",
        subtitle: "Swipe to reveal actions",
        intro: "Wraps a flat list row with iOS-style trailing swipe actions. Drag a row left to reveal buttons behind the trailing edge; release past halfway (or flick) snaps it open, otherwise it springs shut. The primitive owns the drag, overdrag, and snap so IMListRow gets swipe without a List.",
        systemImage: "hand.draw"
    ) { LegacyIMSwipeableRowPage() }

    @State private var status = "Swipe a row left to reveal actions."

    private let messages: [Message] = [
        .init(id: 1, title: "Weekly digest",       subtitle: "3 new highlights",    systemImage: "envelope.fill",    tint: .accentColor),
        .init(id: 2, title: "Build succeeded",      subtitle: "iOSMtrls · 2m ago",   systemImage: "hammer.fill",      tint: .green),
        .init(id: 3, title: "Grace commented",      subtitle: "On \u{201C}Cache policies\u{201D}", systemImage: "bubble.left.fill", tint: .indigo),
        .init(id: 4, title: "Storage almost full",  subtitle: "1.2 GB remaining",    systemImage: "internaldrive.fill", tint: .orange),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                    .padding(.horizontal, IMTheme.Spacing.lg)

                VStack(spacing: 0) {
                    ForEach(messages) { message in
                        IMSwipeableRow(actions: [
                            IMSwipeAction("Archive", systemImage: "archivebox.fill", tint: .indigo) {
                                status = "Last action: Archived \u{201C}\(message.title)\u{201D}"
                            },
                            IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive) {
                                status = "Last action: Deleted \u{201C}\(message.title)\u{201D}"
                            },
                        ]) {
                            IMListRow(
                                title: message.title,
                                subtitle: message.subtitle,
                                leading: { Image(systemName: message.systemImage).foregroundStyle(message.tint) }
                            )
                        }
                    }
                }
            }
        }
    }

    private struct Message: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
        let systemImage: String
        let tint: Color
    }
}

enum LegacyListsPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyIMListRowPage.entry,
        LegacyIMReorderableRowListPage.entry,
        LegacyIMListCardPage.entry,
        LegacyIMReorderableCardListPage.entry,
        LegacyIMSwipeableRowPage.entry,
    ]
}
