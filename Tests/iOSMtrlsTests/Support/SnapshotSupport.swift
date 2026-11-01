import SnapshotTesting
import SwiftUI
import UIKit
import XCTest

// The pinned rendering contract for every snapshot in this target.
//
// Package tests run hostless (the `xctest` process has no `UIApplication`, no
// `UIWindowScene`, no key window), so snapshots render through
// swift-snapshot-testing's own off-screen window with `CALayer.render(in:)`.
// Consequences worth knowing before reading a reference image:
//
// - `IMBackdropBlur` (a `UIVisualEffectView` backdrop) is NOT rasterized by
//   `render(in:)`: blurred regions show the unblurred content behind them.
//   Everything layered above the blur (scrim, cards, shadows, hairlines) is
//   captured. `drawHierarchy(in:afterScreenUpdates:)` fails without a host app.
// - iOS 26 Liquid Glass parts of native controls (`Toggle` knobs, `Slider`
//   thumbs, the segmented selection) are not rasterized either; their tracks
//   and labels are.
// - Geometry is pinned to an iPhone 17 Pro portrait screen (402 x 874 pt, @3x,
//   62/34 pt safe area) regardless of the simulator, but text and layer
//   contents rasterize at the simulator screen's scale — run on the pinned
//   iPhone 17 Pro / iOS 26.5 simulator or the references won't match.

/// Device geometry and comparison tolerances shared by every snapshot.
enum SnapshotDevice {
    /// iPhone 17 Pro portrait, in points.
    static let size = CGSize(width: 402, height: 874)
    /// iPhone 17 Pro portrait safe area (Dynamic Island / home indicator).
    static let safeArea = UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
    /// iPhone 17 Pro display scale.
    static let scale: CGFloat = 3

    /// Every pixel must pass the perceptual test (no budget of "allowed" bad
    /// pixels), so a single missing hairline segment fails.
    static let precision: Float = 1
    /// Per-pixel CIE ΔE tolerance of 0.5 (100 × (1 − 0.995)) — below the
    /// ~1.0 just-noticeable difference, so only sub-perceptual anti-aliasing
    /// noise is forgiven. Identical code renders byte-identical images on the
    /// pinned simulator (the fast path), so this only matters across machines.
    /// Set `IM_SNAPSHOT_EXACT=1` in the test environment (from xcodebuild:
    /// `TEST_RUNNER_IM_SNAPSHOT_EXACT=1`) to demand byte-identical output —
    /// the check for changes that claim to be pixel-identical, since 0.995 can
    /// forgive a one-point alpha change in a soft `.low` shadow.
    static let perceptualPrecision: Float =
        ProcessInfo.processInfo.environment["IM_SNAPSHOT_EXACT"] == "1" ? 1 : 0.995

    static let config = ViewImageConfig(safeArea: safeArea, size: size, traits: .init())
}

/// One trait combination a fixture renders under. The name becomes the
/// reference-image suffix (`testCard.light.png`).
struct SnapshotVariant: Sendable {
    let name: String
    let style: UIUserInterfaceStyle
    let contentSize: UIContentSizeCategory
    let layoutDirection: UITraitEnvironmentLayoutDirection

    static let light = SnapshotVariant(name: "light", style: .light, contentSize: .large, layoutDirection: .leftToRight)
    static let dark = SnapshotVariant(name: "dark", style: .dark, contentSize: .large, layoutDirection: .leftToRight)
    /// Accessibility XL Dynamic Type (second-largest accessibility size),
    /// light appearance.
    static let accessibilityText = SnapshotVariant(
        name: "axXL", style: .light, contentSize: .accessibilityExtraLarge, layoutDirection: .leftToRight
    )
    /// Right-to-left layout, light appearance.
    static let rightToLeft = SnapshotVariant(name: "rtl", style: .light, contentSize: .large, layoutDirection: .rightToLeft)

    static let lightAndDark: [SnapshotVariant] = [.light, .dark]

