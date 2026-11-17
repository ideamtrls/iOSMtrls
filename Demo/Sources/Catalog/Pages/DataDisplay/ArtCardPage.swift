import SwiftUI
import iOSMtrls

struct ArtCardPage: View {
    static let entry = ComponentEntry(
        id: "artCard",
        category: .dataDisplay,
        title: "Art Card",
        summary: "Album or artist art as an elevated card",
        systemImage: "square.stack",
        keywords: ["IMArtCard", "artwork", "cover", "album", "artist", "elevation", "aspect ratio", "imArtBackdrop", "album header"]
    ) { ArtCardPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            PreviewArtCard()
        } loaded: {
            AlbumHeader()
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

private let orchardCover = catalogPhoto(.orchard, 600)

/// The top of an album's page: its cover as an art card over its own art,
/// its title and details under it.
private struct AlbumHeader: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMArtCard(url: orchardCover)
                .frame(width: 200)

            VStack(spacing: IMTheme.Spacing.xs) {
                Text("Orchard")
                    .font(.title3.bold())
                Text("Field Notes · 9 songs · 38 min")
                    .font(.footnote.weight(.medium))
            }
            .multilineTextAlignment(.center)
            .imArtText()
        }
        .padding(IMTheme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .imArtBackdrop(url: orchardCover)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}
