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
    let file: String          // a Wikimedia Commons file name
    let takenAt: Date
    let place: PhotoPlace
    let camera: String
    let lens: String
    let exposure: String      // "ƒ/2.8 · 1/250 s"
    let iso: String           // "200"
    let pixelSize: String     // "5000 × 3333", the file's own
    let fileSize: String      // "6.1 MB"
    let keywords: [String]    // capitalized words describing the picture
    var isFavorite: Bool

    var thumbURL: URL? { commonsPhoto(file, width: 360) }
    var fullURL: URL? { commonsPhoto(file, width: 1200) }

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
    _ id: Int, file: String, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int,
    _ place: PhotoPlace, _ camera: String, _ lens: String, _ exposure: String, _ iso: String,
    _ pixelSize: String, _ fileSize: String, _ keywords: [String], _ isFavorite: Bool
) -> PhotoItem {
    let takenAt = Calendar(identifier: .gregorian).date(from: DateComponents(
        year: 2026, month: month, day: day, hour: hour, minute: minute
    )) ?? .distantPast
    return PhotoItem(
        id: id, file: file, takenAt: takenAt, place: place, camera: camera, lens: lens,
        exposure: exposure, iso: iso, pixelSize: pixelSize, fileSize: fileSize, keywords: keywords,
        isFavorite: isFavorite
    )
}

