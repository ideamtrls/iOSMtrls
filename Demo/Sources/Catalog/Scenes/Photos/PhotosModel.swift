import SwiftUI
import Observation
import iOSMtrls

// MARK: - Scene types

/// The two root views, swapped instantly from the FAB.
enum PhotosRootView {
    case library, albums
}

/// The panels the scene pushes. `.detail` captures the ids the carousel pages
/// through when it opens; the page it shows rides `PhotosModel.detailIndex`.
enum PhotosRoute: Hashable {
    case album(UUID)
    case detail(ids: [Int])
}

/// Where select mode is choosing photos: the library grid or one album's.
enum PhotoSelectScope: Hashable {
    case library
    case album(UUID)
}

/// The Library's filter chips: everything, the favorites, or one place.
enum PhotoFilter: Hashable, Identifiable {
    case all
    case favorites
    case place(PhotoPlace)

    var id: Self { self }

    var title: String {
        switch self {
        case .all: "All"
        case .favorites: "Favorites"
        case .place(let place): place.title
        }
    }

    func includes(_ photo: PhotoItem) -> Bool {
        switch self {
        case .all: true
        case .favorites: photo.isFavorite
        case .place(let place): photo.place == place
        }
    }
}

/// Which rows the FAB menu shows, from where the scene stands.
enum PhotosMenuContext: Equatable {
    case library
    case albums
    case album(UUID)
    /// The open detail, carrying the photo it shows.
    case detail(Int)
    case selecting

    var isDetail: Bool {
        if case .detail = self { true } else { false }
    }
}

/// What the FAB menu draws, captured when it opens so its rows hold still
/// while it fades out (the actions it runs change the scene underneath).
struct PhotosMenuState: Equatable {
    var context: PhotosMenuContext = .library
    var hasSelection = false
    var allFavorites = false
    var allSelected = false
    var hasShownPhotos = false
    var hasAlbums = false
}

/// One Library section: a month's photos, newest first.
struct PhotoMonth: Identifiable {
    /// The section header, e.g. "October 2026".
    let id: String
    let photos: [PhotoItem]
}

// MARK: - Model

/// Owns the Photos scene: the photos and albums, where the scene stands (root
/// view, pushed panels, the detail's page), the Library filter, select mode,
/// and every overlay. Every surface reads and changes this one model, and the
/// model owns the scene's copy — alert, toast, and title text.
@MainActor @Observable
final class PhotosModel {
    // Library
    var photos: [PhotoItem]
    var albums: [PhotoAlbum]
    /// True until the library lands; the Library shows its layout redacted.
    var isLoading = true

    // Navigation
    var rootView: PhotosRootView = .library
    /// The showing view's panels. Each view keeps its own, so it comes back
    /// as it was left.
    var path: [PhotosRoute] {
        get { paths[rootView, default: []] }
        set {
            paths[rootView] = newValue
            // Popping an album's panel ends a selection made in it.
            if case .album(let id)? = selecting, !newValue.contains(.album(id)) {
                endSelecting()
            }
        }
    }
    private var paths: [PhotosRootView: [PhotosRoute]] = [:]
    /// The page the open detail shows, an index into its route's ids.
    var detailIndex = 0
    var filter: PhotoFilter = .all {
        didSet { pruneSelection() }
    }

    // Select mode
    var selecting: PhotoSelectScope?
    var selectedIDs: Set<Int> = []

    // Overlays
    var showingAlbumSheet = false
    /// The photos the Add to Album sheet adds. They outlast the sheet, which
    /// still draws them as it slides away, until the next
    /// `presentAddToAlbum` replaces them.
    var albumSheetTargets: [Int] = []
    var infoPhoto: PhotoItem?
    var alert: IMAlert.Item?
    var toast: IMToast.Item?
    var showingMenu = false {
        didSet {
            if showingMenu && !oldValue { menuState = currentMenuState }
        }
    }
    /// The menu's rows and tile states, frozen at the moment it opens.
    private(set) var menuState = PhotosMenuState()

