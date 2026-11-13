import XCTest

/// The system's swipe back under the panel chromes, which hide the
/// navigation bar: on the catalog's Panel page (`.imPanel(item:)` and an
/// `.imArtPanelChrome` destination, pushed on the catalog's own stack) and in
/// the Social scene (`.imPanelChrome` panels over a stack root that hides its
/// bar). Each swipe starts at the leading screen edge, the way a finger
/// does.
@MainActor
final class PanelSwipeBackTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    // MARK: Panel page

    func testEdgeSwipePopsPanel() {
        let app = launch("-catalogEntry", "panel")
        // Each project's panel, pushed and swiped away in turn.
        let projects = [
            ("Atlas", "Draft the launch plan"),
            ("Beacon", "Sketch the onboarding"),
            ("Cinder", "Send the final invoice"),
        ]
        for (project, firstTask) in projects {
            let row = button(in: app, labelStartingWith: project)
            XCTAssertTrue(row.waitForExistence(timeout: 10), "\(project) row")
            row.tap()
            let task = app.staticTexts[firstTask]
            XCTAssertTrue(task.waitForExistence(timeout: 5), "\(project) panel pushed")

            swipeFromLeadingEdge(in: app)

            XCTAssertTrue(task.waitForNonExistence(timeout: 5), "\(project) panel popped by the swipe")
            XCTAssertTrue(row.waitForHittable(timeout: 5), "back on the Panel page")
        }
    }

    func testBackChipPopsPanel() {
        let app = launch("-catalogEntry", "panel")
        let row = button(in: app, labelStartingWith: "Atlas")
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        row.tap()
        let task = app.staticTexts["Draft the launch plan"]
        XCTAssertTrue(task.waitForExistence(timeout: 5))

        app.buttons["Back"].tap()

        XCTAssertTrue(task.waitForNonExistence(timeout: 5))
        XCTAssertTrue(row.waitForHittable(timeout: 5))
    }

    func testEdgeSwipePopsArtPanel() {
        let app = launch("-catalogEntry", "panel")
        let row = button(in: app, labelStartingWith: "Cobalt")
        XCTAssertTrue(row.waitForExistence(timeout: 10))
        row.tap()
        let track = app.staticTexts["Low Tide, 4:12"]
        XCTAssertTrue(track.waitForExistence(timeout: 5), "album pushed")

        swipeFromLeadingEdge(in: app)

        XCTAssertTrue(track.waitForNonExistence(timeout: 5), "album popped by the swipe")
        XCTAssertTrue(row.waitForHittable(timeout: 5))
    }

    // MARK: Social scene

    /// At the stack's root there is nothing to pop: the swipe does nothing,
    /// and the scene still answers touches afterwards.
    func testEdgeSwipeAtStackRootDoesNothing() {
        let app = launch("-catalogEntry", "socialScene")
        let bell = app.buttons["Alerts"]
        XCTAssertTrue(bell.waitForHittable(timeout: 10), "Social feed")
        // Push and leave a panel first, so the root has been the top again.
        bell.tap()
        XCTAssertTrue(app.buttons["Back"].waitForExistence(timeout: 5), "Alerts panel pushed")
        app.buttons["Back"].tap()
        XCTAssertTrue(bell.waitForHittable(timeout: 5), "Alerts panel popped")

        swipeFromLeadingEdge(in: app)
        swipeFromLeadingEdge(in: app)

        XCTAssertTrue(bell.waitForHittable(timeout: 5), "still on the feed")
        XCTAssertFalse(app.buttons["Back"].exists)
        bell.tap()
        XCTAssertTrue(app.buttons["Back"].waitForExistence(timeout: 5), "the feed still pushes")
    }

    /// Three panels deep, each swipe pops exactly one.
    func testEdgeSwipePopsNestedPanels() {
        let app = launch("-catalogEntry", "socialScene")
        let bell = app.buttons["Alerts"]
        XCTAssertTrue(bell.waitForHittable(timeout: 10), "Social feed")

        // Feed → a profile → one of its posts → that post's author.
        let avatar = button(in: app, labelEndingWith: " profile")
        XCTAssertTrue(avatar.waitForHittable(timeout: 10))
        avatar.tap()
        let follow = app.buttons.matching(NSPredicate(format: "label IN %@", ["Follow", "Following"])).firstMatch
        XCTAssertTrue(follow.waitForHittable(timeout: 5), "profile pushed")

        // A post row reads its text, then its age and topic ("…, 15m · Languages").
        let post = app.buttons.matching(NSPredicate(format: "label MATCHES %@", ".*, [0-9]+[smhdw] · .*")).firstMatch
        XCTAssertTrue(post.waitForHittable(timeout: 5), "a post on the profile")
        post.tap()
        let postTitle = app.staticTexts["Post"]
        XCTAssertTrue(postTitle.waitForExistence(timeout: 5), "post pushed")
        XCTAssertFalse(follow.exists)

        button(in: app, labelEndingWith: " profile").tap()
        XCTAssertTrue(follow.waitForHittable(timeout: 5), "author's profile pushed")
        XCTAssertFalse(postTitle.exists)

        swipeFromLeadingEdge(in: app)
        XCTAssertTrue(postTitle.waitForExistence(timeout: 5), "popped to the post")
        XCTAssertFalse(follow.exists)

        swipeFromLeadingEdge(in: app)
        XCTAssertTrue(follow.waitForHittable(timeout: 5), "popped to the first profile")
        XCTAssertFalse(postTitle.exists)

        swipeFromLeadingEdge(in: app)
        XCTAssertTrue(bell.waitForHittable(timeout: 5), "popped to the feed")
        XCTAssertFalse(app.buttons["Back"].exists)
    }

    // MARK: Helpers

    private func launch(_ arguments: String...) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        return app
    }

    /// A drag from 2 pt inside the leading screen edge to 90 % across, at
    /// mid height.
    private func swipeFromLeadingEdge(in app: XCUIApplication) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5)).withOffset(CGVector(dx: 2, dy: 0))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .default, thenHoldForDuration: 0.05)
    }

    private func button(in app: XCUIApplication, labelStartingWith prefix: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix)).firstMatch
    }

    private func button(in app: XCUIApplication, labelEndingWith suffix: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", suffix)).firstMatch
    }
}

private extension XCUIElement {
    /// Waits until the element exists and takes taps.
    func waitForHittable(timeout: TimeInterval) -> Bool {
        let hittable = NSPredicate(format: "exists == true AND hittable == true")
        let expectation = XCTNSPredicateExpectation(predicate: hittable, object: self)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }
}
