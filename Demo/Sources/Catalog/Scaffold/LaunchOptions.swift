import Foundation

/// Debug-only launch arguments for driving the catalog from the command line
/// (screenshots, page checks). Pass them to `xcrun simctl launch`:
///
/// - `-catalogEntry <id>` — open that entry on launch (a Showcase id opens
///   its scene).
/// - `-catalogScrollTo <target>` — scroll the opened page to a section:
///   `preview` or `loaded`.
/// - `-catalogPresent <target>` — once the page appears, a
///   `catalogAutoPresent` demo in that section (`preview` or `loaded`)
///   shows what it opens (the FAB page's hub menu). Overlay demos open from
///   their own buttons.
/// - `-shopFillsCheckout YES` — the Shop scene's Checkout opens with its
///   form already filled in.
/// - `-demoArtwork night` — catalog pages' sample photos switch to a second
///   set (`catalogPhoto(_:_:_:)`), for dark-mode screenshots.
/// - `-demoArt white|black` — every cover and artist photo in the Music
///   scene draws as solid white or solid black, to check what sits on the
///   lightest and the darkest art.
/// - `-demoTime <H:MM>` — the clock-driven samples (the Date Picker's
///   starting value, the Calendar scene's now marker) show that time of day,
///   24-hour, to agree with a status bar override.
///
/// Targets match case-insensitively. Release builds ignore all of them.
@MainActor
enum LaunchOptions {
    static var entry: String? { string("catalogEntry") }

    /// `-demoArt white|black`, lowercased.
    static var demoArt: String? { string("demoArt")?.lowercased() }

    /// The `-catalogScrollTo` target, normalized to the lowercased ids that
    /// `PageSection` carries.
    static var scrollTarget: String? { string("catalogScrollTo")?.lowercased() }

    /// `-shopFillsCheckout YES`: the Shop's Checkout starts filled in.
    static var shopFillsCheckout: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "shopFillsCheckout")
        #else
        false
        #endif
    }

    /// `date` at the `-demoTime` time of day (same calendar day), or `date`
    /// itself when the argument is absent or not `H:MM`.
    static func clock(_ date: Date = Date()) -> Date {
        guard
            let parts = string("demoTime")?.split(separator: ":").compactMap({ Int($0) }),
            parts.count == 2
        else { return date }
        return Calendar.current.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: date) ?? date
    }

    /// Whether the demo whose target is `target` (a section id, `preview` or
    /// `loaded`) should present itself on launch. True at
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
