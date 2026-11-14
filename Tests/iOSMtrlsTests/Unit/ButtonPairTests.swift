import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMButtonPair` laid out at a phone's page width:
/// side by side at equal widths while each label fits on one line in half
/// the row, stacked at full width when one doesn't, at any text size.
@MainActor
final class ButtonPairTests: XCTestCase {
    /// An iPhone 17 Pro's width inside the page gutters.
    private let width: CGFloat = 402 - 2 * IMTheme.Spacing.lg
    private let spacing = IMTheme.Spacing.md

    func testShortLabelsShareTheRowAtEqualWidths() throws {
        let (first, second) = try layOut("Play", "play.fill", "Shuffle", "shuffle")
        let half = (width - spacing) / 2
        XCTAssertEqual(first.minY, second.minY, accuracy: 0.5, "the buttons don't share a row")
        XCTAssertEqual(first.width, half, accuracy: 0.5)
        XCTAssertEqual(second.width, half, accuracy: 0.5)
        XCTAssertEqual(second.minX - first.maxX, spacing, accuracy: 0.5)
    }

    func testALabelTooLongForHalfTheRowStacksThePair() throws {
        let (first, second) = try layOut("Share", "square.and.arrow.up", "Remove Download", "trash")
        XCTAssertEqual(first.width, width, accuracy: 0.5, "the stacked buttons aren't full width")
        XCTAssertEqual(second.width, width, accuracy: 0.5, "the stacked buttons aren't full width")
        XCTAssertEqual(second.minY - first.maxY, spacing, accuracy: 0.5, "the second button isn't under the first")
    }

    func testShortLabelsStackAtAnAccessibilityTextSize() throws {
        let (first, second) = try layOut("Play", "play.fill", "Shuffle", "shuffle", size: .accessibility3)
        XCTAssertEqual(first.width, width, accuracy: 0.5, "the pair didn't stack at a large text size")
        XCTAssertGreaterThan(second.minY, first.maxY, "the second button isn't under the first")
    }

    private func layOut(
        _ first: String, _ firstImage: String,
        _ second: String, _ secondImage: String,
        size: DynamicTypeSize = .large
    ) throws -> (CGRect, CGRect) {
        let recorder = GeometryRecorder()
        let space = NamedCoordinateSpace.named("pair")
        performLayout(
            of: IMButtonPair {
                Button(first, systemImage: firstImage) {}
                    .buttonStyle(.imPrimary)
                    .recordFrame(into: recorder, id: 0, in: space)
                Button(second, systemImage: secondImage) {}
                    .buttonStyle(.imSecondary)
                    .recordFrame(into: recorder, id: 1, in: space)
            }
            .frame(width: width)
            .coordinateSpace(space)
            .dynamicTypeSize(size),
            width: width
        )
        return (try XCTUnwrap(recorder.frames[0]), try XCTUnwrap(recorder.frames[1]))
    }
}
