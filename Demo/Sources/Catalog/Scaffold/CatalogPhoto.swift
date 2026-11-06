import Foundation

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
