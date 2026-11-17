import SwiftUI
import XCTest
@testable import iOSMtrls

/// The frosted surface's fixed metrics, its layout and nesting matching the
/// solid surface's, the look a surface takes from the app's setting and what
/// it sits on, the ring drawn around a card only while solid, and the
/// action-grid tile height that `IMActionGridButton` draws at and callers
/// place around.
@MainActor
final class SurfaceFillTests: XCTestCase {
    func testActionGridTileHeightIsSeventySix() {
        XCTAssertEqual(IMTheme.ActionGrid.tileHeight, 76)
    }

    func testFrostIsTwentyFourAndMistTwenty() {
        XCTAssertEqual(IMBlur.frost.radius, 24)
        XCTAssertEqual(IMBlur.mist.radius, 20)
    }

    /// A tile is exactly the public tile height tall, so a caller placing a
    /// view by `IMTheme.ActionGrid.tileHeight` lines up with a real grid row.
    func testActionGridButtonIsTileHeightTall() {
        let recorder = GeometryRecorder()
        performLayout(
            of: IMActionGridButton(systemImage: "play.circle", title: "Player") {}
                .recordSize(into: recorder),
            width: 120
        )
        guard let size = recorder.size else {
            return XCTFail("tile was never laid out")
        }
        XCTAssertEqual(size.height, IMTheme.ActionGrid.tileHeight, accuracy: 0.5)
    }

    /// A disabled tile greys its label and keeps its card: a solid tile stays
    /// the opaque `Surface.primary`, never see-through, so the remote's
    /// buttons hide the blurred screen even when one is off.
    func testADisabledTileKeepsItsCardOpaque() throws {
        for (scheme, under, card) in [(ColorScheme.light, Color.black, [255, 255, 255]), (.dark, .white, [0, 0, 0])] {
            assertPixel(try renderedPixel(
                of: IMActionGridButton(systemImage: "circle", title: "Today") {}
                    .disabled(true)
                    .frame(width: 120)
                    .padding(24)
                    .background(under),
                at: CGPoint(x: 24 + 6, y: 24 + 10),
                scheme: scheme
            ), card, "\(scheme)")
        }
    }

    /// A disabled toolbar chip greys its glyph and keeps its chip: a solid
    /// chip stays the opaque `Surface.primary`, never see-through, so a
    /// disabled button over a photo still hides the photo under it.
    func testADisabledToolbarChipKeepsItsFillOpaque() throws {
        for (scheme, under, chip) in [(ColorScheme.light, Color.black, [255, 255, 255]), (.dark, .white, [0, 0, 0])] {
            // The chip is centered in the 80 pt frame; the probe sits 14 pt
            // left of its center, inside the circle and clear of the glyph.
            assertPixel(try renderedPixel(
                of: IMToolbarButton(systemImage: "minus", accessibilityLabel: "Share") {}
                    .disabled(true)
                    .frame(width: 80, height: 80)
                    .background(under),
                at: CGPoint(x: 40 - 14, y: 40),
                scheme: scheme
            ), chip, "\(scheme)")
        }
    }

    /// The grid's public metrics are where its rows land, counted up from
    /// the bottom row, under a spacing override too.
    func testActionGridRowsLandWhereTheMetricsSay() {
        var tokens = IMTokens()
        tokens.spacing.md = 10
        tokens.spacing.lg = 20
        tokens.spacing.xxl = 40
        let metrics = tokens.actionGrid
        let recorder = GeometryRecorder()
        let space = NamedCoordinateSpace.named("grid")
        let height: CGFloat = 600
        performLayout(
            of: IMActionGrid {
                IMActionGridRow(
                    IMActionGridButton(systemImage: "a.circle", title: "A") {},
                    IMActionGridButton(systemImage: "b.circle", title: "B") {}
                )
                .recordFrame(into: recorder, id: 1, in: space)
                IMActionGridRow(
                    IMActionGridButton(systemImage: "c.circle", title: "C") {},
                    IMActionGridButton(systemImage: "d.circle", title: "D") {}
                )
                .recordFrame(into: recorder, id: 0, in: space)
            }
            .frame(width: 390, height: height)
            .coordinateSpace(space)
            .imTokens(tokens),
            width: 390
        )
        for row in [0, 1] {
            guard let frame = recorder.frames[row] else {
                return XCTFail("row \(row) was never laid out")
            }
            XCTAssertEqual(height - frame.maxY, metrics.rowBottom(row), accuracy: 0.5, "row \(row) bottom")
            XCTAssertEqual(height - frame.minY, metrics.rowTop(row), accuracy: 0.5, "row \(row) top")
            XCTAssertEqual(frame.minX, metrics.sideInset, accuracy: 0.5, "row \(row) side")
        }
        XCTAssertEqual(metrics.rowBottom(1), 40 + IMTheme.ActionGrid.tileHeight + 10)
        XCTAssertEqual(IMTokens.standard.actionGrid, IMActionGrid<EmptyView>.Metrics(tokens: .standard))
    }

