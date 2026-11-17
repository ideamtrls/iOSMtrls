import SwiftUI

/// A sample photo for a catalog page, from Wikimedia Commons at a thumbnail
/// at least `width` px wide (a photo that fills a tall frame passes the
/// frame's `height` too, and the larger side is asked for). Every catalog
/// page asks for its photos here, so `-demoArtwork night` — a Debug launch
/// argument the screenshot tool passes for dark-mode shots — swaps the whole
/// catalog to each photo's night file, and a component's light and dark
/// pictures show different artwork. The scenes keep their own art.
func catalogPhoto(_ photo: CatalogPhoto, _ width: Int, _ height: Int? = nil) -> URL? {
    commonsPhoto(showsNightArtwork ? photo.night : photo.day, width: max(width, height ?? 0))
}

private let showsNightArtwork: Bool = {
    #if DEBUG
    UserDefaults.standard.string(forKey: "demoArtwork") == "night"
    #else
    false
    #endif
}()

/// The catalog's sample photos, each a pair of Wikimedia Commons files: `day`
/// by default, `night` under `-demoArtwork night`. Every file is distinct.
enum CatalogPhoto: Hashable, Sendable {
    case orchard, cobalt, ada, mountain, coast, brooklyn
    case morningWalk, longWeekend, fieldTrip, lowTide, nightOut

    var day: String {
        switch self {
        case .orchard: "Schenna (IT), Apfelplantage -- 2026 -- 4066.jpg"
        case .cobalt: "Mountain lake, Mylgval mountain cirque, Western Caucasus.jpg"
        case .ada: "Ada Lovelace portrait.jpg"
        case .mountain: "Val de Funes cun la Odles d'auton Südtirol.jpg"
        case .coast: "Tidepools in Santa Cruz at low tide.jpg"
        case .brooklyn: "Autumn in Prospect Park (14035p).jpg"
        case .morningWalk: "Tübingen - Neckarinsel - Blick entlang Neckar im Herbst.jpg"
        case .longWeekend: "Canoes on Seyhan Dam, Adana 05.jpg"
        case .fieldTrip: "Hortus Haren (Groningen) 13-12-2025. (actm.) 02.jpg"
        case .lowTide: "Chapel Rock July 2026 04.jpg"
        case .nightOut: "Illuminated facade of a 3-storey restaurant with Japanese signs and red paper lanterns, Chiyoda, Tokyo.jpg"
        }
    }

    var night: String {
        switch self {
        case .orchard: "Hydrangea macrophylla in front of Seongsan Ilchulbong volcano at blue hour in Jeju Island South Korea.jpg"
        case .cobalt: "Basilica Sancti Petri blue hour.jpg"
        case .ada: "Ada Byron daguerreotype by Antoine Claudet 1843 or 1850.jpg"
        case .mountain: "036 Milky Way during Perseids seen from Oeschinensee with water reflections Photo by Giles Laurent.jpg"
        case .coast: "Latarnia morska w Kolobrzegu.jpg"
        case .brooklyn: "Brooklyn Bridge - 03.jpg"
        case .morningWalk: "Münster, Prinzipalmarkt, Arkaden -- 2021 -- 8931-3.jpg"
        case .longWeekend: "Stuttgart - West - Johanneskirche im Feuersee zur blauen Stunde.jpg"
        case .fieldTrip: "Kimono Forest at night, Arashiyama Station, Arashiyama, Kyoto, Japan.jpg"
        case .lowTide: "Illuminated Woljeonggyo Bridge at blue hour in Gyeongju South Korea.jpg"
        case .nightOut: "Buildings with colorful neon street signs at blue hour, Shinjuku, Tokyo.jpg"
        }
    }
}

/// A picture of a chosen subject, from Wikimedia Commons by its file name
/// (the file's page there credits its author and license), as a thumbnail at
/// least `width` px wide — Commons serves its nearest standard size up.
func commonsPhoto(_ file: String, width: Int = 1000) -> URL? {
    guard let name = file.addingPercentEncoding(withAllowedCharacters: .alphanumerics) else { return nil }
    return URL(string: "https://commons.wikimedia.org/wiki/Special:FilePath/\(name)?width=\(width)")
}

/// A wide photo for a catalog page, picked per appearance: lakes, valleys,
/// peaks and gardens in daylight color in light mode, the same kinds of
/// places at dusk and blue hour in dark mode, all vetted Wikimedia Commons
/// files. A view reads its `colorScheme` and asks
/// `url(for:)`, so the art follows the appearance itself.
struct CatalogArt: Sendable {
    let day: String
    let night: String

    func url(for scheme: ColorScheme) -> URL? {
        commonsPhoto(scheme == .dark ? night : day)
    }

    static let mountain = CatalogArt(
        day: "Lago di Braies South Tyrol 9.jpg",
        night: "Mount Everest Peak Rising High Above Dusk Clouds.jpg"
    )
    static let valley = CatalogArt(
        day: "Bergtocht van parkeerplaats bij centrale Malga Mare naar Lago Lungo. Uitzicht over Val Venezia vanaf Posto di Avvistamento Pian Venezia 04.jpg",
        night: "Neckarsulm - Scheuerberg - Blick vom SW-Hang kurz nach Sonnenuntergang.jpg"
    )
    static let forest = CatalogArt(
        day: "Evening sunlight through the trees, Epping Forest - geograph.org.uk - 7865603.jpg",
        night: "Loblolly Pine during blue hour LR, Virginia Beach VA.jpg"
    )
    static let peaks = CatalogArt(
        day: "Mastle cun Odles Gherdëina.jpg",
        night: "Lower Manhattan from Jersey City November 2014 panorama 3.jpg"
    )
    static let garden = CatalogArt(
        day: "2020 Japanese Garden in Moscow - Autumn Colors 02.jpg",
        night: "Water reflection of Donggung Palace in Wolji Pond at blue hour in Gyeongju South Korea.jpg"
    )
}
