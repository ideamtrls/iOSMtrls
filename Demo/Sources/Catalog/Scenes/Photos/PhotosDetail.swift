import SwiftUI
import iOSMtrls

/// Tabless photo detail, pushed as a native panel. A paging square
/// `IMCarousel` sits over a blurred copy of the photo it shows:
/// `.imPausedBackdrop(.page, crossfading:)` owns the blur, the page wash and
/// the Reduce-Motion-aware cross-dissolve as you swipe, so the call site writes
/// no animation. The bar title is the photo's place, with an Info chip
/// trailing; a frosted caption card under the photo holds its date
/// and time and the favorite heart. Add to Album, Delete, Info and Favorite
/// also live on the scene's FAB menu.
///
/// The view resolves its photos from the captured `ids` against the model's
/// live `photos`, so a deletion drops the photo from the carousel and the page
/// index clamps onto a neighbor; the model pops the panel when the last one
/// goes, and the view keeps drawing the pages it last resolved through the pop
/// so it never flashes blank.
struct PhotoDetailView: View {
    /// Photo ids the carousel pages through, captured when the panel opened.
    let ids: [Int]
    let model: PhotosModel

    /// The pages as they last resolved to anything, drawn while the panel pops.
    @State private var heldPages: [PhotoItem] = []
    @State private var heldIndex = 0

    private var resolvedPages: [PhotoItem] {
        ids.compactMap { id in model.photos.first { $0.id == id } }
    }

    private var pages: [PhotoItem] {
        let resolved = resolvedPages
        return resolved.isEmpty ? heldPages : resolved
    }

    private var pageIndex: Int {
        let count = pages.count
        guard count > 0 else { return 0 }
        let index = resolvedPages.isEmpty ? heldIndex : model.detailIndex
        return min(max(index, 0), count - 1)
    }

    var body: some View {
        @Bindable var model = model
        let pages = pages
        let current = pages.isEmpty ? nil : pages[pageIndex]

        ZStack {
            if let current {
                backdrop(current)
                panelBody(pages, current: current, index: $model.detailIndex)
            } else {
                IMTheme.Surface.page.ignoresSafeArea()
            }
        }
        .imPanelChrome(title: current?.place.title ?? "") {
            if let current {
                IMToolbarButton(systemImage: "info.circle", accessibilityLabel: "Info") {
                    model.showInfo(current.id)
                }
            }
        }
        .onChange(of: resolvedPages, initial: true) { _, resolved in
            guard !resolved.isEmpty else { return }
            heldPages = resolved
            heldIndex = min(max(model.detailIndex, 0), resolved.count - 1)
        }
        .onChange(of: model.detailIndex) { _, index in
            guard !resolvedPages.isEmpty else { return }
            heldIndex = index
        }
    }

    private func panelBody(_ pages: [PhotoItem], current: PhotoItem, index: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                IMCarousel(pages, id: \.id, currentIndex: index, sideInset: 0) { photo in
                    IMRemoteImage(
                        url: photo.fullURL,
                        size: proxy.size.width,
                        cornerRadius: 0,
                        accessibilityLabel: photo.accessibilityName,
                        fallback: {
                            IMSkeleton.rect(width: proxy.size.width, height: proxy.size.width, cornerRadius: 0)
                        }
                    )
                }
            }
            .aspectRatio(1, contentMode: .fit)

            caption(current)

            Spacer(minLength: 0)
        }
        .padding(.top, IMTheme.Spacing.md)
    }

    /// The date and time, with the heart trailing.
    private func caption(_ current: PhotoItem) -> some View {
        HStack(spacing: IMTheme.Spacing.md) {
            Text(current.captionDate)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            IMIconButton(
                systemImage: current.isFavorite ? "heart.fill" : "heart",
                active: current.isFavorite,
                accessibilityLabel: current.isFavorite ? "Remove from Favorites" : "Add to Favorites"
            ) {
                model.toggleFavorite([current.id])
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .padding(.vertical, IMTheme.Spacing.md)
        .imCard(padding: EdgeInsets(), fill: .frosted)
        .padding(.horizontal, IMTheme.Spacing.lg)
        .padding(.top, IMTheme.Spacing.md)
    }

    /// Full-bleed blurred substrate. `.imPausedBackdrop(.page, crossfading:)`
    /// bundles the blur, the translucent page wash, the full-bleed sizing, the
    /// hit-test opt-out, and the cross-dissolve between photos.
    /// `IMRemoteImage` is layout-neutral by construction (it fills the size it
    /// is proposed and reports nothing larger), so the photo's cover size never
    /// widens the panel, and it shares the pipeline cache with the carousel page.
    private func backdrop(_ current: PhotoItem) -> some View {
        IMRemoteImage(
            url: current.fullURL,
            cornerRadius: 0,
            fallback: { IMTheme.Surface.page }
        )
        .imPausedBackdrop(.page, crossfading: current.id)
    }
}
