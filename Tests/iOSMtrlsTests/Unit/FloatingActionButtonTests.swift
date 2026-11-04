import SwiftUI
import XCTest
@testable import iOSMtrls

/// The floating action button's lift under Reduce Motion. A rendered view's
/// `.animation` can't be read back, so these pin the animation the button hands
/// to it: a settle spring normally, and none (an instant change) under Reduce
/// Motion. They don't prove the body uses it; that is checked by reading.
@MainActor
final class FloatingActionButtonTests: XCTestCase {
    func testLiftAnimatesByDefault() {
        XCTAssertNotNil(IMFloatingActionButton.liftAnimation(IMTokens.standard.motion, reduceMotion: false))
    }

    func testLiftIsInstantUnderReduceMotion() {
        XCTAssertNil(IMFloatingActionButton.liftAnimation(IMTokens.standard.motion, reduceMotion: true))
    }
}
