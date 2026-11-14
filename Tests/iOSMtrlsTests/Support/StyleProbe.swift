import SwiftUI
import XCTest
@testable import iOSMtrls

/// The sRGB bytes `[red, green, blue, alpha]` (premultiplied) that `style`
/// paints, rendered in `scheme` on `background` with `tokens`: a way to
/// compare shape styles, which have no equality of their own.
@MainActor
func renderedColor(
    of style: some ShapeStyle,
    scheme: ColorScheme = .light,
    background: IMContentBackground = .surface,
    tokens: IMTokens = .standard,
    file: StaticString = #filePath,
    line: UInt = #line
) -> [Int] {
    let renderer = ImageRenderer(content:
        Rectangle()
            .fill(style)
            .frame(width: 4, height: 4)
            .environment(\.colorScheme, scheme)
            .environment(\.imContentBackground, background)
            .environment(\.imTokens, tokens)
    )
    renderer.scale = 1
    guard let image = renderer.cgImage,
          let space = CGColorSpace(name: CGColorSpace.sRGB) else {
        XCTFail("nothing rendered", file: file, line: line)
        return []
    }
    var pixel = [UInt8](repeating: 0, count: 4)
    let context = CGContext(
        data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )
    context?.draw(image, in: CGRect(x: -2, y: -2, width: image.width, height: image.height))
    return pixel.map(Int.init)
}

/// Records the content background a view sits on.
@MainActor
final class BackgroundProbe {
    var background: IMContentBackground?
}

struct BackgroundProbeView: View {
    let probe: BackgroundProbe
    @Environment(\.imContentBackground) private var background

    var body: some View {
        let _ = probe.background = background
        Text("Probe")
    }
}
