import SwiftUI
import XCTest
@testable import iOSMtrls

/// The floating action button's lift under Reduce Motion. A rendered view's
/// `.animation` can't be read back, so these pin the animation the button hands
/// to it: a settle spring normally, and none (an instant change) under Reduce
/// Motion. They don't prove the body uses it; that is checked by reading.
/// Also the clearance a scrolling screen leaves for the button at rest.
@MainActor
final class FloatingActionButtonTests: XCTestCase {
    func testLiftAnimatesByDefault() {
        XCTAssertNotNil(IMFloatingActionButton.liftAnimation(IMTokens.standard.motion, reduceMotion: false))
    }

    func testLiftIsInstantUnderReduceMotion() {
        XCTAssertNil(IMFloatingActionButton.liftAnimation(IMTokens.standard.motion, reduceMotion: true))
    }

    /// The clearance goes into the bottom safe area: the button's diameter
    /// and `spacing.xl`, plus the hub's `bottomInset` inside a hub.
    func testClearanceClearsTheButtonAtRest() {
        let alone = bottomSafeArea { $0.imFloatingActionsClearance() }
        XCTAssertEqual(alone, IMFloatingActionButton.diameter + IMTheme.Spacing.xl)

        let lifted = bottomSafeArea {
            $0.imFloatingActionsClearance()
                .imFloatingActions(isPresented: .constant(false), offset: .constant(.zero), bottomInset: 40) {
                    EmptyView()
                }
        }
        XCTAssertEqual(lifted, IMFloatingActionButton.diameter + IMTheme.Spacing.xl + 40)

        let wider = bottomSafeArea { $0.imFloatingActionsClearance().imTokens { $0.spacing.xl = 30 } }
        XCTAssertEqual(wider, IMFloatingActionButton.diameter + 30)
    }

    /// The bottom safe area a view inside `wrap` sees, laid out hostless
    /// (where the safe area starts at zero).
    private func bottomSafeArea<V: View>(_ wrap: (AnyView) -> V) -> CGFloat? {
        let recorder = GeometryRecorder()
        let probe = AnyView(GeometryReader { proxy in
            let _ = recorder.record(size: CGSize(width: 0, height: proxy.safeAreaInsets.bottom))
            Color.clear
        })
        performLayout(of: wrap(probe).frame(width: 300, height: 600), width: 300)
        return recorder.size?.height
    }
}
