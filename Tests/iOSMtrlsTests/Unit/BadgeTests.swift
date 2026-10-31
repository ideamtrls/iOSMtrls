import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `IMBadge`'s count-number color: black on a fill whose relative luminance
/// passes 0.5, white otherwise.
@MainActor
final class BadgeTests: XCTestCase {
    private func environment(_ scheme: ColorScheme) -> EnvironmentValues {
        var environment = EnvironmentValues()
        environment.colorScheme = scheme
        return environment
    }

    private func numberColor(on fill: Color, _ scheme: ColorScheme = .light) -> Color {
        IMBadge.numberColor(on: fill.resolve(in: environment(scheme)))
    }

    func testWhiteFillGetsABlackNumber() {
        XCTAssertEqual(numberColor(on: .white), .black)
    }

    func testBlackFillGetsAWhiteNumber() {
        XCTAssertEqual(numberColor(on: .black), .white)
    }

    func testSaturatedRedAndBlueKeepAWhiteNumber() {
        for scheme in [ColorScheme.light, .dark] {
            XCTAssertEqual(numberColor(on: Color(uiColor: .systemRed), scheme), .white)
            XCTAssertEqual(numberColor(on: Color(uiColor: .systemBlue), scheme), .white)
            XCTAssertEqual(numberColor(on: IMTheme.destructive, scheme), .white)
        }
    }

    func testYellowFillGetsABlackNumber() {
        XCTAssertEqual(numberColor(on: Color(uiColor: .systemYellow)), .black)
    }

    /// `IMIconButton`'s default tint, `Text.primary`: a black disc with a
    /// white number in light mode, a white disc with a black number in dark.
    func testPrimaryTextTintFlipsWithTheColorScheme() {
        XCTAssertEqual(numberColor(on: IMTheme.Text.primary, .light), .white)
        XCTAssertEqual(numberColor(on: IMTheme.Text.primary, .dark), .black)
    }

    func testRelativeLuminanceSpansZeroToOne() {
        XCTAssertEqual(IMBadge.relativeLuminance(of: Color.black.resolve(in: environment(.light))), 0, accuracy: 0.001)
        XCTAssertEqual(IMBadge.relativeLuminance(of: Color.white.resolve(in: environment(.light))), 1, accuracy: 0.001)
    }
}
