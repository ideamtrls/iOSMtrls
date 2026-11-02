import XCTest
@testable import iOSMtrls

/// The card stack's release rule: the predicted end picks the side, and a
/// release commits only past a threshold on that side. Cards are 370 pt
/// wide (the catalog's), so a release commits past 92.5 pt of travel or
/// 222 pt predicted.
final class CardStackCommitTests: XCTestCase {
    func testAPlainLeftFlingGoesLeft() {
        XCTAssertEqual(side(dx: -120, velocity: -400), .left)
        XCTAssertEqual(side(dx: -100, velocity: 0), .left, "dragged past the distance and let go")
    }

    func testAPlainRightFlingGoesRight() {
        XCTAssertEqual(side(dx: 120, velocity: 400), .right)
        XCTAssertEqual(side(dx: 100, velocity: 0), .right, "dragged past the distance and let go")
    }

    /// Dragged to +100, then let go easing back at −300 pt/s: predicted
    /// about −50. The travel cleared the right side's distance, but the
    /// side is left, where the release cleared nothing.
    func testAReversalShortOfItsNewSideSnapsBack() {
        XCTAssertNil(side(dx: 100, velocity: -300))
        XCTAssertNil(side(dx: 0, velocity: 0), "a cancelled pan")
    }

    /// Dragged to +100, then thrown back hard: predicted about −600, past
    /// the left side's 222.
    func testAReversalPastItsNewSideCommits() {
        XCTAssertEqual(side(dx: 100, velocity: -1400), .left)
    }

    /// The pan can begin late in a quick flick, so the release has next to
    /// no travel and only its velocity says which way it went.
    func testALateBegunFlickGoesWithItsVelocity() {
        XCTAssertEqual(side(dx: 0, velocity: -738), .left)
        XCTAssertEqual(side(dx: 0, velocity: 738), .right)
    }

    /// The side a release at `dx` and `velocity` commits to on a 370 pt
    /// card, predicted the way the pan predicts it.
    private func side(dx: CGFloat, velocity: CGFloat) -> IMCardStackSwipeDirection? {
        IMCardStackCommit.side(
            dx: dx,
            predictedDX: dx + IMHorizontalPanGesture.projectedDistance(velocity: velocity),
            width: 370
        )
    }
}
