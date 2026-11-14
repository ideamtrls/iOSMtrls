import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMTheme.Text.primary` and `.secondary` resolve from what they sit on, and
/// the library's surfaces tell their content what that is.
@MainActor
final class ContentBackgroundTests: XCTestCase {
    // MARK: Text styles

    func testSurfaceTakesTheSystemLabels() {
        for scheme in [ColorScheme.light, .dark] {
            XCTAssertEqual(paint(IMTheme.Text.primary, scheme, .surface), paint(Color.primary, scheme), "\(scheme)")
            XCTAssertEqual(paint(IMTheme.Text.secondary, scheme, .surface), paint(Color.secondary, scheme), "\(scheme)")
        }
    }

    func testGlassTakesTheFrostedSecondary() {
        for scheme in [ColorScheme.light, .dark] {
            XCTAssertEqual(paint(IMTheme.Text.primary, scheme, .glass), paint(Color.primary, scheme), "\(scheme)")
            XCTAssertEqual(paint(IMTheme.Text.secondary, scheme, .glass), paint(IMTheme.Frosted.secondaryText, scheme), "\(scheme)")
        }
    }

    /// On art the tone decides, whatever the mode.
    func testArtTakesItsTonesColorsInEitherMode() {
        for scheme in [ColorScheme.light, .dark] {
            XCTAssertEqual(paint(IMTheme.Text.primary, scheme, .art(.light)), [0, 0, 0, 255], "\(scheme)")
            XCTAssertEqual(paint(IMTheme.Text.secondary, scheme, .art(.light)), [44, 44, 46, 255], "\(scheme)")
            XCTAssertEqual(paint(IMTheme.Text.primary, scheme, .art(.dark)), [255, 255, 255, 255], "\(scheme)")
            XCTAssertEqual(paint(IMTheme.Text.secondary, scheme, .art(.dark)), [209, 209, 214, 255], "\(scheme)")
        }
    }

    /// Art washed too lightly to hold the secondary color gets the primary.
    func testSecondaryOnArtThatCantHoldItTakesThePrimary() {
        let renderer = ImageRenderer(content:
            Rectangle()
                .fill(IMTheme.Text.secondary)
                .frame(width: 4, height: 4)
                .environment(\.imContentBackground, .art(.light))
                .environment(\.imArtSecondaryHolds, false)
        )
        renderer.scale = 1
        let painted = renderer.cgImage.flatMap { image -> [Int]? in
            var pixel = [UInt8](repeating: 0, count: 4)
            let context = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                    space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            context?.draw(image, in: CGRect(x: -2, y: -2, width: image.width, height: image.height))
            return pixel.map(Int.init)
        }
        XCTAssertEqual(painted, [0, 0, 0, 255])
    }

    // MARK: Surfaces

    func testCardsTellTheirContentWhatTheyAre() {
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard() }, .surface)
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard(fill: .frosted) }, .glass)
        // A solid card on art puts its content back on the mode's surface.
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard().imContentBackground(.art(.dark)) }, .surface)
        // A nested card draws nothing, so its content stays on the outer one.
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard().imCard(fill: .frosted) }, .glass)
        // A filled button's label sits on its surface.
        XCTAssertEqual(background { probe in
            Button {} label: { BackgroundProbeView(probe: probe) }
                .buttonStyle(.imPrimary(fill: .frosted))
                .imContentBackground(.art(.light))
        }, .glass)
    }

    /// A flat row paints its own fill on the page and none inside a card.
    func testFlatRowsTellTheirContentOnlyWhenTheyPaint() {
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imFlatRowSurface().imContentBackground(.art(.dark)) }, .surface)
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imFlatRowSurface().imCard(fill: .frosted) }, .glass)
    }

    func testThePageIsASurface() {
        XCTAssertEqual(background { BackgroundProbeView(probe: $0) }, .surface)
    }

    // MARK: Helpers

    private func paint(_ style: some ShapeStyle, _ scheme: ColorScheme, _ background: IMContentBackground = .surface) -> [Int] {
        renderedColor(of: style, scheme: scheme, background: background)
    }

    private func background<V: View>(_ content: (BackgroundProbe) -> V) -> IMContentBackground? {
        let probe = BackgroundProbe()
        performLayout(of: content(probe), width: 300)
        return probe.background
    }
}
