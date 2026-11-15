import SwiftUI
import XCTest
@testable import iOSMtrls

/// The spotlight as the screen around it sees it: the picker spotlight, open
/// from any control, reports itself the way the `.imFloatingActions` hub
/// reads it, one `.imSpotlight` decides its tiles per item, so held items
/// with tiles and pickers without share it, and its card and tiles stand on
/// the backdrop layer wherever it is attached.
@MainActor
final class SpotlightTests: XCTestCase {
    func testPickerSpotlightReportsWhilePresented() {
        XCTAssertEqual(overlayReport(presented: true), true, "the hub's button would stay over the open spotlight")
        XCTAssertEqual(overlayReport(presented: false), false, "the hub's button would fade with nothing up")
    }

    func testTilesAreDecidedPerItem() throws {
        let bare = try XCTUnwrap(cardFrame(of: .picker, tiles: false))
        let picker = try XCTUnwrap(cardFrame(of: .picker, tiles: true))
        let held = try XCTUnwrap(cardFrame(of: .held, tiles: true))

        // An item with no tiles sits where the tile-less spotlight puts it,
        // with no tile row or gap under it.
        XCTAssertEqual(picker.maxY, bare.maxY, accuracy: 0.5)
        // An item with tiles sits above them.
        XCTAssertLessThanOrEqual(held.maxY, picker.maxY - IMTheme.ActionGrid.tileHeight)
    }

    /// The card and the tiles stand on the blurred screen, the backdrop
    /// layer, wherever the spotlight is attached: a field's spotlight opened
    /// from a sheet, on frost, still frosts them in a frosted app.
    func testSpotlightStandsOnTheBackdropLayer() {
        let look = LookProbe()
        performLayout(of: IMSpotlightLayout(title: "Speed") { Text("1×") } actions: { LookProbeView(probe: look) }
            .imContentBackground(.frosted).imTokens { $0.surfaceFill = .frosted }, width: 402)
        XCTAssertEqual(look.look, .frosted)   // not .tinted: it stands on the blurred screen
    }

    // MARK: Helpers

    /// What `IMOverlayActivePreferenceKey` reads above a control carrying the
    /// picker spotlight, read as the hub reads it.
    private func overlayReport(presented: Bool) -> Bool? {
        let box = ReportBox()
        let control = Color.clear
            .frame(width: 44, height: 44)
            .imPickerSpotlight(isPresented: .constant(presented), title: "Playback speed") {
                IMPickerOptions(selection: .constant(1), options: [1, 2]) { "\($0)×" }
            }
            .overlayPreferenceValue(IMOverlayActivePreferenceKey.self) { isActive in
                let _ = box.value = isActive
                Color.clear
            }
        performLayout(of: control, width: 100)
        return box.value
    }

    private enum Focus { case held, picker }

    /// The card's frame on an iPhone 17 Pro–sized screen, in one spotlight whose
    /// tiles only the held item has (`tiles`), or in the tile-less form.
    private func cardFrame(of focus: Focus, tiles: Bool) -> CGRect? {
        let recorder = GeometryRecorder()
        let space = NamedCoordinateSpace.named("screen")
        let screen = Color.clear.frame(width: 402, height: 874)
        let card = Text("In focus")
            .padding()
            .recordFrame(into: recorder, id: 0, in: space)
        let view: AnyView = if tiles {
            AnyView(screen.imSpotlight(item: .constant(Optional(focus))) { _ in card } actions: { item in
                if item == .held {
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share") {},
                        IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {}
                    )
                }
            })
        } else {
            AnyView(screen.imSpotlight(item: .constant(Optional(focus))) { _ in card })
        }
        performLayout(of: view.coordinateSpace(space), width: 402)
        return recorder.frames[0]
    }
}

/// The last value the preference reader saw.
@MainActor
private final class ReportBox {
    var value: Bool?
}