    init() {
        photos = photosSampleLibrary
        albums = photosSampleAlbums
        assert(Set(photos.map(\.id)).count == photos.count, "Photo ids repeat")
        assert(Set(photos.map(\.imageID)).count == photos.count, "Two photos show the same picture")
    }

    // MARK: Derived state

    /// The chips: All, Favorites, then each place that has photos, in
    /// `PhotoPlace` order.
    var filters: [PhotoFilter] {
        let places = PhotoPlace.allCases.filter { place in photos.contains { $0.place == place } }
        return [.all, .favorites] + places.map(PhotoFilter.place)
    }

    /// The photos the Library shows: the filter's, newest first.
    /// The most recent photo in the library, whatever the filter: the main
    /// app's background, so it holds still while filtering.
    var latestPhoto: PhotoItem? {
        photos.max { $0.takenAt < $1.takenAt }
    }

    var libraryPhotos: [PhotoItem] {
        photos.filter { self.filter.includes($0) }.sorted { $0.takenAt > $1.takenAt }
    }

    /// The Library's sections, one per month, newest first.
    var libraryMonths: [PhotoMonth] {
        var titles: [String] = []
        var photosByMonth: [String: [PhotoItem]] = [:]
        for photo in libraryPhotos {
            let title = photo.monthTitle
            if photosByMonth[title] == nil { titles.append(title) }
            photosByMonth[title, default: []].append(photo)
        }
        return titles.map { PhotoMonth(id: $0, photos: photosByMonth[$0] ?? []) }
    }

    private var currentMenuState: PhotosMenuState {
        let context = menuContext
        return PhotosMenuState(
            context: context,
            hasSelection: !selectedIDs.isEmpty,
            allFavorites: context.isDetail ? detailPhoto?.isFavorite == true : selectionIsAllFavorites,
            allSelected: isAllShownSelected,
            hasShownPhotos: !photosOnScreen(for: context).isEmpty,
            hasAlbums: !albums.isEmpty
        )
    }

    /// The photos the menu's context puts on screen, for the tiles that grey
    /// with nothing shown: the selecting surface's, the open album's, or the
    /// Library's.
    private func photosOnScreen(for context: PhotosMenuContext) -> [PhotoItem] {
        switch context {
        case .selecting: shownPhotos
        case .album(let id): album(id).map(photos(in:)) ?? []
        case .library, .albums, .detail: libraryPhotos
        }
    }

    var menuContext: PhotosMenuContext {
        if selecting != nil { return .selecting }
        if let photo = detailPhoto { return .detail(photo.id) }
        if case .album(let id)? = path.last { return .album(id) }
        return rootView == .library ? .library : .albums
    }

    /// The page the open detail shows, or `nil` when no detail is on top.
    var detailPhoto: PhotoItem? {
        guard case .detail(let ids)? = path.last else { return nil }
        let pages = ids.compactMap(photo)
        guard !pages.isEmpty else { return nil }
        return pages[min(max(detailIndex, 0), pages.count - 1)]
    }

    /// What the selecting surface shows — the Library's filtered photos or the
    /// album's — and empty outside select mode. The selection is always a
    /// subset of it.
    var shownPhotos: [PhotoItem] {
        switch selecting {
        case .library: libraryPhotos
        case .album(let id): album(id).map(photos(in:)) ?? []
        case nil: []
        }
    }

    /// The selected ids in the order the photos appear on screen, so every
    /// batch action (Add to Album, Favorite, Delete) acts in one stable order.
    var orderedSelection: [Int] {
        shownPhotos.map(\.id).filter { selectedIDs.contains($0) }
    }

    var selectionTitle: String {
        selectedIDs.isEmpty ? "Select Photos" : "\(selectedIDs.count) Selected"
    }

    var isAllShownSelected: Bool {
        let shown = shownPhotos
        return !shown.isEmpty && shown.allSatisfy { selectedIDs.contains($0.id) }
    }

