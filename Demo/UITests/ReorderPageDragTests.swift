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

        // The Loaded demo's last card holds every episode; its last four
        // titles show nowhere else on the page.
        let dragged = app.staticTexts["Tokens all the way down"]
        let next = app.staticTexts["The quorum that wasn’t"]
        let target = app.staticTexts["Evals before vibes"]
        let last = app.staticTexts["Retries, with feeling"]
        XCTAssertTrue(last.waitForExistence(timeout: 10))

        // Bring the card's end on screen with drags that come to rest before
        // lifting, so the page stops where the finger does.
        let origin = app.coordinate(withNormalizedOffset: .zero)
        var drags = 0
        while last.frame.maxY > app.frame.maxY - 120, drags < 8 {
            let start = origin.withOffset(CGVector(dx: 40, dy: app.frame.height * 0.75))
            let end = origin.withOffset(CGVector(dx: 40, dy: app.frame.height * 0.75 - 300))
            start.press(forDuration: 0.1, thenDragTo: end, withVelocity: 200, thenHoldForDuration: 0.5)
            drags += 1
        }
        XCTAssertLessThan(last.frame.maxY, app.frame.maxY)
        XCTAssertLessThan(dragged.frame.minY, next.frame.minY)

        // The grip sits 43 pt in from the screen's trailing edge (the
        // gutter, then the row's inset to the glyph's center).
        let gripX = app.frame.maxX - 43
        let start = origin.withOffset(CGVector(dx: gripX, dy: dragged.frame.maxY))
        let end = origin.withOffset(CGVector(dx: gripX, dy: target.frame.maxY))
        start.press(forDuration: 1.0, thenDragTo: end, withVelocity: 120, thenHoldForDuration: 1)

        XCTAssertGreaterThan(
            dragged.frame.minY,
            next.frame.minY,
            "the dragged row moved below the next"
        )
    }
}
