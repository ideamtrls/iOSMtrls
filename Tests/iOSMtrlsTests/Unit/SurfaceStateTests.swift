import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// A surface keeps what it holds when its look changes. Turning Reduce
/// Transparency on while a card, a sheet or tabs are up, or changing the
/// app's surface setting, redraws the surface but never rebuilds its
/// content, so the content's `@State` (a form's draft, a scroll position)
/// survives. Hosted in a kept window, so the change reaches a live view.
@MainActor
final class SurfaceStateTests: XCTestCase {
    func testACardKeepsItsContentUnderReduceTransparency() throws {
        try assertContentKeepsItsState { probe, on in
            StateProbeView(probe: probe)
                .imCard()
                .imTokens { $0.surfaceFill = .frosted }
                .environment(\._accessibilityReduceTransparency, on)
        }
    }

    func testACardKeepsItsContentWhenTheSettingChanges() throws {
        try assertContentKeepsItsState { probe, on in
            StateProbeView(probe: probe)
                .imCard()
                .imTokens { $0.surfaceFill = on ? .solid : .frosted }
        }
    }

    func testASheetKeepsItsContentUnderReduceTransparency() throws {
        try assertContentKeepsItsState(settling: 1.2) { probe, on in
            Color.clear
                .imSheet(isPresented: .constant(true), title: "Edit") { StateProbeView(probe: probe) }
                .environment(\._accessibilityReduceTransparency, on)
        }
    }

    func testTabsKeepTheirContentUnderReduceTransparency() throws {
        try assertContentKeepsItsState { probe, on in
            IMTabs(selection: .constant("posts")) {
                IMTab(id: "posts", label: "Posts") { StateProbeView(probe: probe) }
            }
            .imTokens { $0.surfaceFill = .frosted }
            .environment(\._accessibilityReduceTransparency, on)
        }
    }

    // MARK: Helpers

    /// Hosts what `make` builds around a probe with the switch off, lets it
    /// settle, turns the switch on, and asserts the probe still holds the
    /// `@State` it first drew with.
    private func assertContentKeepsItsState<V: View>(
        settling seconds: TimeInterval = 0.3,
        _ make: @escaping (StateProbe, Bool) -> V,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let probe = StateProbe(), flip = FlipSwitch()
        let screen = try KeptScreen(Flipped(flip: flip) { make(probe, $0) })
        screen.run(seconds)
        let first = try XCTUnwrap(probe.token, "the content never drew", file: file, line: line)
        flip.isOn = true
        screen.run(0.6)
        XCTAssertTrue(flip.drawnOn, "the change never reached the view", file: file, line: line)
        XCTAssertEqual(probe.token, first, "the content was rebuilt, losing its state", file: file, line: line)
    }
}

/// The switch a test turns on while the screen is up.
@MainActor
@Observable
private final class FlipSwitch {
    var isOn = false
    /// Whether the view has drawn with the switch on.
    @ObservationIgnored var drawnOn = false
}

/// Builds its content from the switch, so turning it on updates the view.
private struct Flipped<Content: View>: View {
    let flip: FlipSwitch
    let content: (Bool) -> Content

    var body: some View {
        let isOn = flip.isOn
        let _ = flip.drawnOn = flip.drawnOn || isOn
        content(isOn)
    }
}

/// Records the `@State` token its view holds, each time the view draws.
@MainActor
private final class StateProbe {
    var token: UUID?
}

private struct StateProbeView: View {
    let probe: StateProbe
    @State private var token = UUID()

    var body: some View {
        let _ = probe.token = token
        Text("Draft")
    }
}

/// A screen in swift-snapshot-testing's off-screen window, kept there (the
/// `SheetTests` technique), so a change to its state reaches a live view.
@MainActor
private final class KeptScreen<Root: View> {
    private let host: WindowKeepingHost<Root>

    init(_ root: Root) throws {
        host = WindowKeepingHost(rootView: root)
        let rendered = XCTestExpectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        _ = XCTWaiter.wait(for: [rendered], timeout: 10)
        let window = try XCTUnwrap(host.window, "the off-screen window never took the screen")
        window.rootViewController = host
        host.view.layoutIfNeeded()
    }

    /// Pumps the run loop for `seconds` of real time.
    func run(_ seconds: TimeInterval) {
        let end = Date(timeIntervalSinceNow: seconds)
        while Date() < end {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.008))
        }
    }
}

/// A hosting controller that remembers the window it last appeared in.
private final class WindowKeepingHost<Content: View>: UIHostingController<Content> {
    private(set) var window: UIWindow?

    override init(rootView: Content) {
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        window = view.window
    }
}
