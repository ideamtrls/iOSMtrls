import Foundation

/// Value types + curated sample data for the Gallery scene. Pure data — no
/// views. Favorites is never stored: the scene derives it from
/// `GalleryPhoto.isFavorite`.
struct GalleryPhoto: Identifiable {
    let id: Int
    let title: String
    let month: String        // grouping key + section header, e.g. "May 2026"
    let date: String         // display line, e.g. "May 14, 2026"
    let location: String
    let camera: String
    let fileSize: String
    let tags: [String]       // plain keywords — no hashtags
    var isFavorite: Bool = false

    var thumbURL: URL? { URL(string: "https://picsum.photos/seed/iosmtrls-\(id)/240/240") }
    var fullURL: URL? { URL(string: "https://picsum.photos/seed/iosmtrls-\(id)/600/600") }
}

struct GalleryAlbum: Identifiable {
    let name: String
    var photoIDs: [Int]
    var id: String { name }
}

/// Month display order, newest first. Grouping iterates this list, not the
/// photo array, so a refresh shuffle reorders photos within a month but can
/// never reorder the months themselves.
let galleryMonths = ["May 2026", "April 2026", "March 2026"]

let galleryPhotos: [GalleryPhoto] = [
    // May 2026
    .init(id: 1,  title: "Morning",    month: "May 2026",   date: "May 26, 2026",   location: "Kyoto, JP",       camera: "Fujifilm X-T5",  fileSize: "3.1 MB", tags: ["travel", "film"]),
    .init(id: 2,  title: "Drift",      month: "May 2026",   date: "May 24, 2026",   location: "Lisbon, PT",      camera: "iPhone 17 Pro",  fileSize: "2.4 MB", tags: ["street"]),
    .init(id: 3,  title: "Stillness",  month: "May 2026",   date: "May 21, 2026",   location: "Halifax, NS",     camera: "iPhone 17 Pro",  fileSize: "4.0 MB", tags: ["family", "home"]),
    .init(id: 4,  title: "Window",     month: "May 2026",   date: "May 18, 2026",   location: "Kyoto, JP",       camera: "Fujifilm X-T5",  fileSize: "2.8 MB", tags: ["travel", "light"]),
    .init(id: 5,  title: "Departure",  month: "May 2026",   date: "May 14, 2026",   location: "Kyoto, JP",       camera: "iPhone 17 Pro",  fileSize: "3.6 MB", tags: ["travel"]),
    .init(id: 6,  title: "Whiteboard", month: "May 2026",   date: "May 12, 2026",   location: "Brooklyn, NY",    camera: "iPhone 17 Pro",  fileSize: "1.9 MB", tags: ["work"]),
    .init(id: 7,  title: "Salt",       month: "May 2026",   date: "May 9, 2026",    location: "Valparaíso, CL",  camera: "Fujifilm X-T5",  fileSize: "5.2 MB", tags: ["texture", "film"]),
    .init(id: 8,  title: "Field",      month: "May 2026",   date: "May 7, 2026",    location: "Innsbruck, AT",   camera: "Fujifilm X-T5",  fileSize: "4.4 MB", tags: ["hills", "light"]),
    .init(id: 9,  title: "Bridge",     month: "May 2026",   date: "May 5, 2026",    location: "Trieste, IT",     camera: "iPhone 17 Pro",  fileSize: "3.3 MB", tags: ["travel", "water"]),
    .init(id: 10, title: "Quiet",      month: "May 2026",   date: "May 3, 2026",    location: "Hobart, AU",      camera: "Fujifilm X-T5",  fileSize: "2.2 MB", tags: ["quiet", "film"]),
    .init(id: 11, title: "Crowd",      month: "May 2026",   date: "May 1, 2026",    location: "Brooklyn, NY",    camera: "iPhone 17 Pro",  fileSize: "2.9 MB", tags: ["street", "friends"]),
    // April 2026
    .init(id: 12, title: "Switchback", month: "April 2026", date: "April 28, 2026", location: "Innsbruck, AT",   camera: "Fujifilm X-T5",  fileSize: "4.8 MB", tags: ["hills", "travel"]),
    .init(id: 13, title: "Threshold",  month: "April 2026", date: "April 25, 2026", location: "Marfa, TX",       camera: "iPhone 17 Pro",  fileSize: "2.1 MB", tags: ["light"]),
    .init(id: 14, title: "Harbor",     month: "April 2026", date: "April 22, 2026", location: "Stavanger, NO",   camera: "Fujifilm X-T5",  fileSize: "3.9 MB", tags: ["water", "travel"]),
    .init(id: 15, title: "Sunday",     month: "April 2026", date: "April 19, 2026", location: "Halifax, NS",     camera: "iPhone 17 Pro",  fileSize: "2.6 MB", tags: ["family"]),
    .init(id: 16, title: "Ledger",     month: "April 2026", date: "April 16, 2026", location: "Brooklyn, NY",    camera: "iPhone 17 Pro",  fileSize: "1.7 MB", tags: ["work", "texture"]),
    .init(id: 17, title: "Fog",        month: "April 2026", date: "April 13, 2026", location: "Reykjavík, IS",   camera: "Fujifilm X-T5",  fileSize: "4.1 MB", tags: ["quiet", "light"]),
    .init(id: 18, title: "Porch",      month: "April 2026", date: "April 10, 2026", location: "Marfa, TX",       camera: "iPhone 17 Pro",  fileSize: "3.0 MB", tags: ["family", "home"]),
    .init(id: 19, title: "Signal",     month: "April 2026", date: "April 7, 2026",  location: "Lisbon, PT",      camera: "iPhone 17 Pro",  fileSize: "2.5 MB", tags: ["street", "film"]),
    .init(id: 20, title: "Draft",      month: "April 2026", date: "April 4, 2026",  location: "Brooklyn, NY",    camera: "iPhone 17 Pro",  fileSize: "1.8 MB", tags: ["work"]),
    .init(id: 21, title: "Shore",      month: "April 2026", date: "April 2, 2026",  location: "Hobart, AU",      camera: "Fujifilm X-T5",  fileSize: "5.0 MB", tags: ["water", "quiet", "film"]),
    // March 2026
    .init(id: 22, title: "Thaw",       month: "March 2026", date: "March 29, 2026", location: "Reykjavík, IS",   camera: "Fujifilm X-T5",  fileSize: "4.6 MB", tags: ["travel", "water"]),
    .init(id: 23, title: "Passage",    month: "March 2026", date: "March 25, 2026", location: "Kyoto, JP",       camera: "Fujifilm X-T5",  fileSize: "3.4 MB", tags: ["travel", "street"]),
    .init(id: 24, title: "Ember",      month: "March 2026", date: "March 21, 2026", location: "Marfa, TX",       camera: "iPhone 17 Pro",  fileSize: "2.7 MB", tags: ["light", "quiet"]),
    .init(id: 25, title: "Kitchen",    month: "March 2026", date: "March 18, 2026", location: "Halifax, NS",     camera: "iPhone 17 Pro",  fileSize: "2.3 MB", tags: ["family", "home"]),
    .init(id: 26, title: "Grain",      month: "March 2026", date: "March 14, 2026", location: "Valparaíso, CL",  camera: "Fujifilm X-T5",  fileSize: "5.5 MB", tags: ["texture", "film"]),
    .init(id: 27, title: "Overlook",   month: "March 2026", date: "March 11, 2026", location: "Innsbruck, AT",   camera: "Fujifilm X-T5",  fileSize: "4.2 MB", tags: ["hills", "travel", "light"]),
    .init(id: 28, title: "Corner",     month: "March 2026", date: "March 7, 2026",  location: "Trieste, IT",     camera: "iPhone 17 Pro",  fileSize: "2.0 MB", tags: ["street"]),
    .init(id: 29, title: "Study",      month: "March 2026", date: "March 4, 2026",  location: "Brooklyn, NY",    camera: "iPhone 17 Pro",  fileSize: "1.6 MB", tags: ["work", "quiet"]),
    .init(id: 30, title: "Low Tide",   month: "March 2026", date: "March 1, 2026",  location: "Stavanger, NO",   camera: "Fujifilm X-T5",  fileSize: "4.9 MB", tags: ["water", "film"]),
]

/// The four manual albums. Favorites is NOT here — it is derived, so it can
/// never be added to, reordered against, or drift out of sync.
let galleryAlbums: [GalleryAlbum] = [
    .init(name: "Travel 2026", photoIDs: [1, 4, 5, 9, 12, 14, 22, 23, 27]),
    .init(name: "Family",      photoIDs: [3, 15, 18, 25]),
    .init(name: "Inspiration", photoIDs: [7, 8, 13, 17, 21, 24, 26, 30]),
    .init(name: "Work",        photoIDs: [6, 16, 20, 29]),
]

/// "1 photo" / "n photos" — count labels shown on the library header,
/// album cards, and album-picker rows.
func galleryPhotoCount(_ count: Int) -> String {
    count == 1 ? "1 photo" : "\(count) photos"
}
