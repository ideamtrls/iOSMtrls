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

    private func card(_ id: String, _ lap: Int) -> Pass.Card {
        Pass.Card(id: id, lap: lap)
    }

    /// A deck deeper than the window keeps the identity of every card that
    /// stays drawn; the card coming in takes the next lap. Stepping forward
    /// the old top leaves the window and flies off to the left; stepping
    /// back it stays drawn behind the card coming in.
    func testADeepDeckKeepsTheCardsThatStay() {
        let forward = Pass(from: ["a", "b", "c"], to: ["b", "c", "d"], step: .forward, laps: ["a": 0, "b": 1, "c": 2], nextLap: 3)
        XCTAssertEqual(forward.cards, [card("b", 1), card("c", 2), card("d", 3)])
        XCTAssertEqual(forward.leaving, card("a", 0))
        XCTAssertEqual(forward.leavesToward, .left)
        XCTAssertEqual(forward.laps, ["b": 1, "c": 2, "d": 3])
        XCTAssertEqual(forward.nextLap, 4)

        let back = Pass(from: ["b", "c", "d"], to: ["a", "b", "c"], step: .back, laps: forward.laps, nextLap: forward.nextLap)
        XCTAssertEqual(back.cards, [card("a", 4), card("b", 1), card("c", 2)])
        XCTAssertNil(back.leaving)
    }

    /// The first window a bound stack draws takes a lap per card; event mode
    /// passes its window as both old and new, so it never steps and every
    /// card stays on lap 0.
    func testTheFirstWindowAndEventModeKeys() {
        let first = Pass(from: [], to: ["a", "b", "c"], step: nil, laps: [:], nextLap: 0)
        XCTAssertEqual(first.cards, [card("a", 0), card("b", 1), card("c", 2)])
        XCTAssertNil(first.leaving)
        XCTAssertEqual(first.nextLap, 3)

        let event = Pass(from: ["b", "c", "d"], to: ["b", "c", "d"], step: nil, laps: [:], nextLap: 0)
        XCTAssertEqual(event.cards, [card("b", 0), card("c", 0), card("d", 0)])
        XCTAssertNil(event.leaving)
    }

    /// A card that left the window and comes back — while its old view is
    /// still flying off, while SwiftUI is still fading that view out, or
    /// long after — always takes a new lap, so it never inherits that view's
    /// state (an exit pose that would hold it off-screen).
    func testACardComingBackNeverReusesItsOldIdentity() {
        let next = Pass(from: ["b", "c", "d"], to: ["c", "d", "e"], step: .forward, laps: ["b": 1, "c": 2, "d": 3], nextLap: 4)
        XCTAssertEqual(next.leaving, card("b", 1))
        let previous = Pass(from: ["c", "d", "e"], to: ["b", "c", "d"], step: .back, laps: next.laps, nextLap: next.nextLap)
        XCTAssertEqual(previous.cards, [card("b", 5), card("c", 2), card("d", 3)])

        // One deep: the old top leaves to the right, and comes back fresh.
        let oneBack = Pass(from: ["b"], to: ["a"], step: .back, laps: ["b": 7], nextLap: 8)
        XCTAssertEqual(oneBack.leaving, card("b", 7))
        let oneNext = Pass(from: ["a"], to: ["b"], step: .forward, laps: oneBack.laps, nextLap: oneBack.nextLap)
        XCTAssertEqual(oneNext.cards, [card("b", 9)])
        XCTAssertEqual(oneNext.leaving, card("a", 8))
    }

    /// A three-card wrapping deck at the default depth of 3: stepping
    /// forward, the old top goes round to the back on a new lap, so its old
    /// instance leaves and flies off to the left while a new one fades in
    /// behind. Stepping back, the card coming round from the back to the top
    /// starts a new lap too, so it comes in fresh, from the left, and nothing
    /// leaves the top.
    func testAWrappingCardGoingRoundTakesAFreshIdentity() {
        let forward = Pass(from: ["a", "b", "c"], to: ["b", "c", "a"], step: .forward, laps: ["a": 0, "b": 1, "c": 2], nextLap: 3)
        XCTAssertEqual(forward.cards, [card("b", 1), card("c", 2), card("a", 3)])
        XCTAssertEqual(forward.leaving, card("a", 0))
        XCTAssertEqual(forward.leavesToward, .left)

        let back = Pass(from: ["b", "c", "a"], to: ["a", "b", "c"], step: .back, laps: forward.laps, nextLap: forward.nextLap)
        XCTAssertEqual(back.cards, [card("a", 4), card("b", 1), card("c", 2)])
        XCTAssertNil(back.leaving)
        XCTAssertEqual(back.laps, ["a": 4, "b": 1, "c": 2])
    }

    /// A two-card wrapping deck reads both ways; whichever way it steps,
    /// the card that goes round takes a fresh identity.
    func testATwoCardWrappingDeckGoesRoundBothWays() {
        let forward = Pass(from: ["a", "b"], to: ["b", "a"], step: .forward, laps: ["a": 0, "b": 1], nextLap: 2)
        XCTAssertEqual(forward.cards, [card("b", 1), card("a", 2)])
        XCTAssertEqual(forward.leaving, card("a", 0))
        let back = Pass(from: ["a", "b"], to: ["b", "a"], step: .back, laps: ["a": 0, "b": 1], nextLap: 2)
        XCTAssertEqual(back.cards, [card("b", 2), card("a", 0)])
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

        let back = Pass(from: ["b"], to: ["a"], step: .back, laps: ["b": 3], nextLap: 4)
        XCTAssertEqual(back.cards, [card("a", 4)])
        XCTAssertEqual(back.leaving, card("b", 3))
        XCTAssertEqual(back.leavesToward, .right)
        XCTAssertEqual(back.laps, ["a": 4])

        let forward = Pass(from: ["b"], to: ["c"], step: .forward, laps: ["b": 3], nextLap: 4)
        XCTAssertEqual(forward.cards, [card("c", 4)])
        XCTAssertEqual(forward.leaving, card("b", 3))
        XCTAssertEqual(forward.leavesToward, .left)
    }

    /// A render that didn't step changes no identity and lets nothing leave;
    /// a jump that drops the top sends it off to the left.
    func testAJumpAndAStill() {
        let jump = Pass(from: ["a", "b", "c"], to: ["d", "e", "f"], step: .other, laps: ["a": 5, "b": 6, "c": 7], nextLap: 8)
        XCTAssertEqual(jump.cards, [card("d", 8), card("e", 9), card("f", 10)])
        XCTAssertEqual(jump.leaving, card("a", 5))
        XCTAssertEqual(jump.leavesToward, .left)
        XCTAssertEqual(jump.laps, ["d": 8, "e": 9, "f": 10])

        let still = Pass(from: ["b", "c", "a"], to: ["b", "c", "a"], step: nil, laps: ["a": 3, "b": 1, "c": 2], nextLap: 4)
        XCTAssertEqual(still.cards, [card("b", 1), card("c", 2), card("a", 3)])
        XCTAssertNil(still.leaving)
        XCTAssertEqual(still.nextLap, 4)
    }

    /// Walks bound stacks of eight deck shapes — two to five cards, one to
    /// three deep, wrapping or not — through a long, fixed run of steps — Next, Previous, jumps, back and forth —
    /// with the stack's own bookkeeping, and checks the identity rule on
    /// every render: no identity is drawn twice, so a card that comes back
    /// never meets a view of its own that is still on its way out. A card
    /// that stays drawn keeps its identity unless it goes round.
    func testNoIdentityIsEverDrawnTwice() {
        let shapes: [(count: Int, depth: Int, wraps: Bool)] = [
            (3, 3, true), (3, 3, false), (2, 3, true), (4, 3, true), (5, 3, false), (5, 1, false), (3, 1, true), (5, 2, true),
        ]
        for shape in shapes {
            var book = Book(count: shape.count, depth: shape.depth, wraps: shape.wraps)
            var index = 0
            var seed: UInt64 = 0x9E37_79B9_7F4A_7C15
            _ = book.draw(index: index)
            for _ in 0..<300 {
                seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                // A step back is the stack's own right swipe, which prefers
                // reading a two-card wrapping deck as a step back.
                var swipedBack = false
                switch seed >> 61 {
                case 0, 1, 2:
                    index = IMCardStackWindow.next(after: index, count: shape.count, wraps: shape.wraps) ?? index
                case 3, 4, 5:
                    index = IMCardStackWindow.previous(before: index, count: shape.count, wraps: shape.wraps) ?? index
                    swipedBack = true
                default:
                    index = Int((seed >> 32) % UInt64(shape.count))
                }
                XCTAssertTrue(book.draw(index: index, preferBack: swipedBack), "shape \(shape) at index \(index)")
            }
        }
    }
}

