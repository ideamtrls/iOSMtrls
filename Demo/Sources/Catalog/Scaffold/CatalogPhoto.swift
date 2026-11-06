import SwiftUI

/// A sample photo for a catalog page: picsum's fixed image for `seed`, at
/// `width` × `height` (square when `height` is nil). Every catalog page asks
/// for its photos here, so `-demoArtwork night` — a Debug launch argument
/// the screenshot tool passes for dark-mode shots — swaps the whole catalog
/// to a second set (each seed with `-night` appended), and a component's
/// light and dark pictures show different artwork. The scenes keep their own
/// art.
func catalogPhoto(_ seed: String, _ width: Int, _ height: Int? = nil) -> URL? {
    let size = height.map { "\(width)/\($0)" } ?? "\(width)"
    return URL(string: "https://picsum.photos/seed/\(seed)\(artworkSuffix)/\(size)")
}

private let artworkSuffix: String = {
    #if DEBUG
    UserDefaults.standard.string(forKey: "demoArtwork").map { "-\($0)" } ?? ""
    #else
    ""
    #endif
}()

/// A picture of a chosen subject for a catalog page, from Wikimedia Commons
/// by its file name (the file's page there credits its author and license),
/// 1000 px wide — for a page whose art has to show something in particular,
/// which picsum's seeds can't promise.
func commonsPhoto(_ file: String) -> URL? {
    guard let name = file.addingPercentEncoding(withAllowedCharacters: .alphanumerics) else { return nil }
    return URL(string: "https://commons.wikimedia.org/wiki/Special:FilePath/\(name)?width=1000")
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
