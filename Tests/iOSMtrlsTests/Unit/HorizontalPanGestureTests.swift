import XCTest
@testable import iOSMtrls

/// The shared horizontal pan's rules: when it may begin, so a vertical swipe
/// goes to an enclosing scroll view, and how far a release coasts.
final class HorizontalPanGestureTests: XCTestCase {
    func testPanBeginsOnlyWhenTheMoveLeansHorizontal() {
        XCTAssertTrue(IMHorizontalPanGesture.leansHorizontal(translation: CGPoint(x: 12, y: 3), velocity: CGPoint(x: 300, y: 40)))
        XCTAssertFalse(IMHorizontalPanGesture.leansHorizontal(translation: CGPoint(x: 3, y: 12), velocity: CGPoint(x: 40, y: 300)))
        XCTAssertFalse(
            IMHorizontalPanGesture.leansHorizontal(translation: CGPoint(x: 10, y: 10), velocity: CGPoint(x: 200, y: 100)),
            "a tie in travel goes to the scroll view"
        )
        XCTAssertFalse(
            IMHorizontalPanGesture.leansHorizontal(translation: CGPoint(x: 12, y: 3), velocity: CGPoint(x: 40, y: 300)),
            "a move whose velocity turns vertical goes to the scroll view"
        )
    }

    func testProjectionFollowsTheVelocity() {
        XCTAssertEqual(IMHorizontalPanGesture.projectedDistance(velocity: 0), 0)
        XCTAssertGreaterThan(IMHorizontalPanGesture.projectedDistance(velocity: 1000), 0)
        XCTAssertLessThan(IMHorizontalPanGesture.projectedDistance(velocity: -1000), 0)
    }
}
