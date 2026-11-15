import SwiftUI
import iOSMtrls

struct ReorderableRowListPage: View {
    static let entry = ComponentEntry(
        id: "reorderableRowList",
        category: .lists,
        title: "Reorderable Row List",
        summary: "Drag-to-reorder list of flat rows",
        systemImage: "line.3.horizontal",
        keywords: ["IMReorderableRowList", "reorder", "drag", "onMove", "grip", "editMode", "EditMode", "List", "rowInsets", "swipeActions", "IMSwipeAction", "swipe", "remove", "scrollDisabled", "page", "frosted", "imArtRow", "art"]
    ) { ReorderableRowListPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed, loadedLayout: .wide) {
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
    var art: CatalogArt = .mountain
}

private extension [Track] {
    static let queue: [Track] = [
        .init(id: 1, title: "Reasoning about reasoning", show: "Latent Notes"),
        .init(id: 2, title: "Cache-warm policies", show: "Distributed Diaries"),
        .init(id: 3, title: "What \"agentic\" really means", show: "Latent Notes"),
    ]

    static let upNext: [Track] = [
        .init(id: 1, title: "Reasoning about reasoning", show: "Latent Notes", art: .peaks),
        .init(id: 2, title: "Cache-warm policies", show: "Distributed Diaries", art: .forest),
        .init(id: 3, title: "What \"agentic\" really means", show: "Latent Notes", art: .garden),
        .init(id: 4, title: "Shipping on a Friday", show: "Distributed Diaries", art: .valley),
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

/// Scrolling off, the list is the page's own content: its rows sit in a
/// frosted card, each on its episode's art. Drag a row by its grip; each
/// row swipes to Favorite or Remove.
private struct EditableQueue: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var queue: [Track] = .upNext

    var body: some View {
        IMReorderableRowList($queue, actions: { track in
            [
                IMSwipeAction("Favorite", systemImage: "star.fill", tint: IMTheme.Semantic.warning, action: favorite),
                IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
                    queue.removeAll { $0.id == track.id }
                },
            ]
        }) { track in
            let art = track.art.url(for: colorScheme)
            IMListRow(title: track.title, subtitle: track.show, leading: {
                IMArtThumbnail(url: art, fallbackSystemImage: "waveform")
            })
            .imArtRow(url: art)
        }
        .scrollDisabled(true)
        .imCard(padding: EdgeInsets())
        .imTokens { $0.surfaceFill = .frosted }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .padding(.vertical, IMTheme.Spacing.xl)
        // The art stays in the demo's band of the page.
        .imArtRows()
        .clipped()
    }
}
