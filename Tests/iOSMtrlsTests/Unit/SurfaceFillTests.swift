import SwiftUI
import XCTest
@testable import iOSMtrls

/// The frosted surface's fixed metrics, and the action-grid tile height that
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

        XCTAssertEqual(frostedCard, solidCard)
        XCTAssertEqual(frostedButton, solidButton)
    }

    private func size<V: View>(@ViewBuilder _ content: () -> V) -> CGSize? {
        let recorder = GeometryRecorder()
        performLayout(of: content().recordSize(into: recorder), width: 402)
        return recorder.size
    }
}
