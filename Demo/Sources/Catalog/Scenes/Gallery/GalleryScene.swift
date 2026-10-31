import SwiftUI
import iOSMtrls

/// Photo-management scene. A `NavigationStack` roots the library and albums
/// views; opening an album or a photo is a real navigation **push** — the album
/// grid and the tabless carousel detail slide in as `.imPanelChrome` panels
/// (native back chip, edge-swipe, Reduce Motion), and the library stays mounted
/// beneath them. Every control mutates real state — favorite, add-to-album,
/// select-mode batches (photos in the library, whole albums on the albums
/// screen), and delete all round-trip through `photos`/`albums`.
///
/// The FAB lives inside the stack's root content, so a push hides it for free;
/// its actions overlay ends in a `[Library, Albums, Exit]` nav row with the
/// current view's Select/Delete actions above it. Per-photo actions (Add to
/// Album, Delete) come from the detail panel's own trailing chip. All overlays
/// attach on the `NavigationStack` container so they cover the pushed panels.
public struct GalleryScene: View {
    private enum GalleryView {
        case library, albums
    }

    /// Scene-local navigation routes. `.detail` captures the ids the carousel
    /// pages through at push time; the live carousel page rides `detailIndex`.
    private enum GalleryRoute: Hashable {
        case album(String)
        case detail(ids: [Int])
    }

