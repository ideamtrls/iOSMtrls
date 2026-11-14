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
    case orchard, cobalt, ada, mountain, coast
    case morningWalk, longWeekend, fieldTrip, lowTide, nightOut

    var day: String {
        switch self {
        case .orchard: "Schenna (IT), Apfelplantage -- 2026 -- 4066.jpg"
        case .cobalt: "Mountain lake, Mylgval mountain cirque, Western Caucasus.jpg"
        case .ada: "Ada Lovelace portrait.jpg"
        case .mountain: "Mountains in snow, Mountain lake, Chola Valley, Nepal, Himalayas.jpg"
        case .coast: "Tidepools in Santa Cruz at low tide.jpg"
        case .morningWalk: "Path Mist Daribokgre Nokrek West Garo Oct24 A7CR 03594.jpg"
        case .longWeekend: "Åmotdalshytta tourist cabin under Snøhetta.jpg"
        case .fieldTrip: "Natural History Museum Main Hall, London, UK - Diliff.jpg"
        case .lowTide: "Ocean beach at low tide against the sun.jpg"
        case .nightOut: "Times Square nachts-20120518-RM-015143.jpg"
        }
    }

    var night: String {
        switch self {
        case .orchard: "Full moon in the evening in the dry paddy fields of Don Det Laos.jpg"
        case .cobalt: "Basilica Sancti Petri blue hour.jpg"
        case .ada: "Ada Byron daguerreotype by Antoine Claudet 1843 or 1850.jpg"
        case .mountain: "036 Milky Way during Perseids seen from Oeschinensee with water reflections Photo by Giles Laurent.jpg"
        case .coast: "Ferry light trail, Rostock.jpg"
        case .morningWalk: "018 Human looking at the stars during Perseids with the Milky Way in the background Photo by Giles Laurent.jpg"
        case .longWeekend: "Campfire and sparks in Anttoora 3.jpg"
        case .fieldTrip: "Kimono Forest at night, Arashiyama Station, Arashiyama, Kyoto, Japan.jpg"
        case .lowTide: "2017-04 Circumpolar trails sunset at La Hague lighthouse.jpg"
        case .nightOut: "Manhattan at night south of Rockefeller Center (11239).jpg"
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

/// A wide photo for a catalog page, picked per appearance: snowy mountains
/// and forests in light mode, New York at night in dark mode, all vetted
/// Wikimedia Commons files. A view reads its `colorScheme` and asks
/// `url(for:)`, so the art follows the appearance itself.
struct CatalogArt: Sendable {
    let day: String
    let night: String

    func url(for scheme: ColorScheme) -> URL? {
        commonsPhoto(scheme == .dark ? night : day)
    }

    static let mountain = CatalogArt(
        day: "Cheops Mountain seen the Sir Donald Trail.jpg",
        night: "New-York-City-night-skyline-September-2014.jpg"
    )
    static let valley = CatalogArt(
        day: "Snowy Landscape - Ftan, Scuol.jpg",
        night: "Manhattan from Weehawken, NJ.jpg"
    )
    static let forest = CatalogArt(
        day: "Evening sunlight through the trees, Epping Forest - geograph.org.uk - 7865603.jpg",
        night: "New York City Skyline from Brooklyn.jpg"
    )
    static let peaks = CatalogArt(
        day: "Vihren & Kutelo Pirin Mountains Bulgaria 2025.jpg",
        night: "Lower Manhattan from Jersey City November 2014 panorama 3.jpg"
    )
    static let winter = CatalogArt(
        day: "Winter in Tatry Mountains - Poland.jpg",
        night: "Manhattan from Weehawken, NJ.jpg"
    )
}
