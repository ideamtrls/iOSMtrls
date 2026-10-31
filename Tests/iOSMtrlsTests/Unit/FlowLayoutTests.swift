import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMChipGroup`'s private greedy `FlowLayout`, exercised through the public
/// chip group with fixed-size custom labels so every chip's size is known
/// exactly: chip = label + (2 × `spacing.md`, 2 × (`spacing.xs` + 2)) =
/// label + (24, 12) at standard tokens.
@MainActor
final class FlowLayoutTests: XCTestCase {
    private static let chipPadding = CGSize(width: 24, height: 12)

    func testItemsThatFitShareOneRow() {
        // Chips 50, 60, 70 wide with 10pt gaps → 200pt row.
        let result = layOut(labels: [(26, 20), (36, 20), (46, 20)], spacing: 10, width: 300)
        XCTAssertEqual(result.size, CGSize(width: 200, height: 32))
        XCTAssertEqual(result.chipOrigins, [CGPoint(x: 0, y: 0), CGPoint(x: 60, y: 0), CGPoint(x: 130, y: 0)])
    }

    func testExactFitStaysOnTheRow() {
        let result = layOut(labels: [(26, 20), (36, 20), (46, 20)], spacing: 10, width: 200)
        XCTAssertEqual(result.size, CGSize(width: 200, height: 32))
        XCTAssertEqual(result.chipOrigins[2], CGPoint(x: 130, y: 0))
    }

    func testOverflowWrapsToNextRow() {
        let result = layOut(labels: [(26, 20), (36, 20), (46, 20)], spacing: 10, width: 199)
        // Row 1: 50 + 10 + 60 = 120; row 2: the 70pt chip, one gap below.
        XCTAssertEqual(result.size, CGSize(width: 120, height: 32 + 10 + 32))
        XCTAssertEqual(result.chipOrigins, [CGPoint(x: 0, y: 0), CGPoint(x: 60, y: 0), CGPoint(x: 0, y: 42)])
    }

    func testOversizedItemIsClampedToContainerOnItsOwnRow() {
        // A chip that would be 400pt in a 300pt container is re-proposed the
        // container width, so its flexible label shrinks to 276 (300 - 24).
        let result = layOut(labels: [(26, 20), (376, 20), (26, 20)], spacing: 10, width: 300, flexibleLabels: true)
        XCTAssertEqual(result.chipOrigins, [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 42), CGPoint(x: 0, y: 84)])
        XCTAssertEqual(result.labelWidths, [26, 276, 26])
        XCTAssertEqual(result.size, CGSize(width: 300, height: 32 * 3 + 10 * 2))
    }

    func testRigidOversizedItemGetsItsOwnRowUnshrunk() {
        // A fixed-width 400pt chip can't take the clamp: it's still placed
        // alone and reported at its real width.
        let result = layOut(labels: [(26, 20), (376, 20), (26, 20)], spacing: 10, width: 300)
        XCTAssertEqual(result.chipOrigins, [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 42), CGPoint(x: 0, y: 84)])
        XCTAssertEqual(result.size, CGSize(width: 400, height: 32 * 3 + 10 * 2))
    }

    func testRowHeightIsTallestItemInRow() {
        // Row 1 holds a 32pt and a 52pt chip; row 2 a 32pt chip.
        let result = layOut(labels: [(26, 20), (26, 40), (176, 20)], spacing: 10, width: 200)
        XCTAssertEqual(result.chipOrigins[2], CGPoint(x: 0, y: 52 + 10))
        XCTAssertEqual(result.size.height, 52 + 10 + 32)
    }

    func testUnboundedWidthKeepsEverythingOnOneRow() {
        let result = layOut(labels: [(176, 20), (176, 20), (176, 20)], spacing: 10, width: nil)
        XCTAssertEqual(result.size, CGSize(width: 200 * 3 + 20, height: 32))
    }

    func testEmptyGroupHasZeroSize() {
        let result = layOut(labels: [], spacing: 10, width: 300)
        XCTAssertEqual(result.size, .zero)
    }

    func testDefaultSpacingIsInheritedSmallSpacingToken() {
        let standard = layOut(labels: [(26, 20), (26, 20)], spacing: nil, width: 300)
        XCTAssertEqual(standard.chipOrigins[1], CGPoint(x: 50 + IMTheme.Spacing.sm, y: 0))

        let retuned = layOut(labels: [(26, 20), (26, 20)], spacing: nil, width: 300) { $0.spacing.sm = 3 }
        XCTAssertEqual(retuned.chipOrigins[1], CGPoint(x: 53, y: 0))
    }

    // MARK: Harness

    private struct Box: Identifiable {
        let id: Int
        let size: CGSize
    }

    private struct Result {
        var size: CGSize
        var chipOrigins: [CGPoint]
        var labelWidths: [CGFloat]
    }

    /// `flexibleLabels` makes each label's width ideal rather than fixed, so
    /// a narrower proposal can shrink it.
    private func layOut(
        labels: [(CGFloat, CGFloat)],
        spacing: CGFloat?,
        width: CGFloat?,
        flexibleLabels: Bool = false,
        tokens: @escaping (inout IMTokens) -> Void = { _ in },
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> Result {
        let boxes = labels.enumerated().map { Box(id: $0.offset, size: CGSize(width: $0.element.0, height: $0.element.1)) }
        let recorder = GeometryRecorder()
        let space = NamedCoordinateSpace.named("flow")
        let group = IMChipGroup(boxes, id: \.id, selection: .constant([]), spacing: spacing) { box in
            Color.clear
                .frame(
                    minWidth: flexibleLabels ? nil : box.size.width,
                    idealWidth: box.size.width,
                    maxWidth: box.size.width
                )
                .frame(height: box.size.height)
                .recordFrame(into: recorder, id: box.id, in: space)
        }
        .coordinateSpace(space)
        .recordSize(into: recorder)
        .imTokens(tokens)

        if let width {
            performLayout(of: group.frame(width: width, alignment: .topLeading), width: width)
        } else {
            performLayout(of: group.fixedSize())
        }

        let origins = boxes.map { box -> CGPoint in
            guard let frame = recorder.frames[box.id] else {
                XCTFail("chip \(box.id) was never laid out", file: file, line: line)
                return .zero
            }
            return CGPoint(x: frame.minX - Self.chipPadding.width / 2, y: frame.minY - Self.chipPadding.height / 2)
        }
        let labelWidths = boxes.map { recorder.frames[$0.id]?.width ?? -1 }
        return Result(size: recorder.size ?? CGSize(width: -1, height: -1), chipOrigins: origins, labelWidths: labelWidths)
    }
}
