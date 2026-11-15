import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// The embedded system color picker is as tall as it says it is. The picker
/// draws in another process and reports its height through
/// `preferredContentSize`, which hostless tests never see it do, so these
/// pin what the bridge does with a report.
@MainActor
final class ColorPickerTests: XCTestCase {
    // MARK: The memory of reports

    func testBeforeAnyReportAPickerIsTheEstimate() {
        let heights = IMColorPickerHeights()
        XCTAssertEqual(heights.height(atWidth: 370, supportsOpacity: true, reported: .zero), IMColorPickerHeights.estimate(supportsOpacity: true))
        XCTAssertEqual(heights.height(atWidth: 370, supportsOpacity: false, reported: .zero), IMColorPickerHeights.estimate(supportsOpacity: false))
        XCTAssertGreaterThan(IMColorPickerHeights.estimate(supportsOpacity: true), IMColorPickerHeights.estimate(supportsOpacity: false))
    }

    /// A picker is as tall as it reports, and one that hasn't reported yet
    /// (a copy SwiftUI only measures, or the picker opening again) takes the
    /// last report at its width.
    func testAPickerTakesItsReportAndOthersAtItsWidthFollow() {
        let heights = IMColorPickerHeights()
        XCTAssertEqual(heights.height(atWidth: 370, supportsOpacity: true, reported: CGSize(width: 370, height: 645.5)), 645.5)
        XCTAssertEqual(heights.height(atWidth: 370, supportsOpacity: true, reported: .zero), 645.5)
        // A later report at the width replaces it: a text size changed.
        XCTAssertEqual(heights.height(atWidth: 370, supportsOpacity: true, reported: CGSize(width: 370, height: 757)), 757)
        XCTAssertEqual(heights.height(atWidth: 370, supportsOpacity: true, reported: .zero), 757)
    }

    /// A report holds for the width it came with and the opacity setting it
    /// was made under.
    func testAReportHoldsOnlyAtItsWidthAndOpacity() {
        let heights = IMColorPickerHeights()
        _ = heights.height(atWidth: 370, supportsOpacity: true, reported: CGSize(width: 370, height: 645.5))
        XCTAssertEqual(heights.height(atWidth: 402, supportsOpacity: true, reported: .zero), IMColorPickerHeights.estimate(supportsOpacity: true))
        XCTAssertEqual(heights.height(atWidth: 370, supportsOpacity: false, reported: .zero), IMColorPickerHeights.estimate(supportsOpacity: false))
        // A picker proposed a width it hasn't laid out at yet keeps its own
        // report until it reports again.
        XCTAssertEqual(heights.height(atWidth: 0, supportsOpacity: true, reported: CGSize(width: 370, height: 645.5)), 645.5)
    }

    // MARK: The bridge

    /// The bridge lays the picker out at the height the shared memory holds
    /// for its width, not at a fixed height.
    func testTheBridgeLaysOutAtTheReportedHeight() {
        // A width no other test uses, so the shared memory holds only this.
        let width: CGFloat = 311
        _ = IMColorPickerHeights.shared.height(atWidth: width, supportsOpacity: true, reported: CGSize(width: width, height: 701))
        _ = IMColorPickerHeights.shared.height(atWidth: width, supportsOpacity: false, reported: CGSize(width: width, height: 622))
        XCTAssertEqual(laidOutHeight(width: width, supportsOpacity: true), 701, accuracy: 0.5)
        XCTAssertEqual(laidOutHeight(width: width, supportsOpacity: false), 622, accuracy: 0.5)
    }

    // MARK: Helpers

    private func laidOutHeight(width: CGFloat, supportsOpacity: Bool) -> CGFloat {
        let recorder = GeometryRecorder()
        let host = UIHostingController(rootView:
            VStack(spacing: 0) {
                IMSystemColorPicker(selection: .constant(.red), supportsOpacity: supportsOpacity, onClose: {})
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: width)
                    .recordSize(into: recorder)
                Spacer(minLength: 0)
            }
        )
        let laidOut = expectation(description: "laid out")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in laidOut.fulfill() }
        wait(for: [laidOut], timeout: 10)
        return recorder.size?.height ?? .nan
    }
}