    /// Frosted is a fill, not a layout: a card and a filled button in a
    /// frosted app are the size of their solid forms.
    func testFrostedKeepsTheSolidSize() {
        let solidCard = size { Text("Project Atlas").imRowPadding().imCard() }
        let frostedCard = size { Text("Project Atlas").imRowPadding().imCard().imTokens { $0.surfaceFill = .frosted } }
        let solidButton = size { Button("Play") {}.buttonStyle(.imPrimary) }
        let frostedButton = size { Button("Play") {}.buttonStyle(.imPrimary).imTokens { $0.surfaceFill = .frosted } }

        XCTAssertNotNil(solidCard, "the card was never laid out")
        XCTAssertNotNil(solidButton, "the button was never laid out")
        XCTAssertEqual(frostedCard, solidCard)
        XCTAssertEqual(frostedButton, solidButton)
    }

    /// A card nested in a card demotes in a frosted app as in a solid one: it
    /// draws nothing — no blur, fill, edge, shadow or padding — so the outer
    /// card renders exactly as it does around the bare content. Light mode
    /// would show a stray shadow, dark mode a stray edge.
    func testNestedFrostedCardDrawsNothing() throws {
        for scheme in [ColorScheme.light, .dark] {
            let bare = try pixels(scheme) { Text("Project Atlas").imRowPadding() }
            let nested = try pixels(scheme) {
                Text("Project Atlas").imRowPadding().imCard(padding: Self.inset).imTokens { $0.surfaceFill = .frosted }
            }
            XCTAssertEqual(nested.size, bare.size, "\(scheme)")
            XCTAssertTrue(nested.bytes == bare.bytes, "the nested frosted card drew something in \(scheme) mode")
        }
    }

    /// The card disclosure follows the setting: in a frosted app it draws
    /// the frosted card, so its content sits on frost and the card is
    /// translucent where the solid card is opaque white. (`ImageRenderer`
    /// draws the UIKit blur under the frost as a placeholder, so only the
    /// difference from solid is pinned, not the frost's colour.)
    func testFrostedDisclosureDrawsFrosted() throws {
        let solidSurface = SurfaceProbe()
        let frostedSurface = SurfaceProbe()
        let solid = try headerPixel { disclosure(.solid, probe: solidSurface) }
        let frosted = try headerPixel { disclosure(.frosted, probe: frostedSurface) }

        XCTAssertEqual(solidSurface.onPrimarySurface, true, "the solid disclosure's content isn't on a solid card")
        XCTAssertEqual(frostedSurface.onPrimarySurface, false, "the frosted disclosure's content isn't on frost")
        XCTAssertEqual(solid, [255, 255, 255], "the solid card isn't opaque white")
        XCTAssertNotEqual(frosted, solid, "the frosted disclosure drew the solid card")
    }

    /// A card sitting on frost in a frosted app takes the tint: exactly
    /// `Frosted.embeddedFill` over what lies behind, with no blur of its own.
    func testACardOnFrostDrawsTheTint() throws {
        for (scheme, under) in [(ColorScheme.light, Color.black), (.dark, .white)] {
            let tint = try referencePixel(of: IMTheme.Frosted.embeddedFill, scheme: scheme, over: under)
            assertPixel(try cardPixel(scheme, over: under, fill: .frosted), tint, "\(scheme)")
        }
    }

    /// In a solid app a card on frost stays the opaque `Surface.primary`.
    func testASolidAppKeepsCardsOnFrostSolid() throws {
        assertPixel(try cardPixel(.light, over: .black, fill: .solid), [255, 255, 255])
        assertPixel(try cardPixel(.dark, over: .white, fill: .solid), [0, 0, 0])
    }

    /// What sits on a card resolves the look after the card's: solid in a
    /// solid app, and in a frosted app the tint, on a frosted card and on a
    /// tinted one alike.
    func testWhatSitsOnASurfaceTakesTheNextLook() {
        XCTAssertEqual(look { LookProbeView(probe: $0).imCard() }, .solid)
        XCTAssertEqual(look { LookProbeView(probe: $0).imCard().imTokens { $0.surfaceFill = .frosted } }, .tinted)
        XCTAssertEqual(look { LookProbeView(probe: $0).imCard().imContentBackground(.frosted).imTokens { $0.surfaceFill = .frosted } }, .tinted)
    }

    /// The `selectionRing` ring the tiles, the banner and the alert draw
    /// around their card shows only while solid: a frosted or tinted card
    /// already has the frosted edge, and a ring over it would double it.
    func testTheSolidOutlineDrawsOnlyOnSolid() throws {
        let ringed = Color.white.frame(width: 40, height: 40).imSolidOutline(Rectangle())
        let edge = CGPoint(x: 0.25, y: 20)
        XCTAssertEqual(
            try renderedPixel(of: ringed, at: edge, scheme: .light),
            try referencePixel(of: IMTheme.selectionRing, scheme: .light, over: .white),
            "a solid app lost the ring"
        )
        XCTAssertEqual(
            try renderedPixel(of: ringed.imTokens { $0.surfaceFill = .frosted }, at: edge, scheme: .light),
            [255, 255, 255],
            "a frosted app drew the ring over the frosted edge"
        )
    }

