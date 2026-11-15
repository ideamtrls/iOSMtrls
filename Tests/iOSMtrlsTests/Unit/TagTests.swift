import SwiftUI
import XCTest
@testable import iOSMtrls

/// What `IMTag` draws behind its label — its wash alone in a solid app, and
/// in a frosted app the wash over frost on the backdrop layer or over the
/// tint on frost — and the ink its label draws in, which holds 4.5:1 over
/// the wash on every surface a tag stands on.
@MainActor
final class TagTests: XCTestCase {
    /// The four tones that carry a semantic charge.
    private static let charged: [IMTagTint] = [.info, .success, .warning, .destructive]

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

    /// What `tint`'s wash lies over on each surface a tag stands on, as the
    /// sRGB column down it, named: the solid card, the page, frost on the
    /// backdrop over a black and a white cover at the default washes, and
    /// the tint over that frost.
    private func washedSurfaces(_ tint: IMTagTint, _ scheme: ColorScheme) throws -> [(String, [[Int]])] {
        let wash = tint.wash(IMTokens.Semantic())
        func frost(_ cover: Color) -> some View {
            Color.clear
                .frame(width: 200, height: 400)
                .imArtBackdrop { cover }
                .overlay { IMTheme.Frosted.fill }
        }
        var surfaces = [
            ("the solid card", try column(of: IMTheme.Surface.primary.frame(width: 200, height: 400).overlay { wash }, scheme)),
            ("the page", try column(of: IMTheme.Surface.page.frame(width: 200, height: 400).overlay { wash }, scheme)),
        ]
        for (name, cover) in [("black", Color.black), ("white", .white)] {
            surfaces.append(("frost over a \(name) cover", try column(of: frost(cover).overlay { wash }, scheme)))
            surfaces.append(("the tint over a \(name) cover",
                             try column(of: frost(cover).overlay { IMTheme.Frosted.embeddedFill }.overlay { wash }, scheme)))
        }
        return surfaces
    }

    /// Each charged tone's label, in the app's stock semantic colors, holds
    /// 4.5:1 over its own wash on the solid card, the page, frost and the
    /// tint, in both modes.
    func testEveryChargedTonesLabelHoldsItsContrast() throws {
        for tint in Self.charged {
            for scheme in [ColorScheme.light, .dark] {
                let ink = try XCTUnwrap(tint.labelInk(IMTokens.Semantic()), "\(tint) has no label ink")
                let label = luminance(Array(renderedColor(of: ink, scheme: scheme).prefix(3)))
                for (surface, under) in try washedSurfaces(tint, scheme) {
                    let worst = under.map { contrast(label, luminance($0)) }.min() ?? 0
                    XCTAssertGreaterThanOrEqual(worst, 4.5, "\(tint) \(scheme) on \(surface)")
                    print("TAG-INK \(tint) \(scheme) on \(surface): \(worst)")
                }
            }
        }
    }

    /// The color a tag's label draws in, in `scheme` with `tokens`: a solid
    /// block for the label, so the block's middle is that color exactly.
    private func labelPixel(_ tint: IMTagTint, _ scheme: ColorScheme,
                            tokens: @escaping (inout IMTokens) -> Void = { _ in }) throws -> [Int] {
        let view = IMTag(tint: tint) { Rectangle().frame(width: 20, height: 10) }
            .imTokens(tokens)
            .background(Color.white)
        // 8 pt of padding beside the block and 4 above it: its middle is at 18 × 9.
        return try renderedPixel(of: view, at: CGPoint(x: 18, y: 9), scheme: scheme)
    }

    /// A charged tag draws its label in its tone's label ink.
    func testAChargedTagsLabelDrawsInItsInk() throws {
        for tint in Self.charged {
            for scheme in [ColorScheme.light, .dark] {
                let ink = try XCTUnwrap(tint.labelInk(IMTokens.Semantic()))
                assertPixel(try labelPixel(tint, scheme), try referencePixel(of: ink, scheme: scheme, over: .white),
                            "\(tint) \(scheme)")
            }
        }
    }

    /// An app's own semantic color labels the tag in that color, as given.
    func testAnOverriddenToneLabelsInItsOwnColor() throws {
        for scheme in [ColorScheme.light, .dark] {
            assertPixel(try labelPixel(.info, scheme) { $0.semantic.info = .teal },
                        try referencePixel(of: Color.teal, scheme: scheme, over: .white), "\(scheme)")
        }
    }
}
