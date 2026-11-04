import SwiftUI
import XCTest
@testable import iOSMtrls

/// The greedy `IMFlowLayout`, laid out directly over fixed-size boxes and
/// through `IMChipGroup`, which wraps its chips with it. The chip tests use
/// fixed-size custom labels so every chip's size is known exactly: chip =
/// label + (2 × `spacing.md`, 2 × (`spacing.xs` + 2)) = label + (24, 12) at
/// standard tokens.
@MainActor
final class FlowLayoutTests: XCTestCase {
    private static let chipPadding = CGSize(width: 24, height: 12)

    // MARK: IMFlowLayout

    func testFlowLayoutDefaultsToTheSmallSpacingToken() {
        // Two 50pt boxes share a line 8pt apart; the third wraps 8pt below.
        let result = layOutFlow(IMFlowLayout(), boxes: [(50, 20), (50, 20), (50, 20)], width: 120)
        XCTAssertEqual(result.origins, [
            CGPoint(x: 0, y: 0),
            CGPoint(x: 50 + IMTheme.Spacing.sm, y: 0),
            CGPoint(x: 0, y: 20 + IMTheme.Spacing.sm),
        ])
        XCTAssertEqual(result.size, CGSize(width: 108, height: 48))
    }

    func testFlowLayoutSpacingSetsBothGaps() {
        let result = layOutFlow(IMFlowLayout(spacing: 10), boxes: [(50, 20), (50, 20), (50, 20)], width: 120)
        XCTAssertEqual(result.origins, [CGPoint(x: 0, y: 0), CGPoint(x: 60, y: 0), CGPoint(x: 0, y: 30)])
        XCTAssertEqual(result.size, CGSize(width: 110, height: 50))
    }

    func testFlowLayoutLineSpacingSetsTheGapBetweenLines() {
        let result = layOutFlow(IMFlowLayout(spacing: 10, lineSpacing: 4), boxes: [(50, 20), (50, 20), (50, 20)], width: 120)
        XCTAssertEqual(result.origins, [CGPoint(x: 0, y: 0), CGPoint(x: 60, y: 0), CGPoint(x: 0, y: 24)])
        XCTAssertEqual(result.size, CGSize(width: 110, height: 44))
    }

    func testFlowLayoutLinesAreAsTallAsTheirTallestItem() {
        // Line 1 holds a 20pt and a 40pt box, top-aligned; line 2 a 20pt box.
        let result = layOutFlow(IMFlowLayout(spacing: 10), boxes: [(50, 20), (50, 40), (150, 20)], width: 120)
        XCTAssertEqual(result.origins, [CGPoint(x: 0, y: 0), CGPoint(x: 60, y: 0), CGPoint(x: 0, y: 50)])
        XCTAssertEqual(result.size, CGSize(width: 150, height: 70))
    }

    func testFlowLayoutClampsAnOversizedItemToTheContainer() {
        // A flexible 400pt box in a 300pt container is offered 300 and takes it.
        let result = layOutFlow(IMFlowLayout(spacing: 10), boxes: [(50, 20), (400, 20), (50, 20)], width: 300, flexible: true)
        XCTAssertEqual(result.origins, [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 30), CGPoint(x: 0, y: 60)])
        XCTAssertEqual(result.widths, [50, 300, 50])
        XCTAssertEqual(result.size, CGSize(width: 300, height: 80))
    }

    func testFlowLayoutWithNoSubviewsHasZeroSize() {
        let result = layOutFlow(IMFlowLayout(), boxes: [], width: 300)
        XCTAssertEqual(result.size, .zero)
    }

    // MARK: IMChipGroup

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

    func testRigidOversizedItemKeepsTheLinesTheLayoutMeasured() {
        // At 300 wide, two 100pt boxes fit a line and the rigid 350pt box takes
        // one alone: four lines, 104pt tall. The layout reports 350 wide, its
        // widest line, and three boxes would fit a line at that width; the
        // lines placed have to be the lines measured.
        let boxes: [(CGFloat, CGFloat)] = Array(repeating: (100, 20), count: 6) + [(350, 20)]
        let result = layOutFlow(IMFlowLayout(), boxes: boxes, width: 300)
        XCTAssertEqual(result.size, CGSize(width: 350, height: 104))
        XCTAssertEqual(result.origins, [
            CGPoint(x: 0, y: 0), CGPoint(x: 108, y: 0),
            CGPoint(x: 0, y: 28), CGPoint(x: 108, y: 28),
            CGPoint(x: 0, y: 56), CGPoint(x: 108, y: 56),
            CGPoint(x: 0, y: 84),
        ])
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

    private struct FlowResult {
        var size: CGSize
        var origins: [CGPoint]
        var widths: [CGFloat]
    }

    /// Lays `boxes` (width, height) out in `layout` at `width`. `flexible`
    /// makes each box's width ideal rather than fixed, so a narrower
    /// proposal can shrink it.
    private func layOutFlow(
        _ layout: IMFlowLayout,
        boxes sizes: [(CGFloat, CGFloat)],
        width: CGFloat,
        flexible: Bool = false,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> FlowResult {
        let boxes = sizes.enumerated().map { Box(id: $0.offset, size: CGSize(width: $0.element.0, height: $0.element.1)) }
        let recorder = GeometryRecorder()
        let space = NamedCoordinateSpace.named("flow")
        let flow = layout {
            ForEach(boxes) { box in
                Color.clear
                    .frame(
                        minWidth: flexible ? nil : box.size.width,
                        idealWidth: box.size.width,
                        maxWidth: box.size.width
                    )
                    .frame(height: box.size.height)
                    .recordFrame(into: recorder, id: box.id, in: space)
            }
        }
        .coordinateSpace(space)
        .recordSize(into: recorder)

        performLayout(of: flow.frame(width: width, alignment: .topLeading), width: width)

        let frames = boxes.map { box -> CGRect in
            guard let frame = recorder.frames[box.id] else {
                XCTFail("box \(box.id) was never laid out", file: file, line: line)
                return .zero
            }
            return frame
        }
        return FlowResult(
            size: recorder.size ?? CGSize(width: -1, height: -1),
            origins: frames.map(\.origin),
            widths: frames.map(\.width)
        )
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
