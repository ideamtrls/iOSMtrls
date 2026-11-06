import SnapshotTesting
import SwiftUI
import UIKit
import XCTest

// Pins shared by the unit tests that host a view.
//
// Package tests run hostless (the `xctest` process has no `UIApplication`, no
// `UIWindowScene`, no key window), so a test that needs a real window hosts its
// view in swift-snapshot-testing's off-screen window:
// `Snapshotting<UIViewController, UIImage>.image(on: SnapshotDevice.config).snapshot(host).run { _ in … }`.

/// The iPhone 17 Pro geometry hosted views lay out in.
enum SnapshotDevice {
    /// iPhone 17 Pro portrait safe area (Dynamic Island / home indicator).
    static let safeArea = UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)

    /// iPhone 17 Pro portrait, 402 x 874 pt.
    static let config = ViewImageConfig(safeArea: safeArea, size: CGSize(width: 402, height: 874), traits: .init())
}

/// Fixed locale, time zone, and calendar so formatted dates/numbers, weekday
/// headers, and month math never depend on the machine running the suite.
enum SnapshotClock {
    static let locale = Locale(identifier: "en_US")
    static let timeZone = TimeZone(identifier: "America/New_York")!

    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.timeZone = timeZone
        return calendar
    }

    /// A fixed wall-clock date in `timeZone` (noon unless given). Fixtures use
    /// dates in past months, so `IMCalendar`'s wall-clock "today" ring never
    /// appears.
    static func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12, minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    /// The reference date fixtures use where a preview would read `Date()`.
    static let reference = date(2025, 6, 18, hour: 9, minute: 41)
}

/// Process-wide pins applied once before a test renders: the process time
/// zone (so preview code that reads `Calendar.current` agrees with the pinned
/// environment calendar) and a URL protocol that fails every request
/// instantly, so no fixture can touch the network.
@MainActor
enum SnapshotProcess {
    private static var pinned = false

    static func pin() {
        guard !pinned else { return }
        pinned = true
        // `TimeZone.current` caches the system zone and ignores
        // `NSTimeZone.default`; point the process zone at the pin and drop
        // the cache so `Calendar.current` in preview code agrees.
        setenv("TZ", SnapshotClock.timeZone.identifier, 1)
        tzset()
        NSTimeZone.resetSystemTimeZone()
        NSTimeZone.default = SnapshotClock.timeZone
        URLProtocol.registerClass(OfflineURLProtocol.self)
    }
}

/// Fails every request with `notConnectedToInternet` without touching the
/// network. Counts what it intercepted so a test can prove remote images in
/// fixtures never reach the network.
final class OfflineURLProtocol: URLProtocol, @unchecked Sendable {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var _interceptedURLs: [URL] = []

    static var interceptedURLs: [URL] {
        lock.withLock { _interceptedURLs }
    }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        if let url = request.url {
            Self.lock.withLock { Self._interceptedURLs.append(url) }
        }
        client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
    }

    override func stopLoading() {}
}
