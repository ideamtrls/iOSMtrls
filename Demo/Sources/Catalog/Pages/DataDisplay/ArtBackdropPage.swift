import SwiftUI
import iOSMtrls

struct ArtBackdropPage: View {
    static let entry = ComponentEntry(
        id: "artBackdrop",
        category: .dataDisplay,
        title: "Art Backdrop",
        summary: "Art behind a screen, light in light mode and dark in dark",
        systemImage: "photo.artframe",
        keywords: ["imArtBackdrop", "imArtText", "art tone", "page backdrop", "crossfading", "blur", "saturation", "wash", "light mode", "dark mode", "cover", "album", "artwork", "backdrop", "tone", "unwashed", "solid"]
    ) { ArtBackdropPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            PreviewArt()
        } loaded: {
            VStack(spacing: IMTheme.Spacing.lg) {
                CoverBackdrop()

                UnwashedBackdrop()
            }
        }
    }

}

/// An album: its cover a photo, or a solid color at one of the art's
/// extremes.
private struct Album: Hashable {
    let title: String
    let detail: String
    var photo: CatalogPhoto?
    var solid: Color?

    var coverURL: URL? { photo.flatMap { catalogPhoto($0, 600) } }

    /// The cover at any size: the solid color, or the photo filling it.
    @ViewBuilder var picture: some View {
        if let solid {
            solid
        } else {
            IMRemoteImage(url: coverURL, cornerRadius: 0) { Color.clear }
        }
    }
}

/// Two photos, then an all-white and an all-black cover, the extremes the
/// wash is tuned for.
private let albums = [
    Album(title: "Orchard", detail: "Field Notes · 9 songs · 38 min", photo: .orchard),
    Album(title: "Cobalt", detail: "Field Notes · 11 songs · 44 min", photo: .cobalt),
    Album(title: "Snow", detail: "All white · 1 song · 3 min", solid: .white),
    Album(title: "Ink", detail: "All black · 1 song · 3 min", solid: .black),
]

/// A cover behind its own art: the backdrop dissolves when the album changes.
/// The control and the text keep the mode's look over every cover, the white
/// and the black one included.
private struct CoverBackdrop: View {
    @State private var album = albums[0]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            album.picture
                .frame(width: 120, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous))

            ArtTitle(title: album.title, detail: album.detail)

            IMSegmentedControl(
                selection: $album,
                options: albums.map { IMSegmentedControl.Option(label: $0.title, value: $0) }
            )
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .frame(height: 340)
        .imArtBackdrop(crossfading: album) {
            album.picture
        }
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}

/// The black cover with no wash, in both modes: dark art, so its backdrop
/// says so, and the art text on it is white even in light mode.
private struct UnwashedBackdrop: View {
    var body: some View {
        ArtTitle(title: "Unwashed", detail: "The art as it is, its tone given: dark")
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, minHeight: 160)
            .imArtBackdrop(lightWash: 0, darkWash: 0, tone: .dark) {
                Color.black
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}

/// An album's title over its details, in art text.
private struct ArtTitle: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xs) {
            Text(title)
                .font(.title3.bold())
            Text(detail)
                .font(.footnote.weight(.medium))
        }
        .multilineTextAlignment(.center)
        .imArtText()
    }
}

/// The Preview: an art-text title over a bright picture and over a deep
/// one. The wash keeps both light in light mode and dark in
/// dark mode, and the text follows.
private struct PreviewArt: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            sample("Pastel", detail: "Burano", url: commonsPhoto("Houses of Burano painted with complementary colours.jpg"))
            sample("Blue Hour", detail: "Islamabad", url: commonsPhoto("Blue Hour at Pakistan Monument.jpg"))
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
