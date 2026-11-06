import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `.imStatusBarEdge()` costs no layout: its bar has no height, so scrolled
/// content starts where it would without it. (The soft edge itself is drawn
/// by the system and checked on the simulator; the off-screen window doesn't
/// draw it.)
@MainActor
final class ScrollEdgeTests: XCTestCase {
    func testStatusBarEdgeAddsNoInset() {
        let plain = contentTop(statusBarEdge: false)
        let edged = contentTop(statusBarEdge: true)
        XCTAssertEqual(plain, SnapshotDevice.safeArea.top, accuracy: 0.5)
        XCTAssertEqual(edged, plain, accuracy: 0.5)
    }

    /// The top of a scroll view's content, in window points, laid out in the
    /// swift-snapshot-testing's off-screen window (iPhone 17 Pro safe area).
    private func contentTop(statusBarEdge: Bool) -> CGFloat {
        let recorder = GeometryRecorder()
        let scroll = ScrollView {
            Color.clear
                .frame(height: 2000)
                .background(GeometryReader { proxy in
                    let _ = recorder.record(frame: proxy.frame(in: .global), for: 0)
                    Color.clear
                })
        }
        let host = UIHostingController(rootView:
            Group {
                if statusBarEdge {
                    scroll.imStatusBarEdge()
                } else {
                    scroll
                }
            }
        )
        let rendered = expectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        wait(for: [rendered], timeout: 10)
        return recorder.frames[0]?.minY ?? .nan
    }
}
