import SwiftUI
import XCTest
@testable import iOSMtrls

/// The floating action button's lift under Reduce Motion. A rendered view's
/// `.animation` can't be read back, so these pin the animation the button hands
/// to it: a settle spring normally, and none (an instant change) under Reduce
/// Motion. They don't prove the body uses it; that is checked by reading.
/// Also the clearance a scrolling screen leaves for the button at rest, and
/// the button following the app's surface setting.
@MainActor
final class FloatingActionButtonTests: XCTestCase {
    /// A frosted app draws the + frosted: 8 pt in from the button's leading
    /// edge, halfway down, a solid app shows the opaque white circle and a
    /// frosted one something else. (`ImageRenderer` draws the UIKit blur
    /// under the frost as a placeholder, so only the difference from solid
    /// is pinned, not the frost's colour.)
    func testAFrostedAppDrawsAFrostedButton() throws {
        XCTAssertEqual(try buttonPixel(.solid), [255, 255, 255], "the solid button isn't opaque white")
        XCTAssertNotEqual(try buttonPixel(.frosted), [255, 255, 255], "the frosted app drew the solid button")
    }

    /// The pixel 8 pt in from the leading edge of a resting, centred button,
    /// halfway down, on white in light mode, in an app whose setting is
    /// `fill`.
    private func buttonPixel(_ fill: IMSurfaceFill) throws -> [Int] {
        let width: CGFloat = 402
        let diameter = IMFloatingActionButton.diameter
        return try renderedPixel(
            of: IMFloatingActionButton(offset: .constant(.zero), accessibilityLabel: "Actions") {}
                .background(Color.white)
                .imTokens { $0.surfaceFill = fill },
            at: CGPoint(x: (width - diameter) / 2 + 8, y: diameter / 2),
            scheme: .light,
            width: width
        )
    }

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