/// The bound stack's identity bookkeeping, replayed outside the view: the
/// window read at least two deep, the step against the settled window, the
/// pass over the drawn prefix, and the laps and counter it commits.
private struct Book {
    let count: Int
    let depth: Int
    let wraps: Bool
    private var settled: [String] = []
    private var laps: [String: Int] = [:]
    private var nextLap = 0
    private var drawn: [IMCardStackPass<String>.Card] = []
    private var retired: Set<IMCardStackPass<String>.Card> = []

    init(count: Int, depth: Int, wraps: Bool) {
        self.count = count
        self.depth = depth
        self.wraps = wraps
    }

    /// Draws the window at `index` and reports whether the identity rule held.
    mutating func draw(index: Int, preferBack: Bool = false) -> Bool {
        let window = IMCardStackWindow.indices(count: count, currentIndex: index, visibleDepth: max(2, depth), wraps: wraps)
            .map { "c\($0)" }
        let old = Array(settled.prefix(depth))
        let new = Array(window.prefix(depth))
        let step: IMCardStackStep? = settled.isEmpty || old == new
            ? nil
            : IMCardStackStep.between(settled, window, preferBack: preferBack)
        let pass = IMCardStackPass(from: old, to: new, step: step, laps: laps, nextLap: nextLap)

        var holds = Set(pass.cards).count == pass.cards.count && retired.isDisjoint(with: pass.cards)
        for card in drawn where new.contains(card.id) && !pass.cards.contains(card) {
            // Only a card going round may change identity while it stays.
            let wentRound = (step == .forward && card.id == old.first) || (step == .back && card.id == new.first)
            holds = holds && wentRound
        }
        retired.formUnion(drawn.filter { !pass.cards.contains($0) })
        drawn = pass.cards
        settled = window
        laps = pass.laps
        nextLap = pass.nextLap
        return holds
    }
}
