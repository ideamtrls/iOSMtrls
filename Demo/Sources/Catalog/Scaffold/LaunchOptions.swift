import Foundation

/// Debug-only launch arguments for driving the catalog from the command line
/// (screenshots, page checks). Pass them to `xcrun simctl launch`:
///
/// - `-catalogEntry <id>` — open that entry on launch (a Showcase id opens
///   its scene).
/// - `-catalogScrollTo <id>` — scroll the opened page to a section
///   (`preview`, `playground`, `parameters`, `accessibility`, `related`),
///   an example group's title, or an example's title.
/// - `-catalogShowsCode YES` — start every example's Code disclosure open.
///
/// Release builds ignore all three.
enum LaunchOptions {
    static var entry: String? { string("catalogEntry") }
    static var scrollTarget: String? { string("catalogScrollTo") }

    static var showsCode: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "catalogShowsCode")
        #else
        false
        #endif
    }

    private static func string(_ key: String) -> String? {
        #if DEBUG
        UserDefaults.standard.string(forKey: key)
        #else
        nil
        #endif
    }
}