    @MainActor
    var traits: UITraitCollection {
        // The mutations closure runs synchronously on the calling (main)
        // actor; the SDK just doesn't annotate it.
        UITraitCollection { traits in
            MainActor.assumeIsolated {
                traits.userInterfaceIdiom = .phone
                traits.horizontalSizeClass = .compact
                traits.verticalSizeClass = .regular
                traits.displayScale = SnapshotDevice.scale
                traits.userInterfaceStyle = style
                traits.preferredContentSizeCategory = contentSize
                traits.layoutDirection = layoutDirection
            }
        }
    }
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

/// Process-wide pins applied once before the first render: the process time
/// zone (so preview code that reads `Calendar.current` agrees with the pinned
/// environment calendar), the date a new `UIDatePicker` starts at, and a URL
/// protocol that fails every request instantly, so no fixture can touch the
/// network.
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
        pinDatePickerStartDate()
        URLProtocol.registerClass(OfflineURLProtocol.self)
    }

    /// Makes a new `UIDatePicker` start at `SnapshotClock.reference` instead
    /// of the wall clock.
    ///
    /// A compact picker sizes its pills while it is created, for the date it
    /// holds then — the wall clock, since nothing has set one yet — and
    /// SwiftUI's `DatePicker` keeps that measured width after it sets the
    /// selection. The pill then shows the selection as "Jun 18, 2025" only if
    /// that fits the width measured for today ("Oct 31, 2026" is wide enough,
    /// "Nov 1, 2026" is not); otherwise UIKit falls back to "6/18/25". So
    /// without this pin the date picker references
    /// change with the day (and, for a date-and-time picker, the minute) the
    /// suite runs. UIKit has no public hook for the start date: the unset date
    /// reads through `-[_UIDatePickerDataModel effectiveDate]`, which this
    /// replaces for an unset date only. If a runtime renames it, nothing is
    /// pinned and `testNewDatePickerStartsAtTheReferenceDate` fails.
    private static func pinDatePickerStartDate() {
        let effectiveDateSelector = NSSelectorFromString("effectiveDate")
        let dateSelector = NSSelectorFromString("date")
        guard
            let dataModel = NSClassFromString("_UIDatePickerDataModel"),
            let effectiveDate = class_getInstanceMethod(dataModel, effectiveDateSelector),
            class_getInstanceMethod(dataModel, dateSelector) != nil
        else { return }
        typealias DateGetter = @convention(c) (AnyObject, Selector) -> NSDate?
        let systemEffectiveDate = unsafeBitCast(method_getImplementation(effectiveDate), to: DateGetter.self)
        let setDate = unsafeBitCast(class_getMethodImplementation(dataModel, dateSelector), to: DateGetter.self)
        let pinnedEffectiveDate: @convention(block) (AnyObject) -> NSDate? = { model in
            setDate(model, dateSelector) == nil
                ? SnapshotClock.reference as NSDate
                : systemEffectiveDate(model, effectiveDateSelector)
        }
        method_setImplementation(effectiveDate, imp_implementationWithBlock(pinnedEffectiveDate))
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

extension View {
    /// Applies the environment pins every snapshot renders under. Animations
    /// are disabled so the settled frame is the model state, never a frame
    /// caught mid-transition.
    func snapshotPinned(reduceMotion: Bool) -> some View {
        self
            .environment(\.locale, SnapshotClock.locale)
            .environment(\.timeZone, SnapshotClock.timeZone)
            .environment(\.calendar, SnapshotClock.calendar)
            .environment(\._accessibilityReduceMotion, reduceMotion)
            .transaction { $0.disablesAnimations = true }
    }
}

/// Upper bound on settle passes before a fixture is declared non-converging.
let snapshotMaxSettlePasses = 30

/// Hosting controller that, the first time it appears, pumps the run loop until
/// two consecutive renders are byte-identical — so state that lands a pass
/// after first layout (`onGeometryChange`, preferences, navigation pushes,
/// UIKit collection layout) is in the image. snapshot-testing installs the
/// controller in its window (traits already applied) before `viewDidAppear`
/// and renders the reference image after it returns. Convergence is checked at
/// 1x: software-rendered shadows make every @3x pass cost up to a second.
final class SettlingHostingController<Content: View>: UIHostingController<Content> {
    /// Passes the render took to converge; `nil` if it never did.
    private(set) var settlePasses: Int?
    private var didSettle = false

    override init(rootView: Content) {
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didSettle else { return }
        didSettle = true
        settle()
    }

    private func settle() {
        let format = UIGraphicsImageRendererFormat(for: traitCollection)
        format.scale = 1
        var previous: Data?
        for pass in 1...snapshotMaxSettlePasses {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
            view.setNeedsLayout()
            view.layoutIfNeeded()
            let image = UIGraphicsImageRenderer(bounds: view.bounds, format: format).image { context in
                view.layer.render(in: context.cgContext)
            }
            let bytes = image.cgImage?.dataProvider?.data as Data?
            if let bytes, bytes == previous {
                settlePasses = pass
                return
            }
            previous = bytes
        }
    }
}

/// Snapshots `makeView()` once per variant at the pinned device geometry.
/// Each variant builds a fresh view, so `@State` never carries across.
///
/// - Parameter reduceMotion: Renders under Reduce Motion — the only way to
///   reach the static (clock-free) shimmer path.
@MainActor
func assertComponentSnapshots<V: View>(
    _ variants: [SnapshotVariant] = SnapshotVariant.lightAndDark,
    reduceMotion: Bool = false,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line,
    @ViewBuilder of makeView: () -> V
) {
    SnapshotProcess.pin()
    for variant in variants {
        let host = SettlingHostingController(rootView: makeView().snapshotPinned(reduceMotion: reduceMotion))
        assertSnapshot(
            of: host as UIViewController,
            as: .image(
                on: SnapshotDevice.config,
                precision: SnapshotDevice.precision,
                perceptualPrecision: SnapshotDevice.perceptualPrecision,
                traits: variant.traits
            ),
            named: variant.name,
            fileID: fileID,
            file: file,
            testName: testName,
            line: line
        )
        if host.settlePasses == nil {
            XCTFail(
                "\(variant.name): render never settled within \(snapshotMaxSettlePasses) passes — something is animating or clock-driven",
                file: file,
                line: line
            )
        }
    }
}
