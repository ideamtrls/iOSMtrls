import SwiftUI
import XCTest
@testable import iOSMtrls

/// The toast's pill in a frosted app: frosted wherever the toast is
/// attached, since it presents over the screen, never on a surface; and
/// opaque under Reduce Transparency.
@MainActor
final class ToastTests: XCTestCase {
    private static let width: CGFloat = 300
    private static let height: CGFloat = 160

    /// A toast attached on frost (inside a sheet's content) draws the same
    /// frosted pill as one attached on the page, not the tint, which has no
    /// blur of its own and would let the sharp content under the pill show
    /// through. `ImageRenderer` draws a placeholder for the blur, so the pin
    /// is the pill attached on the page, not the frost's color.
    func testAToastAttachedOnFrostDrawsTheFrostedPill() throws {
        let onPage = try pillPixel(attachedOn: .surface)
        let onFrost = try pillPixel(attachedOn: .frosted)
        assertPixel(onFrost, onPage, "the pill attached on frost isn't the frosted pill")
        XCTAssertNotEqual(
            onFrost,
            try referencePixel(of: IMTheme.Frosted.embeddedFill, scheme: .light, over: .black),
            "the pill attached on frost draws the tint"
        )
    }

    /// Under Reduce Transparency a frosted app's pill is the opaque
    /// `Surface.primary` pill a solid app draws, wherever it is attached.
    func testReduceTransparencyMakesThePillOpaque() throws {
        let opaque = try referencePixel(of: IMTheme.Surface.primary, scheme: .light, over: .black)
        for background in [IMContentBackground.surface, .frosted] {
            assertPixel(try pillPixel(attachedOn: background, reduceTransparency: true), opaque, "\(background)")
        }
        XCTAssertNotEqual(try pillPixel(attachedOn: .surface), opaque, "the frosted app's pill is opaque without Reduce Transparency")
    }

    /// The pixel in the middle of a "Saved" toast's pill, 5 pt above its
    /// bottom edge — in the pill's padding, under the label — with the toast
    /// attached to a black screen sitting on `background`, in a frosted app
    /// in light mode.
    private func pillPixel(attachedOn background: IMContentBackground, reduceTransparency: Bool = false) throws -> [Int] {
        let screen = Color.black
            .frame(width: Self.width, height: Self.height)
            .imToast(item: .constant(IMToast.Item(text: "Saved")))
            .imContentBackground(background)
            .imTokens { $0.surfaceFill = .frosted }
            .environment(\._accessibilityReduceTransparency, reduceTransparency)
        // The pill rides `spacing.xl` above the screen's bottom, and its
        // label sits `spacing.sm + 2` above the pill's bottom edge.
        return try renderedPixel(
            of: screen,
            at: CGPoint(x: Self.width / 2, y: Self.height - IMTheme.Spacing.xl - 5),
            scheme: .light,
            width: Self.width
        )
    }
}
