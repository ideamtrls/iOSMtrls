import SwiftUI
import iOSMtrls

/// Edge length of an album card's cover.
private let albumCardCoverSize: CGFloat = 56

/// "1 album" / "n albums" — the Albums count line.
private func albumCount(_ count: Int) -> String {
    count == 1 ? "1 album" : "\(count) albums"
}

/// The Albums root: the page header and the album count over every album as
/// a card. A tap opens the album's panel; a long-press drags the card to a
/// new place, and the new order writes back to the model. The card list's
/// own scrolling is off, so it is as tall as its cards and scrolls with the
/// page, header and all, leaving the FAB its clearance. There is no select
/// mode here.
struct PhotosAlbumsView: View {
    @Bindable var model: PhotosModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                    IMPageHeader("Albums")
                        .frame(minHeight: photosHeaderHeight)
                    if !model.albums.isEmpty {
                        Text(albumCount(model.albums.count))
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
                .padding(.horizontal, IMTheme.Spacing.lg)

                if model.albums.isEmpty {
                    IMEmptyState("No albums", systemImage: "rectangle.stack")
                        .frame(maxWidth: .infinity)
                        .padding(.top, IMTheme.Spacing.xxl)
                } else {
                    // The list's cells carry the page gutter as their own
                    // margins, so the list itself runs edge to edge.
                    IMReorderableCardList($model.albums) { album in
                        AlbumCard(album: album, model: model)
                    }
                    .scrollDisabled(true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, photosFabClearance)
        }
        // The header scrolls away with the cards, so there is no bar above
        // them: soften what scrolls under the status bar.
        .imStatusBarEdge()
    }
}

/// One album as a card: its cover beside its name and photo count. A tap
/// opens the album. Dragging is out of VoiceOver's reach, so the card reads
/// as one button ("Trips 2026, 18 photos") with Move Up and Move Down
/// actions, each left off at its end of the list.
private struct AlbumCard: View {
    let album: PhotoAlbum
    let model: PhotosModel

    var body: some View {
        let count = photoCount(album.photoIDs.count)
        let index = model.albums.firstIndex { $0.id == album.id }

        Button {
            model.openAlbum(album.id)
        } label: {
            HStack(spacing: IMTheme.Spacing.md) {
                AlbumCover(
                    photo: model.cover(of: album),
                    size: albumCardCoverSize,
                    cornerRadius: IMTheme.Radius.sm
                )
                VStack(alignment: .leading, spacing: 2) {
                    Text(album.name)
                        .font(IMTheme.Typography.rowTitle)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text(count)
                        .font(IMTheme.Typography.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imRowPadding()
            .imCard(fill: .frosted)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(album.name), \(count)")
        // SwiftUI lists these actions last-first, so Move Down is written
        // first for VoiceOver to offer Move Up, then Move Down.
        .accessibilityActions {
            if let index, index < model.albums.count - 1 {
                Button("Move Down") { model.moveAlbum(album.id, by: 1) }
            }
            if let index, index > 0 {
                Button("Move Up") { model.moveAlbum(album.id, by: -1) }
            }
        }
    }
}

/// An album's cover: its first photo, or the muted glyph when it's empty. The
/// album cards and the Add to Album sheet share it, so one album reads the
/// same on both.
struct AlbumCover: View {
    let photo: PhotoItem?
    let size: CGFloat
    let cornerRadius: CGFloat

    var body: some View {
        IMRemoteImage(
            url: photo?.thumbURL,
            size: size,
            cornerRadius: cornerRadius,
            fallbackSystemImage: "rectangle.stack"
        )
    }
}

/// An album's panel: the photo count over the album's grid, or "No photos"
/// once it's empty. It applies its own panel chrome: the album's name, or in
/// select mode the selection's title with the Done chip that ends it. The
/// chrome is transparent, so the panel brings its own page fill, and the
/// bar softens what scrolls under it (so no status-bar edge here).
///
/// The panel holds on to its album as it last resolved. Deleting the album
/// pops the panel, and through the pop it keeps drawing the album it showed
/// (its title, count, and photos, which stay in the library) instead of
/// going blank or flashing the empty state. Popping with Back during select
/// mode ends the selection in the same update, so the panel likewise keeps the
/// selection (title and checks) it showed until it is gone.
struct AlbumPanel: View {
    let albumID: UUID
    let model: PhotosModel
    /// The album as it last resolved, drawn once it's gone.
    @State private var lastAlbum: PhotoAlbum?
    /// The selection as it last stood while selecting, drawn while the panel
    /// pops after select mode ended with it.
    @State private var lastSelection: HeldSelection?

    /// The selection the panel draws: select mode's own, or, once the panel
    /// has left the stack, the one it last showed.
    private struct HeldSelection: Equatable {
        var title: String
        var ids: Set<Int>
    }

    var body: some View {
        let live = model.album(albumID)
        let album = live ?? lastAlbum
        let photos = album.map(model.photos(in:)) ?? []
        let pushed = model.path.contains(.album(albumID))
        let liveSelection: HeldSelection? = model.selecting == .album(albumID)
            ? HeldSelection(title: model.selectionTitle, ids: model.selectedIDs)
            : nil
        let selection = liveSelection ?? (pushed ? nil : lastSelection)
        let isSelecting = selection != nil

        content(photos: photos, selection: selection)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { PhotosBackdrop(photo: photos.first) }
            // One chrome in both modes, so entering select mode changes the
            // title and the trailing slot but never the panel's identity.
            .imPanelChrome(title: selection?.title ?? album?.name ?? "") {
                if isSelecting {
                    IMToolbarButton(systemImage: "checkmark", accessibilityLabel: "Done") {
                        model.endSelecting()
                    }
                }
            }
            .onChange(of: live, initial: true) { _, resolved in
                if let resolved { lastAlbum = resolved }
            }
            .onChange(of: liveSelection, initial: true) { _, held in
                if let held {
                    lastSelection = held
                } else if pushed {
                    lastSelection = nil
                }
            }
    }

    @ViewBuilder
    private func content(photos: [PhotoItem], selection: HeldSelection?) -> some View {
        if photos.isEmpty {
            IMEmptyState("No photos", systemImage: "rectangle.stack")
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    Text(photoCount(photos.count))
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                    PhotoGrid(photos: photos, selectedIDs: selection?.ids ?? []) { photo in
                        // Selecting, a tap checks the photo; otherwise it opens
                        // the detail paging the album.
                        if selection != nil {
                            model.toggleSelected(photo.id)
                        } else {
                            model.openDetail(photo.id, in: photos)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)
                .padding(.bottom, photosFabClearance)
            }
        }
    }
}
