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

    func testFrostTakesTheFrostedSecondary() {
        for scheme in [ColorScheme.light, .dark] {
            XCTAssertEqual(paint(IMTheme.Text.primary, scheme, .frosted), paint(Color.primary, scheme), "\(scheme)")
            XCTAssertEqual(paint(IMTheme.Text.secondary, scheme, .frosted), paint(IMTheme.Frosted.secondaryText, scheme), "\(scheme)")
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

    /// A destructive label takes the token on surfaces and frost, and on art
    /// the red that holds in that tone.
    func testDestructiveTakesTheTokenOffArtAndTheArtsRedOnIt() {
        var tokens = IMTokens.standard
        tokens.semantic.destructive = .purple
        for background in [IMContentBackground.surface, .frosted] {
            XCTAssertEqual(renderedColor(of: IMTextStyle.destructive, background: background, tokens: tokens), renderedColor(of: Color.purple), "\(background)")
        }
        for scheme in [ColorScheme.light, .dark] {
            XCTAssertEqual(renderedColor(of: IMTextStyle.destructive, scheme: scheme, background: .art(.light), tokens: tokens), [122, 28, 23, 255])
            XCTAssertEqual(renderedColor(of: IMTextStyle.destructive, scheme: scheme, background: .art(.dark), tokens: tokens), [255, 181, 176, 255])
        }
    }

    /// The art reports its tone up the tree — the mode's, or the one the app
    /// gave it — for chrome drawn outside the content.
    func testArtReportsItsToneUpTheTree() {
        XCTAssertEqual(reportedTone(.light) { Color.clear.imArtBackdrop { Color.white } }, .light)
        XCTAssertEqual(reportedTone(.dark) { Color.clear.imArtBackdrop { Color.white } }, .dark)
        XCTAssertEqual(reportedTone(.light) { Color.clear.imArtBackdrop(tone: .dark) { Color.black } }, .dark)
        XCTAssertEqual(reportedTone(.dark) { Color.clear.imArtRows() }, .dark)
        XCTAssertNil(reportedTone(.light) { Color.clear })
    }

    /// `.automatic` follows the reported tone, else the scheme; the pinned
    /// styles ignore both.
    func testStatusBarStyleFollowsTheToneUnderIt() {
        XCTAssertEqual(IMStatusBarStyle.automatic.resolved(reportedTone: nil, colorScheme: .light), .darkContent)
        XCTAssertEqual(IMStatusBarStyle.automatic.resolved(reportedTone: nil, colorScheme: .dark), .lightContent)
        XCTAssertEqual(IMStatusBarStyle.automatic.resolved(reportedTone: .dark, colorScheme: .light), .lightContent)
        XCTAssertEqual(IMStatusBarStyle.automatic.resolved(reportedTone: .light, colorScheme: .dark), .darkContent)
        XCTAssertEqual(IMStatusBarStyle.lightContent.resolved(reportedTone: .light, colorScheme: .light), .lightContent)
        XCTAssertEqual(IMStatusBarStyle.darkContent.resolved(reportedTone: .dark, colorScheme: .dark), .darkContent)
    }

    /// A view can declare the tone under the status bar, and a hidden
    /// kept-place view's art reports nothing.
    func testStatusBarToneAndHiddenRoots() {
        XCTAssertEqual(reportedTone(.light) { Color.clear.imStatusBarTone(.dark) }, .dark)
        XCTAssertNil(reportedTone(.dark) { Color.clear.imArtBackdrop { Color.white }.imKeepsPlace(isShowing: false) })
        XCTAssertEqual(reportedTone(.light) {
            ZStack {
                Color.clear.imArtBackdrop(tone: .dark) { Color.black }.imKeepsPlace(isShowing: false)
                Color.clear.imArtRows().imKeepsPlace(isShowing: true)
            }
        }, .light)
    }

    /// An empty state on dark art draws its text light, even in light mode.
    func testEmptyStateOnArtTakesTheArtsColors() throws {
        func brightPixels(_ background: IMContentBackground) throws -> Int {
            let renderer = ImageRenderer(content:
                IMEmptyState("No Music", systemImage: "music.note", description: "Songs you add show up here.")
                    .frame(width: 300, height: 300)
                    .environment(\.imContentBackground, background)
                    .background(Color.black)
                    .environment(\.colorScheme, .light)
            )
            renderer.scale = 1
            let image = try XCTUnwrap(renderer.cgImage)
            var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
            let context = CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            context?.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return stride(from: 0, to: bytes.count, by: 4).filter { bytes[$0] > 180 && bytes[$0 + 1] > 180 && bytes[$0 + 2] > 180 }.count
        }
        XCTAssertGreaterThan(try brightPixels(.art(.dark)), 500, "the empty state on dark art didn't draw light text")
        XCTAssertLessThan(try brightPixels(.surface), 50, "the empty state on the light page drew light text")
    }

    // MARK: Surfaces

    func testCardsTellTheirContentWhatTheyAre() {
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard() }, .surface)
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard().imTokens { $0.surfaceFill = .frosted } }, .frosted)
        // A tinted card, on frost in a frosted app, puts its content on frost too.
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard().imContentBackground(.frosted).imTokens { $0.surfaceFill = .frosted } }, .frosted)
        // A solid card, on frost or on art, puts its content back on the mode's surface.
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard().imContentBackground(.frosted) }, .surface)
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard().imContentBackground(.art(.dark)) }, .surface)
        // A nested card draws nothing, so its content stays on the outer one.
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imCard().imCard().imTokens { $0.surfaceFill = .frosted } }, .frosted)
        // A filled button's label sits on its surface.
        XCTAssertEqual(background { probe in
            Button {} label: { BackgroundProbeView(probe: probe) }
                .buttonStyle(.imPrimary).imContentBackground(.art(.light)).imTokens { $0.surfaceFill = .frosted }
        }, .frosted)
    }

    /// A flat row paints its own fill on the page and none inside a card.
    func testFlatRowsTellTheirContentOnlyWhenTheyPaint() {
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imFlatRowSurface().imContentBackground(.art(.dark)) }, .surface)
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imFlatRowSurface().imCard().imTokens { $0.surfaceFill = .frosted } }, .frosted)
    }

    /// In a frosted app a flat row puts its content on frost wherever it
    /// stands: frosted on the backdrop layer, the tint on frost. A solid
    /// app's row stays solid on frost. On frost it draws exactly the tint,
    /// out to its edge: a full-bleed row has no shape to outline.
    func testFlatRowsOnFrostTint() throws {
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imFlatRowSurface().imContentBackground(.frosted).imTokens { $0.surfaceFill = .frosted } }, .frosted)
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imFlatRowSurface().imContentBackground(.art(.dark)).imTokens { $0.surfaceFill = .frosted } }, .frosted)
        XCTAssertEqual(background { BackgroundProbeView(probe: $0).imFlatRowSurface().imContentBackground(.frosted) }, .surface)

        // A 64 pt row, so the middle and the edge both lie clear of the text.
        let row = Text("Row")
            .imRowPadding()
            .imFlatRowSurface()
            .imContentBackground(.frosted)
            .background(Color.black)
            .imTokens { $0.surfaceFill = .frosted }
        let tint = try referencePixel(of: IMTheme.Frosted.embeddedFill, scheme: .light, over: .black)
        XCTAssertEqual(try renderedPixel(of: row, at: CGPoint(x: 201, y: 32), scheme: .light), tint, "the middle of the row")
        XCTAssertEqual(try renderedPixel(of: row, at: CGPoint(x: 0.25, y: 32), scheme: .light), tint, "an edge on the row")
    }

    /// In a container that fills its rows itself, a flat row draws no fill
    /// over the container's, and its content keeps what the container told it.
    func testAFlatRowInAContainerThatFillsItDrawsNoFill() throws {
        let row = Text("Row")
            .imRowPadding()
            .imFlatRowSurface()
            .environment(\.imContainerFillsRows, true)
            .imContentBackground(.frosted)
            .background(Color.black)
            .imTokens { $0.surfaceFill = .frosted }
        XCTAssertEqual(try renderedPixel(of: row, at: CGPoint(x: 201, y: 32), scheme: .light), [0, 0, 0])
        XCTAssertEqual(background {
            BackgroundProbeView(probe: $0)
                .imFlatRowSurface()
                .environment(\.imContainerFillsRows, true)
                .imContentBackground(.art(.dark))
                .imTokens { $0.surfaceFill = .frosted }
        }, .art(.dark))
    }

    func testThePageIsASurface() {
        XCTAssertEqual(background { BackgroundProbeView(probe: $0) }, .surface)
    }

    // MARK: Helpers

    private func paint(_ style: some ShapeStyle, _ scheme: ColorScheme, _ background: IMContentBackground = .surface) -> [Int] {
        renderedColor(of: style, scheme: scheme, background: background)
    }

    private func reportedTone<V: View>(_ scheme: ColorScheme, _ content: () -> V) -> IMArtTone? {
        let box = ToneBox()
        performLayout(of:
            content()
                .frame(width: 100, height: 100)
                .onPreferenceChange(IMArtTonePreferenceKey.self) { box.tone = $0 }
                .environment(\.colorScheme, scheme),
            width: 100
        )
        return box.tone
    }

    private func background<V: View>(_ content: (BackgroundProbe) -> V) -> IMContentBackground? {
        let probe = BackgroundProbe()
        performLayout(of: content(probe), width: 300)
        return probe.background
    }
}

/// The tone a test read from the art's preference.
@MainActor
private final class ToneBox {
    var tone: IMArtTone?
}
