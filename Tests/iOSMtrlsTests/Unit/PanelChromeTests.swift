import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `.imPanelChrome` hosts its title bar above the destination's scroll view:
/// content starts exactly one bar height below the status bar's safe area, with
/// or without a trailing accessory. (The soft scroll edge itself is drawn by the
/// system and checked on the simulator; the snapshot renderer doesn't draw it.)
@MainActor
final class PanelChromeTests: XCTestCase {
    func testPanelContentStartsBelowItsBar() {
        let bar = barHeight(withTrailing: false)
        XCTAssertGreaterThan(bar, 0)
        XCTAssertEqual(
            contentTop(withTrailing: false),
            SnapshotDevice.safeArea.top + bar,
            accuracy: 0.5
        )
    }

    func testPanelTrailingAccessoryKeepsContentTop() {
        let bar = barHeight(withTrailing: true)
        let plain = contentTop(withTrailing: false)
        let withAccessory = contentTop(withTrailing: true)
        XCTAssertEqual(withAccessory, SnapshotDevice.safeArea.top + bar, accuracy: 0.5)
        XCTAssertEqual(withAccessory, plain, accuracy: 0.5)
    }

    private func contentTop(withTrailing: Bool) -> CGFloat {
        let recorder = GeometryRecorder()
        let scroll = ScrollView {
            Color.clear
                .frame(height: 2000)
                .background(GeometryReader { proxy in
                    let _ = recorder.record(frame: proxy.frame(in: .global), for: 0)
                    Color.clear
                })
        }
        render(Group {
            if withTrailing {
                scroll.imPanelChrome(title: "Trips 2026") {
                    IMToolbarButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
                }
            } else {
                scroll.imPanelChrome(title: "Trips 2026")
            }
        })
        return recorder.frames[0]?.minY ?? .nan
    }

    /// The title bar's height measured alone.
    private func barHeight(withTrailing: Bool) -> CGFloat {
        let recorder = GeometryRecorder()
        let accessory = IMToolbarButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
        render(
            VStack(spacing: 0) {
                if withTrailing {
                    IMPanelTitleBar(title: "Trips 2026", onBack: {}) { accessory }
                        .recordSize(into: recorder)
                } else {
                    IMPanelTitleBar(title: "Trips 2026", onBack: {}) { EmptyView() }
                        .recordSize(into: recorder)
                }
                Spacer()
            }
        )
        return recorder.size?.height ?? .nan
    }

    private func render<V: View>(_ view: V) {
        let host = UIHostingController(rootView: view)
        let rendered = expectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        wait(for: [rendered], timeout: 10)
    }
}
