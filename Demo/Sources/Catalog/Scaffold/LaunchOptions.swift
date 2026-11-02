import Foundation

/// Debug-only launch arguments for driving the catalog from the command line
/// (screenshots, page checks). Pass them to `xcrun simctl launch`:
///
/// - `-catalogEntry <id>` — open that entry on launch (a Showcase id opens
///   its scene).
/// - `-catalogScrollTo <target>` — scroll the opened page to a section
///   (`preview`, `playground`, `examples`, `parameters`, `accessibility`,
///   `related`), an example group's title, or an example's title.
/// - `-catalogPresent <target>` — present the demo in that example (or in
///   the `preview` / `playground` section) once the page appears: an
///   `OverlayDemoLauncher` opens its screen, a `catalogAutoPresent` view
///   shows its overlay.
/// - `-catalogShowsCode YES` — start every example's Code disclosure open.
/// - `-shopFillsCheckout YES` — the Shop scene's Checkout opens with its
///   form already filled in.
///
/// Targets match case-insensitively. Release builds ignore all of them.
@MainActor
enum LaunchOptions {
    static var entry: String? { string("catalogEntry") }

    /// The `-catalogScrollTo` target, normalized to the lowercased ids that
    /// `PageSection`, the examples slot, and `Example` carry.
    static var scrollTarget: String? { string("catalogScrollTo")?.lowercased() }

    static var showsCode: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "catalogShowsCode")
        #else
        false
        #endif
    }

    /// `-shopFillsCheckout YES`: the Shop's Checkout starts filled in.
    static var shopFillsCheckout: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "shopFillsCheckout")
        #else
        false
        #endif
    }

    /// Whether the demo whose target is `target` (an example title, or a
    /// section id like `preview`) should present itself on launch. True at
    /// most once per launch, so the first match wins and a demo doesn't
    /// re-present when its page reappears.
    static func claimPresentation(for target: String) -> Bool {
        guard
            !didPresent,
            let wanted = string("catalogPresent"),
            wanted.caseInsensitiveCompare(target) == .orderedSame
        else { return false }
        didPresent = true
        return true
    }

    private static var didPresent = false

    private static func string(_ key: String) -> String? {
        #if DEBUG
        UserDefaults.standard.string(forKey: key)
        #else
        nil
        #endif
    }
}
