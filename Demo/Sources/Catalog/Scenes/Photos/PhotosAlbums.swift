import SwiftUI
import iOSMtrls

/// Edge length of an album-card cover image.
private let photosAlbumCoverSize: CGFloat = 140

/// The Albums screen: a 2-column grid of album cards, each opening its album
/// panel. Empty albums show a muted glyph cover.
struct PhotosAlbumsView: View {
    let albums: [PhotoAlbum]
    let coverPhoto: (PhotoAlbum) -> PhotoItem?
    let onOpen: (UUID) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Albums")
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.md), count: 2),
                    spacing: IMTheme.Spacing.md
                ) {
                    ForEach(albums) { album in
                        albumCard(album)
                    }
                }
            }
            .padding(IMTheme.Spacing.lg)
            .padding(.bottom, photosFabClearance)
        }
    }

    private func albumCard(_ album: PhotoAlbum) -> some View {
        Button {
            onOpen(album.id)
        } label: {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                albumCover(cover: coverPhoto(album))
                Text(album.name)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(photoCount(album.photoIDs.count))
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: EdgeInsets(
                top: IMTheme.Spacing.md, leading: IMTheme.Spacing.md,
                bottom: IMTheme.Spacing.md, trailing: IMTheme.Spacing.md
            ))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(album.name), \(photoCount(album.photoIDs.count))")
    }

    /// One `IMRemoteImage` covers both cases: a cover thumbnail when the album
    /// has one, or the muted glyph placeholder (its `nil`-url fallback) when it
    /// doesn't.
    private func albumCover(cover: PhotoItem?) -> some View {
        IMRemoteImage(
            url: cover?.thumbURL,
            size: photosAlbumCoverSize,
            cornerRadius: IMTheme.Radius.md,
            fallbackSystemImage: "rectangle.stack"
        )
    }
}

/// The grid inside an opened album panel, with a per-album empty state.
struct AlbumGridView: View {
    let photos: [PhotoItem]
    let emptyTitle: String
    let emptyGlyph: String
    let emptyDescription: String?
    let onTap: (PhotoItem) -> Void

    var body: some View {
        if photos.isEmpty {
            IMEmptyState(
                emptyTitle,
                systemImage: emptyGlyph,
                description: emptyDescription
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                PhotoGrid(photos: photos, onTap: onTap)
                    .padding(IMTheme.Spacing.lg)
                    .padding(.bottom, photosFabClearance)
            }
        }
    }
}
