import SwiftUI
import XCTest
@testable import iOSMtrls

/// What `IMChipGroup`'s chips draw behind their label: the quiet fill in a
/// solid app, frost or the tint in a frosted one, and the accent once chosen.
@MainActor
final class ChipTests: XCTestCase {
    private struct Item: Identifiable {
        let id: Int
        let name: String
    }

    private let items = [Item(id: 1, name: "Espresso"), Item(id: 2, name: "Filter")]

    /// The pixel 6 pt into the first chip (it starts at x = 0), halfway down.
    private func chipPixel(
        _ scheme: ColorScheme,
        over: Color,
        fill: IMSurfaceFill,
        on background: IMContentBackground = .surface,
        selected: Int
    ) throws -> [Int] {
        let view = IMChipGroup(items, label: \.name, selection: .constant(selected))
            .imContentBackground(background)
            .background(over)
            .imTokens { $0.surfaceFill = fill }
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
        renderer.proposedSize = ProposedViewSize(width: 300, height: nil)
        renderer.scale = 2
        let height = try XCTUnwrap(renderer.cgImage).height / 2
        return try renderedPixel(of: view, at: CGPoint(x: 6, y: CGFloat(height) / 2), scheme: scheme, width: 300)
    }

    func testAnUnselectedChipTakesTheQuietFillInASolidApp() throws {
        for (scheme, under) in [(ColorScheme.light, Color.white), (.dark, .black)] {
            assertPixel(try chipPixel(scheme, over: under, fill: .solid, selected: 2),
                        try referencePixel(of: IMTheme.quietChipFill, scheme: scheme, over: under), "\(scheme)")
        }
    }

    func testAnUnselectedChipTakesTheTintOnFrost() throws {
        assertPixel(try chipPixel(.light, over: .black, fill: .frosted, on: .frosted, selected: 2),
                    try referencePixel(of: IMTheme.Frosted.embeddedFill, scheme: .light, over: .black))
    }

    func testASelectedChipKeepsTheAccentInEitherSetting() throws {
        for fill in [IMSurfaceFill.solid, .frosted] {
            assertPixel(try chipPixel(.light, over: .white, fill: fill, on: .frosted, selected: 1),
                        try referencePixel(of: Color.accentColor, scheme: .light, over: .white), "\(fill)")
        }
    }
}
