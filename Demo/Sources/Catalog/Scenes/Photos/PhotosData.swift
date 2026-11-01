import Foundation

/// Value types + curated sample data for the Photos scene. Pure data — no
/// views. Favorites is never stored: the Library's Favorites filter reads
/// `PhotoItem.isFavorite`.

/// The four places the library was shot in, one per stretch of the summer.
enum PhotoPlace: String, CaseIterable, Identifiable {
    case brooklyn, kyoto, lisbon, reykjavik

    var id: String { rawValue }

    var title: String {
        switch self {
        case .brooklyn: "Brooklyn"
        case .kyoto: "Kyoto"
        case .lisbon: "Lisbon"
        case .reykjavik: "Reykjavík"
        }
    }

    var detail: String {
        switch self {
        case .brooklyn: "Brooklyn, New York"
        case .kyoto: "Kyoto, Japan"
        case .lisbon: "Lisbon, Portugal"
        case .reykjavik: "Reykjavík, Iceland"
        }
    }
}

struct PhotoItem: Identifiable, Hashable {
    let id: Int
    let imageID: Int
    let takenAt: Date
    let place: PhotoPlace
    let camera: String
    let lens: String
    let exposure: String      // "ƒ/2.8 · 1/250 s"
    let iso: String           // "200"
    let pixelSize: String     // "5000 × 3333"
    let fileSize: String      // "6.1 MB"
    let keywords: [String]    // capitalized words describing the picture
    var isFavorite: Bool

    var thumbURL: URL? { URL(string: "https://picsum.photos/id/\(imageID)/360/360") }
    var fullURL: URL? { URL(string: "https://picsum.photos/id/\(imageID)/1200/1200") }

    /// Grouping key + section header, e.g. "October 2026".
    var monthTitle: String {
        takenAt.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "en_US")))
    }

    /// The detail's caption, e.g. "Saturday, October 10 \u{00B7} 7:42 AM", in a fixed
    /// en_US format like the rest of the scene's dates.
    var captionDate: String {
        let en = Locale(identifier: "en_US")
        let day = takenAt.formatted(.dateTime.weekday(.wide).month(.wide).day().locale(en))
        let time = takenAt.formatted(.dateTime.hour().minute().locale(en))
        return "\(day) \u{00B7} \(time)"
    }

    /// The Info sheet's date row, e.g. "October 10, 2026".
    var fullDate: String {
        takenAt.formatted(.dateTime.month(.wide).day().year().locale(Locale(identifier: "en_US")))
    }

    /// VoiceOver name: place and date, e.g. "Kyoto, October 10, 2026".
    var accessibilityName: String {
        let date = takenAt.formatted(.dateTime.month(.wide).day().year().locale(Locale(identifier: "en_US")))
        return "\(place.title), \(date)"
    }
}

struct PhotoAlbum: Identifiable, Hashable {
    let id: UUID
    let name: String
    var photoIDs: [Int]

    init(id: UUID = UUID(), name: String, photoIDs: [Int]) {
        self.id = id
        self.name = name
        self.photoIDs = photoIDs
    }
}

private func photo(
    _ id: Int, imageID: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int,
    _ place: PhotoPlace, _ camera: String, _ lens: String, _ exposure: String, _ iso: String,
    _ pixelSize: String, _ fileSize: String, _ keywords: [String], _ isFavorite: Bool
) -> PhotoItem {
    let takenAt = Calendar(identifier: .gregorian).date(from: DateComponents(
        year: 2026, month: month, day: day, hour: hour, minute: minute
    )) ?? .distantPast
    return PhotoItem(
        id: id, imageID: imageID, takenAt: takenAt, place: place, camera: camera, lens: lens,
        exposure: exposure, iso: iso, pixelSize: pixelSize, fileSize: fileSize, keywords: keywords,
        isFavorite: isFavorite
    )
}

