import SwiftUI
import XCTest
@testable import iOSMtrls

/// What `IMSegmentedControl` draws 6 pt in from one end of a 300 pt
/// control, halfway down — the track when another segment is chosen, the
/// thumb when the segment at that end is — in each look and under Reduce
/// Transparency, and its size in every look and at a large text size.
@MainActor
final class SegmentedControlTests: XCTestCase {
    private static let width: CGFloat = 300

    private static func options(_ labels: [String]) -> [IMSegmentedControl<String>.Option] {
        labels.map { .init(label: $0, value: $0) }
    }

    /// The pixel 6 pt in from the leading end (the trailing end with
    /// `atTrailingEnd`), halfway down, of a Day / Week / Month control with
    /// `chosen` selected, sitting on `on` over `over`, in an app whose
    /// setting is `fill`, with or without Reduce Transparency.
    private func pixel(
        _ scheme: ColorScheme,
        over: Color,
        fill: IMSurfaceFill,
        on background: IMContentBackground = .surface,
        reduceTransparency: Bool = false,
        chosen: String,
        atTrailingEnd: Bool = false,
        direction: LayoutDirection = .leftToRight
    ) throws -> [Int] {
        let view = IMSegmentedControl(selection: .constant(chosen), options: Self.options(["Day", "Week", "Month"]))
            .imContentBackground(background)
            .background(over)
            .imTokens { $0.surfaceFill = fill }
            .environment(\.layoutDirection, direction)
            .environment(\._accessibilityReduceTransparency, reduceTransparency)
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
        renderer.proposedSize = ProposedViewSize(width: Self.width, height: nil)
        renderer.scale = 2
        let height = try XCTUnwrap(renderer.cgImage).height / 2
        let x = atTrailingEnd ? Self.width - 6 : 6
        return try renderedPixel(of: view, at: CGPoint(x: x, y: CGFloat(height) / 2), scheme: scheme, width: Self.width)
    }

