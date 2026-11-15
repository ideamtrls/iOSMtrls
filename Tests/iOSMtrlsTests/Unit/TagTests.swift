import SwiftUI
import XCTest
@testable import iOSMtrls

/// What `IMTag` draws behind its label: its wash alone in a solid app, and in
/// a frosted app the wash over frost on the backdrop layer or over the tint
/// on frost.
@MainActor
final class TagTests: XCTestCase {
    /// The pixel 4 pt into a "Floral" tag (it starts at x = 0), halfway down,
    /// sitting on `on` over `over` in light mode, in an app whose setting is
    /// `fill`.
    private func tagPixel(fill: IMSurfaceFill, on background: IMContentBackground, over: Color) throws -> [Int] {
        let view = IMTag("Floral")
            .imContentBackground(background)
            .background(over)
            .imTokens { $0.surfaceFill = fill }
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, .light))
        renderer.proposedSize = ProposedViewSize(width: 402, height: nil)
        renderer.scale = 2
        let height = try XCTUnwrap(renderer.cgImage).height / 2
        return try renderedPixel(of: view, at: CGPoint(x: 4, y: CGFloat(height) / 2), scheme: .light)
    }

    func testATagInASolidAppIsUnchanged() throws {
        assertPixel(try tagPixel(fill: .solid, on: .frosted, over: .white),
                    try referencePixel(of: IMTheme.neutralFill, scheme: .light, over: .white))
    }

    func testATagOnFrostDrawsItsWashOverTheTint() throws {
        let expected = try renderedPixel(of: Rectangle().fill(IMTheme.neutralFill).frame(height: 20)
            .background(Rectangle().fill(IMTheme.Frosted.embeddedFill)).background(Color.black),
            at: CGPoint(x: 10, y: 10), scheme: .light, width: 20)   // the wash over the tint over black
        assertPixel(try tagPixel(fill: .frosted, on: .frosted, over: .black), expected)
    }
}
