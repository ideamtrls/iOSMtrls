import SwiftUI
import iOSMtrls

struct ArtThumbnailPage: View {
    static let entry = ComponentEntry(
        id: "artThumbnail",
        category: .dataDisplay,
        title: "Art Thumbnail",
        summary: "Square row art with a placeholder glyph",
        systemImage: "photo.on.rectangle",
        keywords: ["IMArtThumbnail", "artwork", "cover", "album", "thumbnail", "track", "placeholder"]
    ) { ArtThumbnailPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewArtThumbnail()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            RecentTracks()
        }
    }
}

private struct PreviewArtThumbnail: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        IMArtThumbnail(url: CatalogArt.mountain.url(for: colorScheme))
    }
}

private struct RecentTrack: Identifiable {
    let id: String
    let title: String
    let artist: String
    let art: CatalogArt?
}

private let recentTracks = [
    RecentTrack(id: "peaks", title: "Above the Treeline", artist: "The Low Tides", art: .peaks),
    RecentTrack(id: "forest", title: "Evening Light", artist: "Marigold", art: .forest),
    RecentTrack(id: "garden", title: "First Snow", artist: "Neon Atlas", art: .garden),
    RecentTrack(id: "demo", title: "Untitled Demo", artist: "Voice Memo", art: nil),
]

private struct RecentTracks: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            ForEach(recentTracks) { track in
                if track.id != recentTracks.first?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
                IMListRow(title: track.title, subtitle: track.artist, leading: {
                    IMArtThumbnail(url: track.art?.url(for: colorScheme), fallbackSystemImage: "music.note")
                })
            }
        }
        .imCard()
    }
}
