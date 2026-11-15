import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// What `IMReorderableRowList` tells its rows' content. Scrolling, the list
/// fills each row in the look its place gives it, so the content rides on
/// that fill: a flat row in it draws none of its own, and its text sits on
/// what the fill is. With scrolling off the list paints nothing, and its
/// rows are their own surface.
@MainActor
final class ReorderableRowListTests: XCTestCase {
    func testScrollingRowsRideOnTheListsFill() {
        for (fill, expected) in [(IMSurfaceFill.frosted, IMContentBackground.frosted), (.solid, .surface)] {
            let probe = RowProbe()
            render(probe, fill: fill, scrollDisabled: false)
            XCTAssertEqual(probe.background, expected, "\(fill)")
            XCTAssertEqual(probe.containerFillsRows, true, "\(fill)")
        }
    }

    func testPageRowsAreTheirOwnSurface() {
        let probe = RowProbe()
        render(probe, fill: .frosted, scrollDisabled: true)
        XCTAssertEqual(probe.background, .art(.dark))
        XCTAssertEqual(probe.containerFillsRows, false)
    }

    /// Two probe rows over dark art, in an app whose setting is `fill`.
    private func render(_ probe: RowProbe, fill: IMSurfaceFill, scrollDisabled: Bool) {
        let list = IMReorderableRowList(.constant(Array(SampleItem.stories.prefix(2)))) { _ in
            RowProbeView(probe: probe)
        }
        .scrollDisabled(scrollDisabled)
        .frame(height: 300)
        .imContentBackground(.art(.dark))
        .imTokens { $0.surfaceFill = fill }
        renderInOffScreenWindow(UIHostingController(rootView: list))
    }
}

/// Records what a row's content sits on and whether its container fills it.
@MainActor
private final class RowProbe {
    var background: IMContentBackground?
    var containerFillsRows: Bool?
}

private struct RowProbeView: View {
    let probe: RowProbe
    @Environment(\.imContentBackground) private var background
    @Environment(\.imContainerFillsRows) private var containerFillsRows

    var body: some View {
        let _ = probe.background = background
        let _ = probe.containerFillsRows = containerFillsRows
        Text("Probe")
    }
}

/// Renders `host` once in swift-snapshot-testing's off-screen window: the
/// list's rows are realized only in a window, and the tests run hostless.
@MainActor
private func renderInOffScreenWindow(_ host: UIViewController) {
    let rendered = XCTestExpectation(description: "rendered")
    Snapshotting<UIViewController, UIImage>
        .image(on: SnapshotDevice.config)
        .snapshot(host)
        .run { _ in rendered.fulfill() }
    _ = XCTWaiter.wait(for: [rendered], timeout: 10)
}
