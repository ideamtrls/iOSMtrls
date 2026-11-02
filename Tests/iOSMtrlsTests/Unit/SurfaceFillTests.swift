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

    private static let inset = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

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
