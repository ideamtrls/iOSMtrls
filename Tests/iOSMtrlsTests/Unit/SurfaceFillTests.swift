import SwiftUI
import XCTest
@testable import iOSMtrls

/// The frosted surface's fixed metrics, its layout and nesting matching the
/// solid surface's, and the action-grid tile height that
/// `IMActionGridButton` draws at and callers place around.
@MainActor
final class SurfaceFillTests: XCTestCase {
    func testActionGridTileHeightIsSeventySix() {
        XCTAssertEqual(IMTheme.ActionGrid.tileHeight, 76)
    }

    func testFrostedBlurRadiusIsTwentyFour() {
        XCTAssertEqual(IMTheme.Frosted.blurRadius, 24)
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

    /// Frosted is a fill, not a layout: a frosted card and a frosted button
    /// are the size of their solid forms.
    func testFrostedKeepsTheSolidSize() {
        let solidCard = size { Text("Project Atlas").imRowPadding().imCard() }
        let frostedCard = size { Text("Project Atlas").imRowPadding().imCard(fill: .frosted) }
        let solidButton = size { Button("Play") {}.buttonStyle(.imPrimary) }
        let frostedButton = size { Button("Play") {}.buttonStyle(.imPrimary(fill: .frosted)) }

        XCTAssertNotNil(solidCard, "the card was never laid out")
        XCTAssertNotNil(solidButton, "the button was never laid out")
        XCTAssertEqual(frostedCard, solidCard)
        XCTAssertEqual(frostedButton, solidButton)
    }

    /// A frosted card nested in a card demotes like any nested card: it draws
    /// nothing — no blur, fill, edge, shadow or padding — so the outer card
    /// renders exactly as it does around the bare content. Light mode would
    /// show a stray shadow, dark mode a stray edge.
    func testNestedFrostedCardDrawsNothing() throws {
        for scheme in [ColorScheme.light, .dark] {
            let bare = try pixels(scheme) { Text("Project Atlas").imRowPadding() }
            let nested = try pixels(scheme) {
                Text("Project Atlas").imRowPadding().imCard(padding: Self.inset, fill: .frosted)
            }
            XCTAssertEqual(nested.size, bare.size, "\(scheme)")
            XCTAssertTrue(nested.bytes == bare.bytes, "the nested frosted card drew something in \(scheme) mode")
        }
    }

    /// The card disclosure takes the fill it's given: frosted, it draws the
    /// frosted card, so its content sits on glass and the card is
    /// translucent where the solid card is opaque white. (`ImageRenderer`
    /// draws the UIKit blur under the glass as a placeholder, so only the
    /// difference from solid is pinned, not the glass's colour.)
    func testFrostedDisclosureDrawsFrosted() throws {
        let solidSurface = SurfaceProbe()
        let frostedSurface = SurfaceProbe()
        let solid = try headerPixel { disclosure(.solid, probe: solidSurface) }
        let frosted = try headerPixel { disclosure(.frosted, probe: frostedSurface) }

        XCTAssertEqual(solidSurface.onPrimarySurface, true, "the solid disclosure's content isn't on a solid card")
        XCTAssertEqual(frostedSurface.onPrimarySurface, false, "the frosted disclosure's content isn't on glass")
        XCTAssertEqual(solid, [255, 255, 255], "the solid card isn't opaque white")
        XCTAssertNotEqual(frosted, solid, "the frosted disclosure drew the solid card")
    }

    private static let inset = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

    /// An expanded card disclosure in `fill`, its content recording the
    /// surface it sits on.
    private func disclosure(_ fill: IMSurfaceFill, probe: SurfaceProbe) -> some View {
        DisclosureGroup("Advanced", isExpanded: .constant(true)) {
            SurfaceProbeView(probe: probe)
        }
        .disclosureGroupStyle(.imCard(fill: fill))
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
