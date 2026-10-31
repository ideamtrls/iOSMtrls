import SwiftUI
import XCTest
@testable import iOSMtrls

/// Call-shape pin for `.imBanner(item:onTap:)`: the one-argument form still
/// resolves through the defaulted `onTap`, and a trailing closure fills it.
@MainActor
final class BannerTests: XCTestCase {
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
}
