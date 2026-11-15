import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `.imPanelChrome` hosts its title bar above the destination's scroll view:
/// content starts exactly one bar height below the status bar's safe area, with
/// or without a trailing accessory. (The soft scroll edge itself is drawn by the
/// system and checked on the simulator; the off-screen window doesn't draw it.)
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

    /// The system can flip the scheme inside a bar; a chip keeps the page's.
    func testToolbarChipDrawsInThePagesSchemeInsideABar() {
        XCTAssertGreaterThan(chipFillWhite(around: .dark, pinned: .light), 0.9)
        XCTAssertLessThan(chipFillWhite(around: .light, pinned: .dark), 0.1)
    }

    /// A chip on frost in a frosted app draws the tint, in the page's scheme
    /// too.
    func testFrostedChipDrawsInThePagesSchemeInsideABar() {
        XCTAssertGreaterThan(chipFillWhite(around: .dark, pinned: .light, onFrost: true), 0.4)
        XCTAssertLessThan(chipFillWhite(around: .dark, pinned: .light, onFrost: true), 0.9, "drew the solid chip, not the tint")
        XCTAssertLessThan(chipFillWhite(around: .light, pinned: .dark, onFrost: true), 0.1)
    }

    /// The red of the chip's fill, premultiplied, rendered in `around` with
    /// the chip pinned to `pinned`. `onFrost` stands it on frost in a frosted
    /// app, where it draws the tint: with no blur, its fill is exact.
    private func chipFillWhite(around: ColorScheme, pinned: ColorScheme, onFrost: Bool = false) -> CGFloat {
        let renderer = ImageRenderer(
            content: IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back") {}
                .environment(\.imChipColorScheme, pinned)
                .imContentBackground(onFrost ? .frosted : .surface)
                .imTokens { $0.surfaceFill = onFrost ? .frosted : .solid }
                .environment(\.colorScheme, around)
        )
        renderer.scale = 1
        guard let image = renderer.cgImage else {
            XCTFail("chip did not render")
            return .nan
        }
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        // A quarter of the way in: on the circle's fill, clear of the glyph.
        context?.draw(image, in: CGRect(
            x: -CGFloat(image.width) / 4,
            y: -CGFloat(image.height) / 2,
            width: CGFloat(image.width),
            height: CGFloat(image.height)
        ))
        return CGFloat(pixel[0]) / 255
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
