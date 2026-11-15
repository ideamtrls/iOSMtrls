import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMTabs` is one surface for its strip and content, so what it holds rides on
/// it flat: a card inside draws nothing and a flat row paints no fill, as
/// inside any card.
@MainActor
final class TabsSurfaceTests: XCTestCase {
    func testContentRidesFlatOnEitherFill() {
        for fill in [IMSurfaceFill.solid, .frosted] {
            XCTAssertEqual(surfaceStyle(fill), .flat, "\(fill)")
        }
    }

    // MARK: Helpers

    /// The surface style a tab's content reads in an app whose setting is
    /// `fill`.
    private func surfaceStyle(_ fill: IMSurfaceFill) -> IMSurfaceStyle? {
        let probe = SurfaceStyleProbe()
        performLayout(of:
            IMTabs(selection: .constant("posts")) {
                IMTab(id: "posts", label: "Posts") { SurfaceStyleProbeView(probe: probe) }
            }
            .frame(height: 200)
            .imTokens { $0.surfaceFill = fill },
            width: 300
        )
        return probe.style
    }
}

/// The surface style a view inside the tabs read.
@MainActor
private final class SurfaceStyleProbe {
    var style: IMSurfaceStyle?
}

private struct SurfaceStyleProbeView: View {
    let probe: SurfaceStyleProbe
    @Environment(\.imSurfaceStyle) private var style

    var body: some View {
        let _ = probe.style = style
        Text("Probe")
    }
}
