import SwiftUI
import iOSMtrls

/// Browsing surfaces for the Gallery scene: the month-grouped library grid
/// (with its shimmering loading twin), the album-cards screen, and the grid
/// shown inside an opened album. All views here are pure — state lives on
/// `GalleryScene` and arrives via values and closures.

/// Bottom padding that keeps a scroll view's last row clear of the FAB, derived
/// from the FAB's own footprint (its diameter plus one `xxl` gap). The same
/// value doubles as the select-mode FAB raise in `GalleryScene`, lifting the
/// button above the batch toolbar — both are "clear the FAB region" distances.
@MainActor let galleryFabClearance: CGFloat = IMFloatingActionButton.diameter + IMTheme.Spacing.xxl

/// Edge length of a library / album grid thumbnail.
private let galleryThumbSize: CGFloat = 120

/// Edge length of an album-card cover image.
private let galleryAlbumCoverSize: CGFloat = 140

/// Number of shimmering tiles the loading twin shows.
private let gallerySkeletonTileCount = 12

/// Shared 3-column thumbnail grid. In select mode taps toggle selection and
/// selected thumbnails carry a checkmark; otherwise taps open detail.
struct GalleryPhotoGrid: View {
    let photos: [GalleryPhoto]
    var isSelecting: Bool = false
    var selectedIDs: Set<Int> = []
    let onTap: (GalleryPhoto) -> Void

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.sm), count: 3),
            spacing: IMTheme.Spacing.sm
        ) {
            ForEach(photos) { photo in
                Button {
                    onTap(photo)
                } label: {
                    IMRemoteImage(
                        url: photo.thumbURL,
                        size: galleryThumbSize,
                        cornerRadius: IMTheme.Radius.md,
                        fallback: {
                            IMSkeleton.rect(width: galleryThumbSize, height: galleryThumbSize, cornerRadius: IMTheme.Radius.md)
                        }
                    )
                    .imSelectionCheck(isSelecting && selectedIDs.contains(photo.id))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(photo.title)
            }
        }
    }
}

/// The Library screen: page header + photo count, month-grouped grid,
/// shimmering loading twin, empty state when the library empties.
struct GalleryLibraryView: View {
    let photos: [GalleryPhoto]
    let isLoading: Bool
    let isSelecting: Bool
    let selectedIDs: Set<Int>
    let onTap: (GalleryPhoto) -> Void
    let onRefresh: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                    IMPageHeader("Library")
                    if !isLoading && !photos.isEmpty {
                        Text(galleryPhotoCount(photos.count))
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }

                if isLoading {
                    loadingTwin
                } else if photos.isEmpty {
                    IMEmptyState(
                        title: "No photos",
                        systemImage: "photo.on.rectangle",
                        description: "Photos you add appear here."
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, IMTheme.Spacing.xxl)
                } else {
                    ForEach(galleryMonths, id: \.self) { month in
                        let monthPhotos = photos.filter { $0.month == month }
                        if !monthPhotos.isEmpty {
                            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                                IMSectionHeader(month)
                                GalleryPhotoGrid(
                                    photos: monthPhotos,
                                    isSelecting: isSelecting,
                                    selectedIDs: selectedIDs,
                                    onTap: onTap
                                )
                            }
                        }
                    }
                }
            }
            .padding(IMTheme.Spacing.lg)
            .padding(.bottom, galleryFabClearance)
        }
        .refreshable { onRefresh() }
    }

    /// Loading twin: the real section-header-over-grid layout rendered from the
    /// first month's photos, redacted and shimmered. Reusing the finished layout
    /// (rather than a hand-maintained skeleton) keeps the placeholder in step
    /// with the grid and preloads those thumbnails while the shimmer runs.
    private var loadingTwin: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMSectionHeader(galleryMonths[0])
            GalleryPhotoGrid(photos: Array(photos.prefix(gallerySkeletonTileCount)), onTap: { _ in })
        }
        .redacted(reason: .placeholder)
        .imShimmer()
    }
}

/// The Albums screen: a 2-column grid of album cards — Favorites (derived)
/// first, then the manual albums. Empty albums show a muted glyph cover. In
/// select mode a manual card's tap toggles its membership in `selectedNames`
/// (a top-trailing checkmark marks the chosen ones, matching the photo grid)
/// instead of opening it; the derived Favorites card can't be deleted, so it
/// dims and ignores taps while selecting.
struct GalleryAlbumsView: View {
    let favorites: [GalleryPhoto]
    let albums: [GalleryAlbum]
    var isSelecting: Bool = false
    var selectedNames: Set<String> = []
    let coverPhoto: (GalleryAlbum) -> GalleryPhoto?
    let onOpen: (String) -> Void
    var onToggleSelect: (String) -> Void = { _ in }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Albums")
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.md), count: 2),
                    spacing: IMTheme.Spacing.md
                ) {
                    albumCard(name: "Favorites", count: favorites.count, cover: favorites.first, glyph: "heart", isFavorites: true)
                    ForEach(albums) { album in
                        albumCard(
                            name: album.name,
                            count: album.photoIDs.count,
                            cover: coverPhoto(album),
                            glyph: "rectangle.stack",
                            isFavorites: false
                        )
                    }
                }
            }
            .padding(IMTheme.Spacing.lg)
            .padding(.bottom, galleryFabClearance)
        }
    }

    private func albumCard(name: String, count: Int, cover: GalleryPhoto?, glyph: String, isFavorites: Bool) -> some View {
        // Favorites is derived and cannot be deleted, so while selecting it
        // dims and its taps do nothing; manual cards toggle selection while
        // selecting and open otherwise.
        let dimmed = isFavorites && isSelecting
        let showCheck = isSelecting && !isFavorites && selectedNames.contains(name)
        return Button {
            guard !dimmed else { return }
            if isSelecting {
                onToggleSelect(name)
            } else {
                onOpen(name)
            }
        } label: {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                albumCover(cover: cover, glyph: glyph)
                    .imSelectionCheck(showCheck)
                Text(name)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(galleryPhotoCount(count))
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
        .opacity(dimmed ? 0.4 : 1)
        .accessibilityLabel("\(name), \(galleryPhotoCount(count))")
    }

    /// One `IMRemoteImage` covers both cases: a cover thumbnail when the album
    /// has one, or the muted glyph placeholder (its `nil`-url fallback) when it
    /// doesn't.
    private func albumCover(cover: GalleryPhoto?, glyph: String) -> some View {
        IMRemoteImage(
            url: cover?.thumbURL,
            size: galleryAlbumCoverSize,
            cornerRadius: IMTheme.Radius.md,
            fallbackSystemImage: glyph
        )
    }
}

/// The grid inside an opened album panel, with a per-album empty state
/// ("No favorites yet" for Favorites).
struct GalleryAlbumGridView: View {
    let photos: [GalleryPhoto]
    let emptyTitle: String
    let emptyGlyph: String
    let emptyDescription: String?
    let onTap: (GalleryPhoto) -> Void

    var body: some View {
        if photos.isEmpty {
            IMEmptyState(
                title: emptyTitle,
                systemImage: emptyGlyph,
                description: emptyDescription
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                GalleryPhotoGrid(photos: photos, onTap: onTap)
                    .padding(IMTheme.Spacing.lg)
                    .padding(.bottom, galleryFabClearance)
            }
        }
    }
}
