import SwiftUI
import iOSMtrls

struct ArtBackdropPage: View {
    static let entry = ComponentEntry(
        id: "artBackdrop",
        category: .dataDisplay,
        title: "Art Backdrop",
        summary: "Heavy, saturated blur of art behind a screen",
        systemImage: "photo.artframe",
        keywords: ["imArtBackdrop", "imArtText", "imPageBackdrop", "page backdrop", "crossfading", "blur", "saturation", "wash", "cover", "album", "artwork", "backdrop"]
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
    let seed: String
    let title: String
    let detail: String

    var coverURL: URL? { catalogPhoto(seed, 600) }
}

private let albums = [
    Album(seed: "orchard", title: "Orchard", detail: "Field Notes · 9 songs · 38 min"),
    Album(seed: "cobalt", title: "Cobalt", detail: "Field Notes · 11 songs · 44 min"),
]

/// A cover behind its own art: the backdrop dissolves when the album changes.
private struct CoverBackdrop: View {
    @State private var album = albums[0]

    var body: some View {
        ZStack {
            IMRemoteImage(url: album.coverURL, cornerRadius: 0)
                .imArtBackdrop(crossfading: album.seed)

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
                // The art is washed dark in both modes, like its white text,
                // so the control takes its dark look: light labels on a dark
                // track stay legible over the art in light mode too.
                .environment(\.colorScheme, .dark)
            }
            .padding(IMTheme.Spacing.lg)
        }
        .frame(height: 340)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}

/// The Preview: one cover behind an art-text title.
private struct PreviewArt: View {
    var body: some View {
        ZStack {
            IMRemoteImage(
                url: catalogPhoto("cobalt", 600),
                cornerRadius: 0
            )
            .imArtBackdrop()

            VStack(spacing: IMTheme.Spacing.xs) {
                Text("Cobalt")
                    .font(.title3.bold())
                Text("Field Notes · 9 songs · 38 min")
                    .font(.footnote.weight(.medium))
            }
            .imArtText()
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}