    /// True when something is selected and every selected photo is a favorite.
    var selectionIsAllFavorites: Bool {
        let chosen = photos.filter { selectedIDs.contains($0.id) }
        return !chosen.isEmpty && chosen.allSatisfy(\.isFavorite)
    }

    func album(_ id: UUID) -> PhotoAlbum? {
        albums.first { $0.id == id }
    }

    /// The album's photos, in album order.
    func photos(in album: PhotoAlbum) -> [PhotoItem] {
        album.photoIDs.compactMap(photo)
    }

    /// The album's first photo, or `nil` when it's empty.
    func cover(of album: PhotoAlbum) -> PhotoItem? {
        album.photoIDs.lazy.compactMap(photo).first
    }

    // MARK: Loading

    /// Lands the library after a short wait, the stand-in for reading it.
    func finishLoading() async {
        guard isLoading else { return }
        do {
            try await Task.sleep(for: .seconds(0.9))
        } catch {
            return
        }
        isLoading = false
    }

    // MARK: Navigation

    /// Pushes the detail paging `context`, opened on photo `id`.
    func openDetail(_ id: Int, in context: [PhotoItem]) {
        guard let index = context.firstIndex(where: { $0.id == id }) else { return }
        detailIndex = index
        path.append(.detail(ids: context.map(\.id)))
    }

    func openAlbum(_ id: UUID) {
        path.append(.album(id))
    }

    /// A root-view tile: lands on `view` as it was left, with select mode
    /// over, instantly. The menu closes outside the switch, so its fade
    /// plays over the swapped view.
    func switchTo(_ view: PhotosRootView) {
        imInstantSwitch {
            endSelecting()
            rootView = view
        }
        showingMenu = false
    }

    // MARK: Select mode

    func beginSelecting(_ scope: PhotoSelectScope) {
        showingMenu = false
        selecting = scope
        selectedIDs = []
    }

    func endSelecting() {
        selecting = nil
        selectedIDs = []
    }

