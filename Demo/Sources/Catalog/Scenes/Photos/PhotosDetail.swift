import SwiftUI
import iOSMtrls

/// Tabless photo detail, pushed as a native panel. A paging `IMCarousel` sits
/// over a blurred copy of the current photo: the substrate is the full-size
/// photo and `.imPausedBackdrop(.page, crossfading:)` owns both the blur+page
/// wash and the Reduce-Motion–aware cross-dissolve as the carousel pages, so the
/// call site writes no animation. Metadata is a quiet caption block — one
/// date·location line, keyword tags, one camera/size caption — plus the favorite
/// heart. Per-photo actions (Add to Album, Delete) live on the scene's FAB
/// menu, which floats above the panel; the leading back chip and edge-swipe
/// are native.
///
/// The view resolves its photos from the captured `ids` against the live
/// `photos` array, so a deletion elsewhere simply drops the photo from the
/// carousel; the scene pops the panel when the last one goes.
struct PhotoDetailView: View {
    /// Photo ids the carousel pages through, captured when the panel opened.
    let ids: [Int]
    /// Live library, for resolving `ids` and reflecting favorite/delete edits.
    let photos: [PhotoItem]
    @Binding var index: Int
    let onToggleFavorite: (Int) -> Void

    private var resolvedPhotos: [PhotoItem] {
        ids.compactMap { id in photos.first { $0.id == id } }
    }

    private var current: PhotoItem? {
        guard !resolvedPhotos.isEmpty else { return nil }
        return resolvedPhotos[max(0, min(resolvedPhotos.count - 1, index))]
    }

    var body: some View {
        ZStack {
            if let current {
                backdrop(current)
                panelBody(current)
            }
        }
        .imPanelChrome(title: current?.place.title ?? "")
    }

    private func panelBody(_ current: PhotoItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                IMCarousel(resolvedPhotos, id: \.id, currentIndex: $index, sideInset: 0) { photo in
                    IMRemoteImage(
                        url: photo.fullURL,
                        size: proxy.size.width,
                        cornerRadius: 0,
                        fallback: {
                            IMSkeleton.rect(width: proxy.size.width, height: proxy.size.width, cornerRadius: 0)
                        }
                    )
                }
            }
            .aspectRatio(1, contentMode: .fit)

            metadata(current)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.vertical, IMTheme.Spacing.lg)
                .background(IMTheme.Surface.primary)

            Spacer(minLength: 0)
        }
        .padding(.top, IMTheme.Spacing.md)
    }

    private func metadata(_ current: PhotoItem) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text("\(current.takenAt.formatted(date: .long, time: .omitted)) · \(current.place.detail)")
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
            HStack(spacing: IMTheme.Spacing.xs) {
                ForEach(current.keywords, id: \.self) { tag in
                    IMTag(tag)
                }
            }
            Text("\(current.camera) · \(current.fileSize)")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        // 44 = IMIconButton .medium tap target; keeps text clear of the heart.
        .padding(.trailing, 44)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .trailing) {
            IMIconButton(
                systemImage: current.isFavorite ? "heart.fill" : "heart",
                active: current.isFavorite,
                accessibilityLabel: current.isFavorite ? "Remove favorite" : "Add favorite"
            ) {
                onToggleFavorite(current.id)
            }
        }
    }

    /// Full-bleed blurred substrate. `.imPausedBackdrop(.page, crossfading:)`
    /// bundles the blur, the translucent page wash, the full-bleed sizing, the
    /// hit-test opt-out, and the cross-dissolve between photos — all of it, so
    /// nothing here animates by hand.
    private func backdrop(_ current: PhotoItem) -> some View {
        // The fill image lives in an overlay of a proposal-sized base so its
        // cover size never reports upward: a bare `scaledToFill` image returns
        // its filled-out size (larger than proposed), which would widen the
        // whole panel past the screen and re-fit the carousel square against
        // the height.
        Color.clear
            .overlay {
                AsyncImage(url: current.fullURL) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        IMTheme.Surface.page
                    }
                }
            }
            .imPausedBackdrop(.page, crossfading: current.id)
    }
}