    /// Under Reduce Transparency a frosted app's surfaces are solid, so the
    /// ring comes back with them.
    func testReduceTransparencyBringsTheSolidOutlineBack() throws {
        let ringed = Color.white.frame(width: 40, height: 40).imSolidOutline(Rectangle())
        XCTAssertEqual(
            try renderedPixel(
                of: ringed.imTokens { $0.surfaceFill = .frosted }.environment(\._accessibilityReduceTransparency, true),
                at: CGPoint(x: 0.25, y: 20),
                scheme: .light
            ),
            try referencePixel(of: IMTheme.selectionRing, scheme: .light, over: .white),
            "the ring is missing under Reduce Transparency"
        )
    }

    /// Under Reduce Transparency a card on frost in a frosted app is the
    /// opaque `Surface.primary`, not the tint.
    func testReduceTransparencyMakesAFrostedAppsCardSolid() throws {
        assertPixel(try cardPixel(.light, over: .black, fill: .frosted, reduceTransparency: true), [255, 255, 255])
        assertPixel(try cardPixel(.dark, over: .white, fill: .frosted, reduceTransparency: true), [0, 0, 0])
    }

    private static let inset = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

    /// An expanded card disclosure in an app whose setting is `fill`, its
    /// content recording the surface it sits on.
    private func disclosure(_ fill: IMSurfaceFill, probe: SurfaceProbe) -> some View {
        DisclosureGroup("Advanced", isExpanded: .constant(true)) {
            SurfaceProbeView(probe: probe)
        }
        .disclosureGroupStyle(.imCard)
        .imTokens { $0.surfaceFill = fill }
    }

    /// The pixel 4 pt inside the leading edge of a one-line row card, 32 pt
    /// down (the middle of its 64 pt row), standing on frost over `over` in
    /// an app whose setting is `fill`, with or without Reduce Transparency.
    private func cardPixel(
        _ scheme: ColorScheme,
        over: Color,
        fill: IMSurfaceFill,
        reduceTransparency: Bool = false
    ) throws -> [Int] {
        try renderedPixel(
            of: Text("Atlas")
                .imRowPadding()
                .imCard()
                .imContentBackground(.frosted)
                .padding(24)
                .background(over)
                .imTokens { $0.surfaceFill = fill }
                .environment(\._accessibilityReduceTransparency, reduceTransparency),
            at: CGPoint(x: 28, y: 56),
            scheme: scheme
        )
    }

    /// Lays out what `make` builds around a probe and returns the look the
    /// probe read.
    private func look<V: View>(_ make: (LookProbe) -> V) -> IMSurfaceLook? {
        let probe = LookProbe()
        performLayout(of: make(probe), width: 402)
        return probe.look
    }

    /// The red, green and blue of the pixel 4 pt inside the leading edge of
    /// the header row of `content`, laid out 402 pt wide on 24 pt of page, at
    /// 2x in light mode.
    private func headerPixel<V: View>(@ViewBuilder _ content: () -> V) throws -> [Int] {
        let renderer = ImageRenderer(
            content: content()
                .padding(24)
                .background(IMTheme.Surface.page)
                .environment(\.colorScheme, .light)
        )
        renderer.proposedSize = ProposedViewSize(width: 402, height: nil)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.cgImage, "nothing rendered")
        let context = try XCTUnwrap(CGContext(
            data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        // 24 pt of page, then 4 pt into the card; the header row is 64 pt
        // tall, so its middle is 32 pt below the card's top.
        let x = (24 + 4) * 2, y = (24 + 32) * 2
        context.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
        let pixel = try XCTUnwrap(context.data?.assumingMemoryBound(to: UInt8.self))
        return [Int(pixel[0]), Int(pixel[1]), Int(pixel[2])]
    }

    private func size<V: View>(@ViewBuilder _ content: () -> V) -> CGSize? {
        let recorder = GeometryRecorder()
        performLayout(of: content().recordSize(into: recorder), width: 402)
        return recorder.size
    }

    /// `content` in a solid card on the page, rendered in `scheme`, as raw
    /// pixels.
    private func pixels<V: View>(
        _ scheme: ColorScheme,
        @ViewBuilder _ content: () -> V
    ) throws -> (size: CGSize, bytes: Data) {
        let renderer = ImageRenderer(
            content: content()
                .imCard(padding: Self.inset)
                .padding(24)
                .background(IMTheme.Surface.page)
                .environment(\.colorScheme, scheme)
        )
        renderer.proposedSize = ProposedViewSize(width: 402, height: nil)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.cgImage, "nothing rendered")
        let bytes = try XCTUnwrap(image.dataProvider?.data as Data?, "no pixel data")
        return (CGSize(width: image.width, height: image.height), bytes)
    }
}

/// Records whether a view sits on a solid `Surface.primary` surface.
@MainActor
private final class SurfaceProbe {
    var onPrimarySurface: Bool?
}

private struct SurfaceProbeView: View {
    let probe: SurfaceProbe
    @Environment(\.imOnPrimarySurface) private var onPrimarySurface

    var body: some View {
        let _ = probe.onPrimarySurface = onPrimarySurface
        Text("Strict mode")
    }
}
