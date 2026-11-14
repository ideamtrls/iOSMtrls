import SwiftUI
import iOSMtrls

struct ArtCardPage: View {
    static let entry = ComponentEntry(
        id: "artCard",
        category: .dataDisplay,
        title: "Art Card",
        summary: "Album or artist art as an elevated card",
        systemImage: "square.stack",
        keywords: ["IMArtCard", "artwork", "cover", "album", "artist", "elevation", "aspect ratio"]
    ) { ArtCardPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            PreviewArtCard()
        } loaded: {
            ArtistShelf()
        }
    }
}

private struct PreviewArtCard: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        IMArtCard(url: CatalogArt.mountain.url(for: colorScheme))
            .frame(width: 160)
    }
}

/// An artist's photo in its own 3:2 shape over two of their albums, square,
/// side by side.
private struct ArtistShelf: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMArtCard(url: commonsPhoto("Vladimir Cetkar prforming at Blue Note Jazz Club, NYC.jpg"), aspectRatio: 3 / 2)
            HStack(spacing: IMTheme.Spacing.md) {
                IMArtCard(url: CatalogArt.valley.url(for: colorScheme))
                IMArtCard(url: CatalogArt.forest.url(for: colorScheme))
            }
        }
    }
}
