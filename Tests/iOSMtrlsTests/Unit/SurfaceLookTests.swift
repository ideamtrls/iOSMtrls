import SwiftUI
import XCTest
@testable import iOSMtrls

/// The look a surface takes comes from the app's setting
/// (`IMTokens.surfaceFill`) and what it sits on: a solid app is solid
/// everywhere; a frosted app frosts what stands on the backdrop and tints
/// what sits on frost; Reduce Transparency makes every look solid; and the
/// environment resolves it where it is read.
@MainActor
final class SurfaceLookTests: XCTestCase {
    func testASolidAppIsSolidOnEverything() {
        for background in [IMContentBackground.surface, .frosted, .art(.light), .art(.dark)] {
            XCTAssertEqual(IMSurfaceFill.solid.look(on: background, reduceTransparency: false), .solid, "\(background)")
        }
    }

    func testAFrostedAppFrostsTheBackdropAndTintsWhatSitsOnFrost() {
        XCTAssertEqual(IMSurfaceFill.frosted.look(on: .surface, reduceTransparency: false), .frosted)
        XCTAssertEqual(IMSurfaceFill.frosted.look(on: .art(.light), reduceTransparency: false), .frosted)
        XCTAssertEqual(IMSurfaceFill.frosted.look(on: .art(.dark), reduceTransparency: false), .frosted)
        XCTAssertEqual(IMSurfaceFill.frosted.look(on: .frosted, reduceTransparency: false), .tinted)
    }

    func testTheEnvironmentResolvesTheLookWhereItIsRead() {
        XCTAssertEqual(look { $0 }, .solid)
        XCTAssertEqual(look { $0.imTokens { $0.surfaceFill = .frosted } }, .frosted)
        XCTAssertEqual(look { $0.imContentBackground(.frosted).imTokens { $0.surfaceFill = .frosted } }, .tinted)
        // The innermost setting wins, either way round.
        XCTAssertEqual(look { $0.imTokens { $0.surfaceFill = .solid }.imTokens { $0.surfaceFill = .frosted } }, .solid)
        XCTAssertEqual(look { $0.imTokens { $0.surfaceFill = .frosted }.imTokens { $0.surfaceFill = .solid } }, .frosted)
    }

    func testReduceTransparencyMakesEveryLookSolid() {
        for fill in [IMSurfaceFill.solid, .frosted] {
            for background in [IMContentBackground.surface, .frosted, .art(.light), .art(.dark)] {
                XCTAssertEqual(fill.look(on: background, reduceTransparency: true), .solid, "\(fill) \(background)")
            }
        }
    }

    func testTheEnvironmentReadsReduceTransparency() {
        // The public key is read-only; the underscored one sets it in a test.
        XCTAssertEqual(look { $0.imTokens { $0.surfaceFill = .frosted }.environment(\._accessibilityReduceTransparency, true) }, .solid)
    }

    // MARK: Helpers

    /// Lays out `wrap` around a probe and returns the look the probe read.
    private func look<V: View>(_ wrap: (LookProbeView) -> V) -> IMSurfaceLook? {
        let probe = LookProbe()
        performLayout(of: wrap(LookProbeView(probe: probe)))
        return probe.look
    }
}
