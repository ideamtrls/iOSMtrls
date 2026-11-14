import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMIconButton`'s geometry: the text form keeps the glyph form's height on
/// one line.
@MainActor
final class IconButtonTests: XCTestCase {
    /// However narrow the row, the text form stays one line at its ideal
    /// width, as tall as its size's frame and at least as wide.
    func testTextFormStaysOneLineAtItsFrameHeight() throws {
        for (size, side) in [(IMIconButtonSize.small, 32.0), (.medium, 44), (.large, 56)] {
            let recorder = GeometryRecorder()
            performLayout(of:
                IMIconButton(label: "1.25×", size: size, accessibilityLabel: "Playback speed, 1.25 times") {}
                    .recordSize(into: recorder)
                    .frame(width: 10),
                width: 10
            )
            let drawn = try XCTUnwrap(recorder.size, "\(size)")
            XCTAssertEqual(drawn.height, side, "\(size)")
            XCTAssertGreaterThan(drawn.width, side, "\(size): the text is wider than the frame's minimum")
        }
    }
}
