import SwiftUI
import iOSMtrls

struct ArtRowsPage: View {
    static let entry = ComponentEntry(
        id: "artRows",
        category: .dataDisplay,
        title: "Art Rows",
        summary: "Each row on its own art, blending down the page",
        systemImage: "rectangle.stack",
        keywords: ["imArtRows", "imArtRow", "art rows", "LazyVStack", "lazy", "feed", "episodes", "podcast", "cover", "blend", "wash", "long list"]
    ) { ArtRowsPage() }

    var body: some View {
        ComponentPage(Self.entry, loadedLayout: .fill) {
            EpisodeFeed()
                .frame(height: 560)
        }
    }
}

private struct Show {
    let name: String
    let art: CatalogArt
}

private let shows = [
    Show(name: "Latent Notes", art: .peaks),
    Show(name: "Distributed Diaries", art: .forest),
    Show(name: "Field Recordings", art: .winter),
    Show(name: "The Long Build", art: .valley),
    Show(name: "Small Hours", art: .mountain),
]

private let topics = [
    "Reasoning about reasoning", "Cache-warm policies", "Shipping on a Friday", "The quiet refactor",
    "What the logs remember", "Designing for one hand", "A year of small releases", "Naming things, again",
    "When the tests lie", "Latency you can feel", "The second draft", "Reading old code",
]

private struct Episode: Identifiable {
    let id: Int
    let title: String
    let show: Show
}

/// Every episode, newest first: 240 of them.
private let episodes: [Episode] = (0..<240).map { index in
    let number = 240 - index
    return Episode(id: number, title: "\(number). \(topics[index % topics.count])", show: shows[index % shows.count])
}

/// A feed of every episode in a lazy stack: only the rows near the screen
/// exist, and each sits on its show's art, blending into the next.
private struct EpisodeFeed: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(episodes) { episode in
                    let art = episode.show.art.url(for: colorScheme)
                    VStack(spacing: 0) {
                        if episode.id != episodes.first?.id {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                        EpisodeRow(episode: episode, art: art)
                    }
                    .imArtRow(url: art)
                }
            }
            .imArtRows()
        }
    }
}

/// An episode's row, straight on its art: the show's art, the episode's
/// title over the show's name.
private struct EpisodeRow: View {
    let episode: Episode
    let art: URL?

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMArtThumbnail(url: art, fallbackSystemImage: "waveform")
            VStack(alignment: .leading, spacing: 2) {
                Text(episode.title)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(episode.show.name)
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imRowPadding()
    }
}
