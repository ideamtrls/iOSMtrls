import XCTest

/// The reorderable row list's page form (scrolling off), on the catalog's
/// Reorderable Row List page: a press on a row's grip lifts it, and moving
/// the drag down the rows moves it into their places as it goes.
@MainActor
final class ReorderPageDragTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testGripDragMovesTheRowDown() {
        let app = XCUIApplication()
        app.launchArguments = ["-catalogEntry", "reorderableRowList"]
        app.launch()
        let summary = app.staticTexts["Drag-to-reorder list of flat rows"]
        XCTAssertTrue(summary.waitForExistence(timeout: 10))
        // Bring the whole card on screen.
        let origin = app.coordinate(withNormalizedOffset: .zero)
        let lift = origin.withOffset(CGVector(dx: 40, dy: summary.frame.midY + 300))
        lift.press(forDuration: 0.1, thenDragTo: origin.withOffset(CGVector(dx: 40, dy: summary.frame.midY)), withVelocity: 200, thenHoldForDuration: 0.5)

        // The Loaded demo's rows sit below the Preview's, which repeat the
        // first three titles; the lowest "Latent Notes" is its third row's.
        let first = lastText(in: app, "Reasoning about reasoning")
        let last = lastText(in: app, "Shipping on a Friday")
        let third = lastText(in: app, "Latent Notes")
        XCTAssertTrue(last.waitForExistence(timeout: 10))
        XCTAssertLessThan(first.frame.minY, last.frame.minY)

        // The grip sits 43 pt in from the screen's trailing edge (the
        // gutter, then the row's inset to the glyph's center).
        let gripX = app.frame.maxX - 43
        let start = origin.withOffset(CGVector(dx: gripX, dy: first.frame.maxY))
        let end = origin.withOffset(CGVector(dx: gripX, dy: third.frame.maxY))
        start.press(forDuration: 1.0, thenDragTo: end, withVelocity: 120, thenHoldForDuration: 1)

        XCTAssertGreaterThan(
            lastText(in: app, "Reasoning about reasoning").frame.minY,
            lastText(in: app, "Cache-warm policies").frame.minY,
            "the dragged row moved below the next"
        )
    }

    /// The lowest of the texts reading `label` on screen.
    private func lastText(in app: XCUIApplication, _ label: String) -> XCUIElement {
        let matches = app.staticTexts.matching(NSPredicate(format: "label == %@", label)).allElementsBoundByIndex
        return matches.max { $0.frame.minY < $1.frame.minY } ?? app.staticTexts[label]
    }
}