/// 30 photos, newest first (August–October 2026).
let photosSampleLibrary: [PhotoItem] = [
    photo(1, file: "Prospect Park New York October 2015 003.jpg", 10, 24, 8, 12, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/120\u{00A0}s", "80", "4740 × 3160", "7.8\u{00A0}MB", ["Park", "Autumn", "Trees"], true),
    photo(2, file: "NY city skyline and Brooklyn Bridge-20090518-RM-203224.jpg", 10, 21, 19, 48, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/30\u{00A0}s", "640", "4000 × 3000", "7.0\u{00A0}MB", ["Bridge", "Skyline", "Evening"], false),
    photo(3, file: "Togetsu-kyo bridge at dusk, Kyoto, Japan.jpg", 10, 17, 17, 31, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/5.6 · 1/125\u{00A0}s", "400", "5863 × 3909", "5.3\u{00A0}MB", ["Bridge", "River", "Dusk"], false),
    photo(4, file: "Wooden and bamboo facades of dwellings with sudare in a cobbled street of Gion, perspective effect with vanishing point, Kyoto, Japan.jpg", 10, 15, 11, 5, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/2 · 1/500\u{00A0}s", "200", "5722 × 3815", "10.9\u{00A0}MB", ["Street", "Wood", "Bamboo"], false),
    photo(5, file: "Stone bridge leading to a cemetery surrounded by trees in the compounds of Chion-in Kyoto Japan.jpg", 10, 13, 10, 22, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/250\u{00A0}s", "160", "6309 × 4206", "23.8\u{00A0}MB", ["Stone Bridge", "Trees"], true),
    photo(6, file: "Moss lawn in Kyoto, Japan.jpg", 10, 12, 14, 40, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/2 · 1/320\u{00A0}s", "125", "3088 × 2056", "4.2\u{00A0}MB", ["Moss", "Garden"], false),
    photo(7, file: "Dry-sand Zen garden made of beige stripes a sunny day at Higashiyama Jisho-ji Buddhist temple Ginkaku-ji Kyoto Japan.jpg", 10, 10, 9, 17, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/500\u{00A0}s", "125", "6616 × 4416", "18.3\u{00A0}MB", ["Sand", "Garden", "Temple"], false),
    photo(8, file: "Bamboo Forest, Arashiyama, Kyoto, Japan.jpg", 10, 9, 15, 53, .kyoto, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/4 · 1/60\u{00A0}s", "800", "6558 × 4372", "17.2\u{00A0}MB", ["Bamboo", "Forest", "Path"], true),
    photo(9, file: "Brooklyn Bridge - 03.jpg", 10, 4, 21, 6, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "400", "2000 × 3000", "4.9\u{00A0}MB", ["Bridge", "Tower", "Cables"], false),
    photo(10, file: "Manhattan Bridge from Washington Street, Dumbo, Brooklyn, New York.jpg", 10, 2, 13, 26, .brooklyn, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/5.6 · 1/250\u{00A0}s", "200", "7217 × 10826", "52.5\u{00A0}MB", ["Street", "Brick", "Cobblestones"], false),
    photo(11, file: "Bluebells in the Brooklyn Botanic Garden (42915p).jpg", 9, 28, 9, 44, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "250", "7532 × 3121", "25.9\u{00A0}MB", ["Garden", "Bluebells"], false),
    photo(12, file: "Azulejo facade in Rua de São Bento - Lisbon - Portugal.jpg", 9, 26, 16, 2, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/500\u{00A0}s", "125", "4609 × 4128", "16.6\u{00A0}MB", ["Tiles", "Facade"], true),
    photo(13, file: "Blue door, Avenida Guerra Junqueiro, Lisbon, Portugal julesvernex2.jpg", 9, 25, 11, 37, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/4 · 1/250\u{00A0}s", "200", "3949 × 4840", "12.7\u{00A0}MB", ["Door", "Blue"], false),
    photo(14, file: "View from Castelo de S. Jorge - Lisbon - Portugal.jpg", 9, 23, 18, 15, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/320\u{00A0}s", "125", "6112 × 4075", "24.1\u{00A0}MB", ["Rooftops", "Old Town", "River"], false),
    photo(15, file: "Eborense ferry at sunset, Estação Fluvial de Belém, Lisbon, Portugal julesvernex2.jpg", 9, 22, 19, 3, .lisbon, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/250\u{00A0}s", "50", "4104 × 2736", "2.4\u{00A0}MB", ["Ferry", "River", "Sunset"], false),
    photo(16, file: "Brooklyn-Manhattan-Williamsburg-Bridges at Sunset 2021-06-15 19-31.jpg", 9, 20, 20, 19, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "800", "12001 × 2904", "30.0\u{00A0}MB", ["Bridges", "River", "Sunset"], false),
    photo(17, file: "Torre Belém April 2009-4a.jpg", 9, 18, 12, 48, .lisbon, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/1600\u{00A0}s", "50", "5035 × 4805", "18.5\u{00A0}MB", ["Tower", "River", "Stone"], false),
    photo(18, file: "View of Lisbon and Tejo - 01.jpg", 9, 16, 15, 10, .lisbon, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/1000\u{00A0}s", "160", "5806 × 3871", "15.7\u{00A0}MB", ["City", "River"], false),
    photo(19, file: "Williamsburg Bridge, New York City, 20231001 1054 0984.jpg", 9, 11, 8, 31, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/500\u{00A0}s", "64", "4401 × 2938", "11.5\u{00A0}MB", ["Bridge", "River", "Steel"], false),
    photo(20, file: "Mute swan cygnet pontoon in Prospect Park (80364).jpg", 9, 5, 17, 22, .brooklyn, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/2.8 · 1/250\u{00A0}s", "200", "4605 × 3014", "16.0\u{00A0}MB", ["Swan", "Pond"], true),
    photo(21, file: "View of Manhattan from Brooklyn Bridge Park, New York City, 20231005 0912 2144.jpg", 8, 30, 18, 40, .brooklyn, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/500\u{00A0}s", "125", "5719 × 3818", "20.0\u{00A0}MB", ["Skyline", "Pier", "River"], false),
    photo(22, file: "Thunderbolt Coney Island 2.jpg", 8, 27, 12, 14, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/2000\u{00A0}s", "50", "4566 × 2962", "7.4\u{00A0}MB", ["Roller Coaster", "Coney Island"], false),
    photo(23, file: "View from Reynisfjara towards Mýrdalsjökull, Iceland, 20230501 1658 4068.jpg", 8, 22, 13, 56, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/400\u{00A0}s", "160", "5640 × 3765", "20.3\u{00A0}MB", ["Glacier", "Beach", "Mountains"], false),
    photo(24, file: "Iceland - 2017-02-22 - Gullfoss - 3677.jpg", 8, 21, 11, 9, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/11 · 1/60\u{00A0}s", "100", "5184 × 2916", "13.2\u{00A0}MB", ["Waterfall", "Ice", "Canyon"], true),
    photo(25, file: "Reserva natural de Vatnsfjörður, Vestfirðir, Islandia, 2014-08-14, DD 113.JPG", 8, 20, 9, 35, .reykjavik, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/500\u{00A0}s", "50", "5615 × 3056", "7.8\u{00A0}MB", ["Fjord", "Water", "Mountains"], false),
    photo(26, file: "Remote view of Dyrhólaey from road number 215 in Iceland, 20240720 0824 2821.jpg", 8, 19, 16, 24, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/8 · 1/320\u{00A0}s", "100", "5220 × 3485", "16.3\u{00A0}MB", ["Coast", "Headland", "Sea"], false),
    photo(27, file: "Reynisdrangar basalt rocks.jpg", 8, 18, 14, 2, .reykjavik, "Fujifilm X-T5", "XF 23mm F1.4", "ƒ/11 · 1/250\u{00A0}s", "100", "4928 × 3264", "7.8\u{00A0}MB", ["Beach", "Rocks", "Sea Stacks"], true),
    photo(28, file: "Látrabjarg Vestfirðir Iceland.jpg", 8, 17, 10, 47, .reykjavik, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/1250\u{00A0}s", "50", "3744 × 5616", "19.9\u{00A0}MB", ["Cliffs", "Sea", "Horizon"], false),
    photo(29, file: "Cooper's hawk in Prospect Park (22513).jpg", 8, 9, 20, 28, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/60\u{00A0}s", "200", "3179 × 4396", "6.1\u{00A0}MB", ["Hawk", "Park"], false),
    photo(30, file: "Coney Island Boardwalk 1.jpg", 8, 3, 19, 52, .brooklyn, "iPhone 17 Pro", "24\u{00A0}mm ƒ/1.78", "ƒ/1.78 · 1/30\u{00A0}s", "500", "4196 × 1820", "3.4\u{00A0}MB", ["Boardwalk", "Beach"], false),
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
