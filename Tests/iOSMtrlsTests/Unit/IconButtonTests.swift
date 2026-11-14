import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMIconButton`'s geometry and colors: the text form keeps the glyph
/// form's height on one line, and the on state takes the accent, or the
/// frosted tint on glass.
@MainActor
final class IconButtonTests: XCTestCase {
    /// However narrow the row, the text form stays one line at its ideal
    /// width, as tall as its size's frame and at least as wide.
    func testTextFormStaysOneLineAtItsFrameHeight() throws {
        for (size, side) in [(IMIconButtonSize.small, 32.0), (.medium, 44), (.large, 56)] {
            let recorder = GeometryRecorder()
            performLayout(of:
                IMIconButton(label: "1.25×", size: size, accessibilityLabel: "Playback speed, 1.25 times") {}
                    .recordSize(into: recorder)
                    .frame(width: 10),
                width: 10
            )
            let drawn = try XCTUnwrap(recorder.size, "\(size)")
            XCTAssertEqual(drawn.height, side, "\(size)")
            XCTAssertGreaterThan(drawn.width, side, "\(size): the text is wider than the frame's minimum")
        }
    }

    /// On, the button takes the accent on a surface and `Frosted.tint` on
    /// frosted glass; a disabled button greys whatever its state.
    func testOnStateTakesTheAccentAndTheFrostedTintOnGlass() {
        for (background, tint) in [(IMContentBackground.surface, Color.accentColor), (.glass, IMTheme.Frosted.tint)] {
            for scheme in [ColorScheme.light, .dark] {
                XCTAssertEqual(
                    renderedColor(of: IMIconButton.foreground(enabled: true, active: true, isOn: true), scheme: scheme, background: background),
                    renderedColor(of: tint, scheme: scheme, background: background),
                    "\(background) \(scheme)"
                )
                XCTAssertEqual(
                    renderedColor(of: IMIconButton.foreground(enabled: false, active: true, isOn: true), scheme: scheme, background: background),
                    renderedColor(of: IMTheme.Icon.disabled, scheme: scheme, background: background),
                    "\(background) \(scheme)"
                )
            }
        }
        XCTAssertEqual(
            renderedColor(of: IMIconButton.foreground(enabled: true, active: true, isOn: false)),
            renderedColor(of: IMTheme.Text.primary)
        )
    }
}
