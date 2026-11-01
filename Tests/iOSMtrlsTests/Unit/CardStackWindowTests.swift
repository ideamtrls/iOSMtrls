import XCTest
@testable import iOSMtrls

/// The bound card stack's index math: which cards draw, where a step goes,
/// and how a change between two windows reads.
final class CardStackWindowTests: XCTestCase {
    func testWindowStartsAtTheIndex() {
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 1, visibleDepth: 3, wraps: false), [1, 2, 3])
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 3, visibleDepth: 3, wraps: false), [3])
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 9, visibleDepth: 3, wraps: false), [3])
        XCTAssertEqual(IMCardStackWindow.indices(count: 0, currentIndex: 0, visibleDepth: 3, wraps: true), [])
    }

    func testWrappingWindowNeverRepeatsACard() {
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 3, visibleDepth: 3, wraps: true), [3, 0, 1])
        XCTAssertEqual(IMCardStackWindow.indices(count: 2, currentIndex: 1, visibleDepth: 3, wraps: true), [1, 0])
        XCTAssertEqual(IMCardStackWindow.indices(count: 1, currentIndex: 0, visibleDepth: 3, wraps: true), [0])
    }

    func testStepsStopAtTheEndsUnlessWrapping() {
        XCTAssertNil(IMCardStackWindow.next(after: 3, count: 4, wraps: false))
        XCTAssertEqual(IMCardStackWindow.next(after: 3, count: 4, wraps: true), 0)
        XCTAssertNil(IMCardStackWindow.next(after: 0, count: 1, wraps: true))
        XCTAssertNil(IMCardStackWindow.previous(before: 0, count: 4, wraps: false))
        XCTAssertEqual(IMCardStackWindow.previous(before: 0, count: 4, wraps: true), 3)
    }

    func testStepReadsTheWindows() {
        XCTAssertEqual(IMCardStackStep.between(["a", "b", "c"], ["b", "c", "d"], preferBack: false), .forward)
        XCTAssertEqual(IMCardStackStep.between(["b", "c", "d"], ["a", "b", "c"], preferBack: false), .back)
        XCTAssertEqual(IMCardStackStep.between(["c", "d"], ["d"], preferBack: false), .forward)
        XCTAssertEqual(IMCardStackStep.between(["d"], ["c", "d"], preferBack: false), .back)
        XCTAssertEqual(IMCardStackStep.between(["a", "b", "c"], ["a", "c", "b"], preferBack: false), .other)
        XCTAssertEqual(IMCardStackStep.between(["a", "b"], ["b", "a"], preferBack: true), .back)
        XCTAssertEqual(IMCardStackStep.between(["a", "b"], ["b", "a"], preferBack: false), .forward)
    }

    // MARK: - Identities

    private typealias Pass = IMCardStackPass<String>

    private func card(_ id: String, _ lap: Int = 0) -> Pass.Card {
        Pass.Card(id: id, lap: lap)
    }

    /// A deck deeper than the window keeps every card's identity. Stepping
    /// forward, the old top leaves the window and flies off to the left;
    /// stepping back, it stays drawn behind the card coming in.
    func testADeepDeckKeepsEveryIdentity() {
        let forward = Pass(from: ["a", "b", "c"], to: ["b", "c", "d"], step: .forward, laps: [:])
        XCTAssertEqual(forward.cards, [card("b"), card("c"), card("d")])
        XCTAssertEqual(forward.leaving, card("a"))
        XCTAssertEqual(forward.leavesToward, .left)
        XCTAssertEqual(forward.laps, [:])

        let back = Pass(from: ["b", "c", "d"], to: ["a", "b", "c"], step: .back, laps: [:])
        XCTAssertEqual(back.cards, [card("a"), card("b"), card("c")])
        XCTAssertNil(back.leaving)
    }

    /// A three-card wrapping deck at the default depth of 3: stepping
    /// forward, the old top goes round to the back on a new lap, so its old
    /// instance leaves and flies off to the left while a new one fades in
    /// behind. Stepping back, the card coming round from the back to the top
    /// starts a new lap too, so it comes in fresh, from the left, and nothing
    /// leaves the top.
    func testAWrappingCardGoingRoundTakesAFreshIdentity() {
        let forward = Pass(from: ["a", "b", "c"], to: ["b", "c", "a"], step: .forward, laps: [:])
        XCTAssertEqual(forward.cards, [card("b"), card("c"), card("a", 1)])
        XCTAssertEqual(forward.leaving, card("a"))
        XCTAssertEqual(forward.leavesToward, .left)
        XCTAssertEqual(forward.laps, ["a": 1])

        let again = Pass(from: ["b", "c", "a"], to: ["c", "a", "b"], step: .forward, laps: forward.laps)
        XCTAssertEqual(again.cards, [card("c"), card("a", 1), card("b", 1)])
        XCTAssertEqual(again.leaving, card("b"))

        let back = Pass(from: ["c", "a", "b"], to: ["b", "c", "a"], step: .back, laps: again.laps)
        XCTAssertEqual(back.cards, [card("b", 2), card("c"), card("a", 1)])
        XCTAssertNil(back.leaving)
        XCTAssertEqual(back.laps, ["a": 1, "b": 2])
    }

    /// A two-card wrapping deck reads both ways; whichever way it steps,
    /// the card that goes round takes a fresh identity.
    func testATwoCardWrappingDeckGoesRoundBothWays() {
        let forward = Pass(from: ["a", "b"], to: ["b", "a"], step: .forward, laps: [:])
        XCTAssertEqual(forward.cards, [card("b"), card("a", 1)])
        XCTAssertEqual(forward.leaving, card("a"))
        let back = Pass(from: ["a", "b"], to: ["b", "a"], step: .back, laps: [:])
        XCTAssertEqual(back.cards, [card("b", 1), card("a")])
        XCTAssertNil(back.leaving)
    }

    /// A one-deep stack reads its step from two cards, since one card alone
    /// can't say which way it moved. Its old top always leaves: to the right
    /// on a step back, to the left on a step forward.
    func testAOneDeepStepBackLeavesToTheRight() {
        XCTAssertEqual(IMCardStackWindow.indices(count: 4, currentIndex: 1, visibleDepth: 2, wraps: false), [1, 2])
        XCTAssertEqual(IMCardStackStep.between(["b", "c"], ["a", "b"], preferBack: false), .back)
        XCTAssertEqual(IMCardStackStep.between(["b", "c"], ["c", "d"], preferBack: false), .forward)
        XCTAssertEqual(IMCardStackStep.between(["b"], ["a"], preferBack: false), .other)

        let back = Pass(from: ["b"], to: ["a"], step: .back, laps: [:])
        XCTAssertEqual(back.cards, [card("a")])
        XCTAssertEqual(back.leaving, card("b"))
        XCTAssertEqual(back.leavesToward, .right)

        let forward = Pass(from: ["b"], to: ["c"], step: .forward, laps: [:])
        XCTAssertEqual(forward.cards, [card("c")])
        XCTAssertEqual(forward.leaving, card("b"))
        XCTAssertEqual(forward.leavesToward, .left)

        // The old top leaves as the instance it was drawn as.
        let wrapped = Pass(from: ["b"], to: ["a"], step: .back, laps: ["b": 3])
        XCTAssertEqual(wrapped.leaving, card("b", 3))
        XCTAssertEqual(wrapped.laps, [:])
    }

    /// A card stepping back in while its old instance is still flying off
    /// starts a new lap, so the two never share an identity.
    func testACardComingBackWhileItLeavesTakesAFreshIdentity() {
        let back = Pass(from: ["b", "c", "d"], to: ["a", "b", "c"], step: .back, laps: [:], departing: [card("a")])
        XCTAssertEqual(back.cards, [card("a", 1), card("b"), card("c")])
        XCTAssertEqual(back.laps, ["a": 1])

        let twice = Pass(from: ["b"], to: ["a"], step: .back, laps: [:], departing: [card("a"), card("a", 1)])
        XCTAssertEqual(twice.cards, [card("a", 2)])
    }

    /// Laps are kept only for the cards still drawn, and a render that
    /// didn't step changes no identity and lets nothing leave.
    func testLapsFollowTheDrawnCards() {
        let jump = Pass(from: ["a", "b", "c"], to: ["d", "e", "f"], step: .other, laps: ["a": 2, "b": 1])
        XCTAssertEqual(jump.cards, [card("d"), card("e"), card("f")])
        XCTAssertEqual(jump.leaving, card("a", 2))
        XCTAssertEqual(jump.leavesToward, .left)
        XCTAssertEqual(jump.laps, [:])

        let still = Pass(from: ["b", "c", "a"], to: ["b", "c", "a"], step: nil, laps: ["a": 1])
        XCTAssertEqual(still.cards, [card("b"), card("c"), card("a", 1)])
        XCTAssertNil(still.leaving)
        XCTAssertEqual(still.laps, ["a": 1])
    }
}
