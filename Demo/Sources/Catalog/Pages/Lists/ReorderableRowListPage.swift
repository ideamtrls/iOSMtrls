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
            VStack(spacing: IMTheme.Spacing.xl) {
                EditableQueue()

                FullQueue()
            }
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
        .init(id: 3, title: "What “agentic” really means", show: "Latent Notes"),
    ]

    static let upNext: [Track] = [
        .init(id: 1, title: "Reasoning about reasoning", show: "Latent Notes", art: .peaks),
        .init(id: 2, title: "Cache-warm policies", show: "Distributed Diaries", art: .forest),
        .init(id: 3, title: "What “agentic” really means", show: "Latent Notes", art: .garden),
        .init(id: 4, title: "Shipping on a Friday", show: "Distributed Diaries", art: .valley),
    ]

    static let allEpisodes: [Track] = upNext + [
        .init(id: 5, title: "Tokens all the way down", show: "Latent Notes"),
        .init(id: 6, title: "The quorum that wasn’t", show: "Distributed Diaries"),
        .init(id: 7, title: "Evals before vibes", show: "Latent Notes"),
        .init(id: 8, title: "Retries, with feeling", show: "Distributed Diaries"),
    ]
}

/// The swipes every queue row offers: Favorite, then Remove, which takes the
/// row out of `queue`.
@MainActor private func queueActions(_ track: Track, in queue: Binding<[Track]>) -> [IMSwipeAction] {
    [
        IMSwipeAction("Favorite", systemImage: "star.fill", tint: IMTheme.Semantic.warning, action: favorite),
        IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
            queue.wrappedValue.removeAll { $0.id == track.id }
        },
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
/// frosted card over a photo, each with its episode's art. Drag a row by its
/// grip; each row swipes to Favorite or Remove.
private struct EditableQueue: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var queue: [Track] = .upNext

    var body: some View {
        FrostedOverArt(art: .mountain) {
            IMReorderableRowList($queue, actions: { track in queueActions(track, in: $queue) }) { track in
                IMListRow(title: track.title, subtitle: track.show, leading: {
                    IMArtThumbnail(url: track.art.url(for: colorScheme), fallbackSystemImage: "waveform")
                })
            }
            .scrollDisabled(true)
            .imCard(padding: EdgeInsets())
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

/// Every episode in the queue, in a solid card: each row leads with the
/// episode glyph and offers the same swipes.
private struct FullQueue: View {
    @State private var queue: [Track] = .allEpisodes

    var body: some View {
        IMReorderableRowList($queue, actions: { track in queueActions(track, in: $queue) }) { track in
            IMListRow(title: track.title, subtitle: track.show, leading: {
                Image(systemName: "waveform")
                    .foregroundStyle(IMTheme.Semantic.info)
                    .frame(width: 28)
            })
        }
        .scrollDisabled(true)
        .imCard(padding: EdgeInsets())
        .padding(.horizontal, IMTheme.Spacing.lg)
    }
}
