import SwiftUI
import XCTest
@testable import iOSMtrls

/// Call-shape pin for `.imBanner(item:onTap:)`: the one-argument form still
/// resolves through the defaulted `onTap`, and a trailing closure fills it.
/// And the scrim behind the banner under Reduce Transparency.
@MainActor
final class BannerTests: XCTestCase {
    private static let width: CGFloat = 300
    func testBannerWithoutTapActionResolves() {
        let view = Text("").imBanner(item: .constant(nil))
        XCTAssertNotNil(view)
    }

    func testBannerTrailingClosureIsTapAction() {
        let view = Text("").imBanner(item: .constant(nil)) { (_: IMBanner.Item) in }
        XCTAssertNotNil(view)
    }

    func testBannerLabeledTapActionResolves() {
        let view = Text("").imBanner(item: .constant(nil), onTap: { _ in })
        XCTAssertNotNil(view)
    }

    /// Under Reduce Transparency the scrim of a frosted app's banner is the
    /// opaque `Surface.primary` band a solid app's banner sits on, not
    /// frost. The pixel is in the scrim's opaque top, beside the card.
    func testReduceTransparencyMakesTheScrimOpaque() throws {
        let opaque = try referencePixel(of: IMTheme.Surface.primary, scheme: .light, over: .black)
        assertPixel(try scrimPixel(reduceTransparency: true), opaque, "the scrim under Reduce Transparency isn't opaque")
        XCTAssertNotEqual(try scrimPixel(reduceTransparency: false), opaque, "the frosted app's scrim is opaque without Reduce Transparency")
    }

    /// The pixel 4 pt in from the top leading corner of a black screen
    /// showing a banner, in a frosted app in light mode: inside the
    /// scrim's opaque top, left of the card.
    private func scrimPixel(reduceTransparency: Bool) throws -> [Int] {
        let screen = Color.black
            .frame(width: Self.width, height: 300)
            .imBanner(item: .constant(IMBanner.Item(title: "Saved")))
            .imTokens { $0.surfaceFill = .frosted }
            .environment(\._accessibilityReduceTransparency, reduceTransparency)
        return try renderedPixel(of: screen, at: CGPoint(x: 4, y: 4), scheme: .light, width: Self.width)
    }
}