    func toggleSelected(_ id: Int) {
        guard selecting != nil else { return }
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
        } else {
            selectedIDs.insert(id)
        }
    }

    /// Selects everything shown, or clears the selection when it already is.
    func toggleSelectAll() {
        guard selecting != nil else { return }
        showingMenu = false
        selectedIDs = isAllShownSelected ? [] : Set(shownPhotos.map(\.id))
    }

    // MARK: Actions

    /// Unfavorites the photos when every one is already a favorite, otherwise
    /// favorites them all. From select mode it's a batch: select mode ends
    /// and a toast says what changed.
    func toggleFavorite(_ ids: [Int]) {
        let targets = Set(ids)
        let indices = photos.indices.filter { targets.contains(photos[$0].id) }
        guard !indices.isEmpty else { return }
        let favorite = !indices.allSatisfy { photos[$0].isFavorite }
        let changed = indices.filter { photos[$0].isFavorite != favorite }.count
        for index in indices {
            photos[index].isFavorite = favorite
        }
        showingMenu = false
        guard selecting != nil else { return }
        endSelecting()
        let count = photoCount(changed)
        toast = favorite
            ? IMToast.Item(text: "Added \(count) to Favorites", systemImage: "heart.fill")
            : IMToast.Item(text: "Removed \(count) from Favorites", systemImage: "heart.slash.fill")
    }

    /// Opens the Add to Album sheet for `ids`.
    func presentAddToAlbum(_ ids: [Int]) {
        guard !ids.isEmpty else { return }
        showingMenu = false
        albumSheetTargets = ids
        showingAlbumSheet = true
    }

    /// Adds the sheet's photos to the album, skipping any already in it, then
    /// closes the sheet and toasts.
    func add(to albumID: UUID) {
        guard let index = albums.firstIndex(where: { $0.id == albumID }), !albumSheetTargets.isEmpty else { return }
        let name = albums[index].name
        var added: [Int] = []
        for id in albumSheetTargets where !albums[index].photoIDs.contains(id) && !added.contains(id) {
            added.append(id)
        }
        albums[index].photoIDs.append(contentsOf: added)
        if added.isEmpty {
            toast = IMToast.Item(text: "Already in \(name)", systemImage: "info.circle.fill")
        } else if albumSheetTargets.count == 1 {
            toast = IMToast.Item(text: "Added to \(name)", systemImage: "checkmark.circle.fill")
        } else {
            toast = IMToast.Item(text: "Added \(photoCount(added.count)) to \(name)", systemImage: "checkmark.circle.fill")
        }
        showingAlbumSheet = false
        if selecting != nil { endSelecting() }
    }

    /// Asks before deleting photos from the library and every album.
    func confirmDelete(_ ids: [Int]) {
        guard !ids.isEmpty else { return }
        showingMenu = false
        let single = ids.count == 1
        alert = IMAlert.Item(
            title: single ? "Delete photo?" : "Delete \(ids.count) photos?",
            message: single
                ? "It's removed from your library and every album."
                : "They're removed from your library and every album.",
            confirm: .init(label: "Delete", role: .destructive) { [weak self] in
                self?.delete(ids)
            },
            cancel: .init(label: "Cancel")
        )
    }

    /// Asks before deleting an album; its photos stay in the library.
    func confirmDeleteAlbum(_ id: UUID) {
        guard let album = self.album(id) else { return }
        showingMenu = false
        alert = IMAlert.Item(
            title: "Delete album?",
            message: "“\(album.name)” is removed. Its photos stay in your library.",
            confirm: .init(label: "Delete", role: .destructive) { [weak self] in
                self?.deleteAlbum(id)
            },
            cancel: .init(label: "Cancel")
        )
    }

    /// Moves an album `offset` places in the list (VoiceOver's Move Up / Move
    /// Down), stopping at either end.
    func moveAlbum(_ id: UUID, by offset: Int) {
        guard let from = albums.firstIndex(where: { $0.id == id }) else { return }
        let to = min(max(from + offset, 0), albums.count - 1)
        guard to != from else { return }
        let album = albums.remove(at: from)
        albums.insert(album, at: to)
    }

    /// Opens the Info sheet for a photo.
    func showInfo(_ id: Int) {
        guard let photo = photo(id) else { return }
        showingMenu = false
        infoPhoto = photo
    }

    // MARK: Private

    private func photo(_ id: Int) -> PhotoItem? {
        photos.first { $0.id == id }
    }

    /// Keeps the selection a subset of what the selecting surface shows.
    private func pruneSelection() {
        guard selecting != nil else { return }
        selectedIDs.formIntersection(shownPhotos.map(\.id))
    }

    /// Removes photos from the library, every album, the selection, and the
    /// open detail — whose page stays put, so it shows the next photo, or pops
    /// once none are left.
    private func delete(_ ids: [Int]) {
        let removed = Set(ids).intersection(photos.map(\.id))
        guard !removed.isEmpty else { return }
        photos.removeAll { removed.contains($0.id) }
        for index in albums.indices {
            albums[index].photoIDs.removeAll { removed.contains($0) }
        }
        selectedIDs.subtract(removed)
        if let info = infoPhoto, removed.contains(info.id) { infoPhoto = nil }
        if case .detail(let pageIDs)? = path.last {
            let remaining = pageIDs.filter { id in photo(id) != nil }
            if remaining.isEmpty {
                path.removeLast()
            } else {
                detailIndex = min(detailIndex, remaining.count - 1)
            }
        }
        // A place whose last photo went loses its chip, so its filter lets go.
        if !filters.contains(filter) { filter = .all }
        if selecting != nil { endSelecting() }
        toast = IMToast.Item(
            text: removed.count == 1 ? "Photo deleted" : "\(photoCount(removed.count)) deleted",
            systemImage: "trash.fill"
        )
    }

    /// Removes the album and pops its panel; its photos stay in the library.
    private func deleteAlbum(_ id: UUID) {
        albums.removeAll { $0.id == id }
        if let index = path.firstIndex(of: .album(id)) {
            path.removeSubrange(index...)
        }
        toast = IMToast.Item(text: "Album deleted", systemImage: "trash.fill")
    }
}