    /// The darkest pixel (the least of its red, green and blue) of `view`
    /// rendered 300 pt wide at 2x in `scheme`, across `columns` (in points)
    /// within 3 pt of half its height.
    private func darkestPixel(of view: some View, scheme: ColorScheme, inside columns: ClosedRange<Int>) throws -> Int {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
        renderer.proposedSize = ProposedViewSize(width: Self.width, height: nil)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.cgImage, "nothing rendered")
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(CGContext(
            data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rows = (height / 2 - 6)...(height / 2 + 6)
        var darkest = 255
        for y in rows {
            for x in (columns.lowerBound * 2)...(columns.upperBound * 2) {
                let i = (y * width + x) * 4
                darkest = min(darkest, Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]))
            }
        }
        return darkest
    }

    /// The laid-out size of a control of `labels`, the first chosen.
    private func size(
        _ labels: [String],
        fill: IMSurfaceFill = .solid,
        on background: IMContentBackground = .surface,
        textSize: DynamicTypeSize = .large
    ) -> CGSize? {
        let recorder = GeometryRecorder()
        performLayout(
            of: IMSegmentedControl(selection: .constant(labels[0]), options: Self.options(labels))
                .recordSize(into: recorder)
                .imContentBackground(background)
                .imTokens { $0.surfaceFill = fill }
                .dynamicTypeSize(textSize),
            width: Self.width
        )
        return recorder.size
    }

    func testASolidAppDrawsTheQuietTrack() throws {
        for (scheme, under) in [(ColorScheme.light, Color.white), (.dark, .black)] {
            assertPixel(try pixel(scheme, over: under, fill: .solid, chosen: "Month"),
                        try referencePixel(of: IMTheme.neutralFill, scheme: scheme, over: under), "\(scheme)")
        }
    }

    /// Drawn over the opposite color, the thumb still shows exactly its own
    /// fill, `segmentThumbFill`: white in light mode, gray in dark mode.
    func testASolidAppMarksTheChoiceWithAnOpaqueThumb() throws {
        for (scheme, under, other) in [(ColorScheme.light, Color.black, Color.white), (.dark, .white, .black)] {
            assertPixel(try pixel(scheme, over: under, fill: .solid, chosen: "Day"),
                        try referencePixel(of: IMTheme.segmentThumbFill, scheme: scheme, over: other), "\(scheme)")
        }
    }

    /// Over dark art in light mode the other labels take the art's light
    /// ink, but the chosen one sits on the white thumb, so it takes the
    /// mode's dark text: the darkest pixel across the middle of the chosen
    /// segment is its label, near black.
    func testTheChosenLabelOnTheSolidThumbTakesTheModesTextOverArt() throws {
        let view = IMSegmentedControl(selection: .constant("Day"), options: Self.options(["Day", "Week", "Month"]))
            .imContentBackground(.art(.dark))
            .background(Color.black)
        let darkest = try darkestPixel(of: view, scheme: .light, inside: 20...80)
        XCTAssertLessThan(darkest, 80, "the chosen label took the art's light ink on the white thumb")
    }

    func testAFrostedAppTintsTheTrackOnFrost() throws {
        for (scheme, under) in [(ColorScheme.light, Color.black), (.dark, .white)] {
            assertPixel(try pixel(scheme, over: under, fill: .frosted, on: .frosted, chosen: "Month"),
                        try referencePixel(of: IMTheme.Frosted.embeddedFill, scheme: scheme, over: under), "\(scheme)")
        }
    }

    /// `ImageRenderer` draws the blur under frost as a placeholder, so only
    /// the difference from the solid track is pinned, not the frost's color.
    func testAFrostedAppFrostsTheTrackOnTheBackdrop() throws {
        XCTAssertNotEqual(try pixel(.light, over: .white, fill: .frosted, chosen: "Month"),
                          try pixel(.light, over: .white, fill: .solid, chosen: "Month"),
                          "the frosted app drew the solid track")
    }

    /// No white or black pill in a frosted app: the choice is the accent,
    /// on the backdrop layer and on frost alike.
    func testAFrostedAppMarksTheChoiceWithTheAccent() throws {
        for background in [IMContentBackground.surface, .frosted] {
            for (scheme, under) in [(ColorScheme.light, Color.white), (.dark, .black)] {
                assertPixel(try pixel(scheme, over: under, fill: .frosted, on: background, chosen: "Day"),
                            try referencePixel(of: Color.accentColor, scheme: scheme, over: under),
                            "\(background) \(scheme)")
            }
        }
    }

    /// Under Reduce Transparency a frosted app draws the solid control, on
    /// the backdrop layer and on frost alike: the quiet track, and the
    /// opaque `segmentThumbFill` thumb (white light, gray dark), not the
    /// accent.
    func testReduceTransparencyDrawsTheSolidControl() throws {
        for background in [IMContentBackground.surface, .frosted] {
            for (scheme, under, other) in [(ColorScheme.light, Color.black, Color.white), (.dark, .white, .black)] {
                assertPixel(try pixel(scheme, over: under, fill: .frosted, on: background, reduceTransparency: true, chosen: "Month"),
                            try referencePixel(of: IMTheme.neutralFill, scheme: scheme, over: under),
                            "track \(background) \(scheme)")
                assertPixel(try pixel(scheme, over: under, fill: .frosted, on: background, reduceTransparency: true, chosen: "Day"),
                            try referencePixel(of: IMTheme.segmentThumbFill, scheme: scheme, over: other),
                            "thumb \(background) \(scheme)")
            }
        }
    }

    func testTheFirstSegmentSitsAtTheTrailingEndRightToLeft() throws {
        let thumb = try referencePixel(of: IMTheme.segmentThumbFill, scheme: .light, over: .black)
        assertPixel(try pixel(.light, over: .black, fill: .solid, chosen: "Day", atTrailingEnd: true, direction: .rightToLeft),
                    thumb, "the chosen first segment isn't at the trailing end")
        XCTAssertNotEqual(try pixel(.light, over: .black, fill: .solid, chosen: "Day", direction: .rightToLeft),
                          thumb, "the thumb stayed at the leading end")
    }

    func testEveryLookIsTheSameSize() {
        let solid = size(["Day", "Week", "Month"])
        XCTAssertNotNil(solid, "the control was never laid out")
        XCTAssertEqual(size(["Day", "Week", "Month"], fill: .frosted), solid)
        XCTAssertEqual(size(["Day", "Week", "Month"], fill: .frosted, on: .frosted), solid)
    }

    func testTheControlGrowsWithTheTextSizeAndWrapsALongLabel() throws {
        let regular = try XCTUnwrap(size(["A", "B", "C"])).height
        let large = try XCTUnwrap(size(["A", "B", "C"], textSize: .accessibility3)).height
        let wrapped = try XCTUnwrap(size(["Whole bean", "Espresso", "Filter"], textSize: .accessibility3)).height
        XCTAssertGreaterThan(large, regular, "the segments don't grow with the text")
        XCTAssertGreaterThan(wrapped, large, "a label too long for its segment doesn't wrap")
    }
}