/// 30 photos, newest first (August–October 2026).
let photosSampleLibrary: [PhotoItem] = [
    photo(1, imageID: 63, 10, 24, 8, 12, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/120\u{00A0}s", "80", "5000 × 2813", "7.8\u{00A0}MB", ["Coffee", "Table"], true),
    photo(2, imageID: 56, 10, 21, 19, 48, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/30\u{00A0}s", "640", "2880 × 1920", "4.0\u{00A0}MB", ["Lights", "Evening"], false),
    photo(3, imageID: 83, 10, 17, 17, 31, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/5.6 · 1/125\u{00A0}s", "400", "2560 × 1920", "3.7\u{00A0}MB", ["Forest", "Dusk"], false),
    photo(4, imageID: 80, 10, 15, 11, 5, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/2 · 1/500\u{00A0}s", "200", "3888 × 2592", "6.0\u{00A0}MB", ["Pine Cones", "Wood"], false),
    photo(5, imageID: 28, 10, 13, 10, 22, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/250\u{00A0}s", "160", "4928 × 3264", "8.7\u{00A0}MB", ["Stream", "Rocks", "Forest"], true),
    photo(6, imageID: 19, 10, 12, 14, 40, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/2 · 1/320\u{00A0}s", "125", "2500 × 1667", "3.4\u{00A0}MB", ["Moss", "Garden"], false),
    photo(7, imageID: 17, 10, 10, 9, 17, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/500\u{00A0}s", "125", "2500 × 1667", "3.4\u{00A0}MB", ["Path", "Garden", "Trees"], false),
    photo(8, imageID: 81, 10, 9, 15, 53, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/4 · 1/60\u{00A0}s", "800", "5000 × 3250", "8.8\u{00A0}MB", ["Trees", "Path"], true),
    photo(9, imageID: 43, 10, 4, 21, 6, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "400", "1280 × 831", "2.0\u{00A0}MB", ["Bridge", "Skyline", "Night"], false),
    photo(10, imageID: 57, 10, 2, 13, 26, .brooklyn, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/5.6 · 1/250\u{00A0}s", "200", "2448 × 3264", "5.1\u{00A0}MB", ["Street", "Brick", "Cobblestones"], false),
    photo(11, imageID: 42, 9, 28, 9, 44, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "250", "3456 × 2304", "5.1\u{00A0}MB", ["Cafe", "Coffee", "Table"], false),
    photo(12, imageID: 32, 9, 26, 16, 2, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/500\u{00A0}s", "125", "4032 × 3024", "7.0\u{00A0}MB", ["Bench", "Tiles", "Wall"], true),
    photo(13, imageID: 78, 9, 25, 11, 37, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/4 · 1/250\u{00A0}s", "200", "1584 × 2376", "3.2\u{00A0}MB", ["Door", "Stone"], false),
    photo(14, imageID: 61, 9, 23, 18, 15, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/320\u{00A0}s", "125", "3264 × 2448", "5.1\u{00A0}MB", ["Rooftops", "Old Town", "River"], false),
    photo(15, imageID: 62, 9, 22, 19, 3, .lisbon, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/250\u{00A0}s", "50", "2000 × 1333", "2.7\u{00A0}MB", ["Hills", "Haze", "Sunset"], false),
    photo(16, imageID: 23, 9, 20, 20, 19, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "800", "3887 × 4899", "9.0\u{00A0}MB", ["Dinner", "Forks"], false),
    photo(17, imageID: 37, 9, 18, 12, 48, .lisbon, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/1600\u{00A0}s", "50", "2000 × 1333", "2.7\u{00A0}MB", ["Coast", "Flowers", "Sea"], false),
    photo(18, imageID: 44, 9, 16, 15, 10, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/1000\u{00A0}s", "160", "4272 × 2848", "7.0\u{00A0}MB", ["Beach", "Haze"], false),
    photo(19, imageID: 88, 9, 11, 8, 31, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/500\u{00A0}s", "64", "1280 × 1707", "2.5\u{00A0}MB", ["Avenue", "Traffic", "Rooftop"], false),
    photo(20, imageID: 76, 9, 5, 17, 22, .brooklyn, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/2.8 · 1/250\u{00A0}s", "200", "4912 × 3264", "8.7\u{00A0}MB", ["Bicycle", "Shed", "Wood"], true),
    photo(21, imageID: 68, 8, 30, 18, 40, .brooklyn, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/500\u{00A0}s", "125", "4608 × 3072", "7.9\u{00A0}MB", ["Pier", "Lamp", "Clouds"], false),
    photo(22, imageID: 52, 8, 27, 12, 14, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/2000\u{00A0}s", "50", "1280 × 853", "2.0\u{00A0}MB", ["Boardwalk", "Planks"], false),
    photo(23, imageID: 79, 8, 22, 13, 56, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/400\u{00A0}s", "160", "2000 × 3011", "4.2\u{00A0}MB", ["Mountain", "Trail", "Ridge"], false),
    photo(24, imageID: 15, 8, 21, 11, 9, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/11 · 1/60\u{00A0}s", "100", "2500 × 1667", "3.4\u{00A0}MB", ["Waterfall", "Rocks", "Moss"], true),
    photo(25, imageID: 11, 8, 20, 9, 35, .reykjavik, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/500\u{00A0}s", "50", "2500 × 1667", "3.4\u{00A0}MB", ["Valley", "Fog", "River"], false),
    photo(26, imageID: 13, 8, 19, 16, 24, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/320\u{00A0}s", "100", "2500 × 1667", "3.4\u{00A0}MB", ["Coast", "Pebbles", "Sea"], false),
    photo(27, imageID: 12, 8, 18, 14, 2, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/11 · 1/250\u{00A0}s", "100", "2500 × 1667", "3.4\u{00A0}MB", ["Beach", "Rocks", "Island"], true),
    photo(28, imageID: 14, 8, 17, 10, 47, .reykjavik, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/1250\u{00A0}s", "50", "2500 × 1667", "3.4\u{00A0}MB", ["Sea", "Rocks", "Horizon"], false),
    photo(29, imageID: 39, 8, 9, 20, 28, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "200", "3456 × 2304", "5.1\u{00A0}MB", ["Records", "Turntable"], false),
    photo(30, imageID: 84, 8, 3, 19, 52, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/30\u{00A0}s", "500", "1280 × 848", "2.0\u{00A0}MB", ["Bridge", "Dusk"], false),
]

/// The four manual albums; the first photo of each is its cover. Favorites
/// is NOT here — it is derived, so it can never drift out of sync.
let photosSampleAlbums: [PhotoAlbum] = [
    PhotoAlbum(name: "Trips 2026", photoIDs: [7, 3, 4, 5, 6, 8, 12, 13, 14, 15, 17, 18, 23, 24, 25, 26, 27, 28]),
    PhotoAlbum(name: "Around Brooklyn", photoIDs: [9, 10, 19, 22, 21, 30, 2, 1, 11, 16, 29, 20]),
    PhotoAlbum(name: "Coast and Water", photoIDs: [27, 24, 25, 26, 28, 18, 17, 30, 9]),
    PhotoAlbum(name: "Quiet Corners", photoIDs: [11, 1, 12, 13, 6, 20, 29]),
]

/// "1 photo" / "n photos" — count labels shown on the library header,
/// album cards, and album-picker rows.
func photoCount(_ count: Int) -> String {
    count == 1 ? "1 photo" : "\(count) photos"
}
