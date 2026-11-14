import SwiftUI
import iOSMtrls

struct ArtBackdropPage: View {
    static let entry = ComponentEntry(
        id: "artBackdrop",
        category: .dataDisplay,
        title: "Art Backdrop",
        summary: "Art behind a screen, light in light mode and dark in dark",
        systemImage: "photo.artframe",
        keywords: ["imArtBackdrop", "imArtText", "art tone", "page backdrop", "crossfading", "blur", "saturation", "wash", "light mode", "dark mode", "cover", "album", "artwork", "backdrop"]
    ) { ArtBackdropPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            PreviewArt()
        } loaded: {
            CoverBackdrop()
        }
    }

}

private struct Album: Hashable {
    let photo: CatalogPhoto
    let title: String
    let detail: String

    var coverURL: URL? { catalogPhoto(photo, 600) }
}

private let albums = [
    Album(photo: .orchard, title: "Orchard", detail: "Field Notes · 9 songs · 38 min"),
    Album(photo: .cobalt, title: "Cobalt", detail: "Field Notes · 11 songs · 44 min"),
]

/// A cover behind its own art: the backdrop dissolves when the album changes.
private struct CoverBackdrop: View {
    @State private var album = albums[0]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMRemoteImage(url: album.coverURL, size: 120, cornerRadius: IMTheme.Radius.md)

            VStack(spacing: IMTheme.Spacing.xs) {
                Text(album.title)
                    .font(.title3.bold())
                Text(album.detail)
                    .font(.footnote.weight(.medium))
            }
            .imArtText()

            IMSegmentedControl(
                selection: $album,
                options: [
                    .init(label: albums[0].title, value: albums[0]),
                    .init(label: albums[1].title, value: albums[1]),
                ]
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .frame(height: 340)
        .imArtBackdrop(crossfading: album.photo) {
            IMRemoteImage(url: album.coverURL, cornerRadius: 0) { Color.clear }
        }
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}

/// The Preview: an art-text title over a mostly white picture and over a
/// mostly black one. The wash keeps both light in light mode and dark in
/// dark mode, and the text follows.
private struct PreviewArt: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            sample("Snow", detail: "Ftan, Scuol", url: commonsPhoto("Snowy Landscape - Ftan, Scuol.jpg"))
            sample("Night", detail: "New York City", url: commonsPhoto("New-York-City-night-skyline-September-2014.jpg"))
        }
    }

    private func sample(_ title: String, detail: String, url: URL?) -> some View {
        VStack(spacing: IMTheme.Spacing.xs) {
            Text(title)
                .font(.title3.bold())
            Text(detail)
                .font(.footnote.weight(.medium))
        }
        .imArtText()
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .imArtBackdrop(url: url, blur: 60)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}