    @State private var photos: [GalleryPhoto] = galleryPhotos
    @State private var albums: [GalleryAlbum] = galleryAlbums
    @State private var isLoading: Bool = true
    @State private var currentView: GalleryView = .library
    @State private var path: [GalleryRoute] = []
    @State private var detailIndex: Int = 0
    @State private var isSelecting: Bool = false
    @State private var selectedIDs: Set<Int> = []
    @State private var selectedAlbumNames: Set<String> = []
    @State private var albumTargetIDs: [Int] = []
    @State private var showingMenu: Bool = false
    @State private var showingAlbumSheet: Bool = false
    @State private var alert: IMAlert.Item?
    @State private var toast: IMToast.Item?
    @State private var fabOffset: CGSize = .zero
    // Read once, at scene-root level, so the Exit tile pops the whole scene. A
    // dismiss read inside a pushed panel would pop that panel instead.
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        NavigationStack(path: $path) {
            rootContent
                .navigationDestination(for: GalleryRoute.self) { route in
                    switch route {
                    case .album(let name): albumDestination(name)
                    case .detail(let ids): detailDestination(ids)
                    }
                }
                // The stack owns no nav bar at its root — the library/albums
                // views carry their own IMPageHeader. Pushed panels re-hide it
                // via imPanelChrome.
                .toolbar(.hidden, for: .navigationBar)
        }
        .imToast(item: $toast)
        .imSheet(isPresented: $showingAlbumSheet) { albumSheet }
        .imAlert(item: $alert)
        // The floating hub guarantees the FAB rule: the button floats above
        // every pushed panel and fades out of the way while the sheet, the
        // alert, the toast, or its menu is up. In select mode it rises above
        // the batch toolbar so the menu's Delete tile stays reachable.
        .imFloatingActions(
            isPresented: $showingMenu,
            offset: $fabOffset,
            bottomInset: isSelecting ? galleryFabClearance : 0
        ) {
            fabMenu
        }
        .task {
            guard isLoading else { return }
            try? await Task.sleep(for: .seconds(0.9))
            isLoading = false
        }
    }

    // MARK: - Stack root

    /// The stack's root: the current view and the select toolbar. The FAB and
    /// all overlays attach on the stack container (see `body`), so they float
    /// above pushed panels too.
    private var rootContent: some View {
        ZStack {
            IMTheme.Surface.page.ignoresSafeArea()

            switch currentView {
            case .library: libraryView
            case .albums: albumsView
            }

            if isSelecting {
                selectToolbar
            }
        }
    }

    private var libraryView: some View {
        GalleryLibraryView(
            photos: photos,
            isLoading: isLoading,
            isSelecting: isSelecting,
            selectedIDs: selectedIDs,
            onTap: handleLibraryTap,
            onRefresh: { photos.shuffle() }
        )
    }

    private var albumsView: some View {
        GalleryAlbumsView(
            favorites: favoritePhotos,
            albums: albums,
            isSelecting: isSelecting,
            selectedNames: selectedAlbumNames,
            coverPhoto: { album in
                album.photoIDs.compactMap { id in photos.first { $0.id == id } }.first
            },
            onOpen: { path.append(.album($0)) },
            onToggleSelect: toggleAlbumSelection
        )
    }

    // MARK: - Pushed panels

    /// The album grid panel: the album's photos (Favorites is derived), with the
    /// per-album empty state. Tapping a photo pushes the detail on top.
    @ViewBuilder
    private func albumDestination(_ name: String) -> some View {
        let albumPhotos = (name == "Favorites") ? favoritePhotos : photosInAlbum(named: name)
        GalleryAlbumGridView(
            photos: albumPhotos,
            emptyTitle: name == "Favorites" ? "No favorites yet" : "No photos",
            emptyGlyph: name == "Favorites" ? "heart" : "rectangle.stack",
            emptyDescription: name == "Favorites" ? "Tap the heart on a photo." : nil,
            onTap: { photo in openDetail(with: albumPhotos, at: photo.id) }
        )
        // Panel chrome is transparent — the panel supplies its own page fill.
        .background(IMTheme.Surface.page)
        .imPanelChrome(title: name)
    }

    /// The detail panel. `GalleryDetailView` supplies its own `.imPanelChrome`
    /// (so the title tracks the paging carousel and the backdrop shows
    /// through); per-photo actions live on the FAB menu floating above it.
    private func detailDestination(_ ids: [Int]) -> some View {
        GalleryDetailView(
            ids: ids,
            photos: photos,
            index: $detailIndex,
            onToggleFavorite: toggleFavorite
        )
    }

    // MARK: - Select-mode toolbar

    /// The batch-action bar shown while selecting. Its title counts the live
    /// selection for whichever kind of select mode is active (photos on the
    /// library, albums on the albums screen). The add-to-album button applies to
    /// photo selection only, so it appears for library selection alone; the trash
    /// button deletes whichever selection is live; cancel exits select mode. Each
    /// button greys itself via `.disabled(_:)` — no hand-rolled opacity.
    private var selectToolbar: some View {
        VStack {
            Spacer()
            IMToolbar(
                title: "\(selectionCount) selected",
                leading: {
                    HStack(spacing: IMTheme.Spacing.sm) {
                        if currentView == .library {
                            IMToolbarButton(systemImage: "rectangle.stack.badge.plus", accessibilityLabel: "Add to album") {
                                presentAlbumSheet(for: Array(selectedIDs))
                            }
                            .disabled(selectedIDs.isEmpty)
                        }

                        IMToolbarButton(systemImage: "trash", role: .destructive, accessibilityLabel: "Delete selected") {
                            confirmDeleteSelection()
                        }
                        .disabled(isSelectionEmpty)
                    }
                },
                trailing: {
                    IMToolbarButton(systemImage: "xmark", accessibilityLabel: "Cancel selection") {
                        exitSelectMode()
                    }
                }
            )
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.bottom, IMTheme.Spacing.lg)
        }
    }

    // MARK: - FAB menu

    /// The FAB's actions grid, contextual to where the FAB floats (it's on top
    /// of everything, so it's reachable inside panels too). The bottom row is
    /// always `[Library, Albums, Exit]`; above it, the detail panel gets
    /// `[Add to Album, Delete]` for the photo the carousel is showing, the
    /// root gets the current view's `[Select, Delete]` (Select greys while
    /// already selecting, Delete greys until items are selected), and an open
    /// album gets the nav row alone. Nav tiles reset the scene via `switchTo`.
    private var fabMenu: some View {
        IMActionGrid {
            if case .detail(let ids) = path.last {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "rectangle.stack.badge.plus", title: "Add to Album") {
                        showingMenu = false
                        if let id = currentDetailPhotoID(in: ids) { presentAlbumSheet(for: [id]) }
                    },
                    IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {
                        showingMenu = false
                        if let id = currentDetailPhotoID(in: ids) { confirmDelete([id]) }
                    }
                )
            } else if path.isEmpty {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "checkmark.circle", title: "Select") {
                        showingMenu = false
                        isSelecting = true
                    }
                    .disabled(isSelecting),
                    IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {
                        showingMenu = false
                        confirmDeleteSelection()
                    }
                    .disabled(isSelectionEmpty)
                )
            }
            IMActionGridRow(
                IMActionGridButton(systemImage: "photo.on.rectangle", title: "Library") {
                    switchTo(.library)
                },
                IMActionGridButton(systemImage: "rectangle.stack", title: "Albums") {
                    switchTo(.albums)
                },
                IMActionGridButton(systemImage: "rectangle.portrait.and.arrow.right", title: "Exit") {
                    dismiss()
                }
            )
        }
    }

    /// The photo the detail carousel is currently showing, resolved from the
    /// captured route ids and the live paging index.
    private func currentDetailPhotoID(in ids: [Int]) -> Int? {
        guard !ids.isEmpty else { return nil }
        return ids[min(detailIndex, ids.count - 1)]
    }

    // MARK: - Album sheet

    private var albumSheet: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text("Add to Album")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .padding(.top, IMTheme.Spacing.sm)

            IMReorderableRowList(items: $albums, id: \.name) { album in
                Button {
                    addTargets(to: album.name)
                } label: {
                    IMListRow(
                        title: album.name,
                        subtitle: galleryPhotoCount(album.photoIDs.count),
                        leading: {
                            Image(systemName: "rectangle.stack")
                                .foregroundStyle(IMTheme.Icon.muted)
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity)
    }

    // MARK: - Derived state

    private var favoritePhotos: [GalleryPhoto] {
        photos.filter(\.isFavorite)
    }

    private var libraryOrderedPhotos: [GalleryPhoto] {
        galleryMonths.flatMap { month in photos.filter { $0.month == month } }
    }

    /// The live selection is photos on the library and whole albums on the
    /// albums screen — `currentView` decides which set the toolbar reports on.
    private var selectionCount: Int {
        currentView == .albums ? selectedAlbumNames.count : selectedIDs.count
    }

    private var isSelectionEmpty: Bool {
        currentView == .albums ? selectedAlbumNames.isEmpty : selectedIDs.isEmpty
    }

    private func photosInAlbum(named name: String) -> [GalleryPhoto] {
        guard let album = albums.first(where: { $0.name == name }) else { return [] }
        return album.photoIDs.compactMap { id in photos.first { $0.id == id } }
    }

    // MARK: - Actions

    private func handleLibraryTap(_ photo: GalleryPhoto) {
        if isSelecting {
            if selectedIDs.contains(photo.id) {
                selectedIDs.remove(photo.id)
            } else {
                selectedIDs.insert(photo.id)
            }
        } else {
            openDetail(with: libraryOrderedPhotos, at: photo.id)
        }
    }

    /// Pushes the detail panel paging `context`, opened on `id`.
    private func openDetail(with context: [GalleryPhoto], at id: Int) {
        guard let idx = context.firstIndex(where: { $0.id == id }) else { return }
        detailIndex = idx
        path.append(.detail(ids: context.map(\.id)))
    }

    private func toggleFavorite(_ id: Int) {
        guard let idx = photos.firstIndex(where: { $0.id == id }) else { return }
        photos[idx].isFavorite.toggle()
    }

    private func exitSelectMode() {
        isSelecting = false
        selectedIDs = []
        selectedAlbumNames = []
    }

    /// Toggles an album's membership in the album selection (album select mode).
    private func toggleAlbumSelection(_ name: String) {
        if selectedAlbumNames.contains(name) {
            selectedAlbumNames.remove(name)
        } else {
            selectedAlbumNames.insert(name)
        }
    }

    /// A nav-tile root switch: lands on `view` and, tab-bar style, tears the
    /// stack back to the root and exits select mode — all instantly through
    /// `imInstantSwitch`. The menu dismissal stays outside the wrap so the
    /// overlay still fades over the swapped view.
    private func switchTo(_ view: GalleryView) {
        imInstantSwitch {
            path.removeAll()
            exitSelectMode()
            currentView = view
        }
        showingMenu = false
    }

    /// Routes the toolbar's trash button to the delete confirm for whichever
    /// selection is live.
    private func confirmDeleteSelection() {
        if currentView == .albums {
            confirmDeleteAlbums(Array(selectedAlbumNames))
        } else {
            confirmDelete(Array(selectedIDs))
        }
    }

    private func presentAlbumSheet(for ids: [Int]) {
        guard !ids.isEmpty else { return }
        albumTargetIDs = ids
        showingAlbumSheet = true
    }

    /// Adds the pending targets to the named album, skipping ids already in
    /// it (idempotent), then confirms with a toast.
    private func addTargets(to albumName: String) {
        guard let idx = albums.firstIndex(where: { $0.name == albumName }) else { return }
        let newIDs = albumTargetIDs.filter { !albums[idx].photoIDs.contains($0) }
        albums[idx].photoIDs.append(contentsOf: newIDs)
        showingAlbumSheet = false
        toast = IMToast.Item(text: "Added to \(albumName)", systemImage: "checkmark.circle.fill")
        if isSelecting { exitSelectMode() }
    }

    private func confirmDelete(_ ids: [Int]) {
        guard !ids.isEmpty else { return }
        let count = ids.count
        alert = IMAlert.Item(
            title: count == 1 ? "Delete Photo?" : "Delete \(count) Photos?",
            message: "This removes \(count == 1 ? "it" : "them") from your library and all albums.",
            confirm: IMAlert.Action(label: "Delete", role: .destructive) {
                performDelete(ids)
            },
            cancel: IMAlert.Action(label: "Cancel")
        )
    }

    /// Genuinely removes photos: from the library, from every album's
    /// membership, and — when the detail panel is open — from its carousel,
    /// clamping the page or popping the panel back to the grid once it empties.
    private func performDelete(_ ids: [Int]) {
        let removed = Set(ids)
        photos.removeAll { removed.contains($0.id) }
        for index in albums.indices {
            albums[index].photoIDs.removeAll { removed.contains($0) }
        }
        if case .detail(let detailIDs)? = path.last {
            let liveIDs = detailIDs.filter { id in photos.contains { $0.id == id } }
            if liveIDs.isEmpty {
                path.removeLast()
            } else {
                detailIndex = min(detailIndex, liveIDs.count - 1)
            }
        }
        if isSelecting { exitSelectMode() }
    }

    /// Album-delete confirm, mirroring `confirmDelete` for whole albums: the
    /// message stresses that only the album is removed — its photos stay in the
    /// library.
    private func confirmDeleteAlbums(_ names: [String]) {
        guard !names.isEmpty else { return }
        let count = names.count
        alert = IMAlert.Item(
            title: count == 1 ? "Delete Album?" : "Delete \(count) Albums?",
            message: count == 1
                ? "This removes the album. Its photos stay in your library."
                : "This removes the albums. Their photos stay in your library.",
            confirm: IMAlert.Action(label: "Delete", role: .destructive) {
                performDeleteAlbums(names)
            },
            cancel: IMAlert.Action(label: "Cancel")
        )
    }

    /// Removes the named albums themselves; the photos are untouched (they live
    /// on `photos`, not inside the album). Exits select mode afterward.
    private func performDeleteAlbums(_ names: [String]) {
        albums.removeAll { names.contains($0.name) }
        if isSelecting { exitSelectMode() }
    }
}

#Preview {
    GalleryScene()
}
