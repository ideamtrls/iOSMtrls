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

/// Records the surface look (`\.imSurfaceLook`) a view resolves where it sits.
@MainActor
final class LookProbe {
    var look: IMSurfaceLook?
}

struct LookProbeView: View {
    let probe: LookProbe
    @Environment(\.imSurfaceLook) private var look

    var body: some View {
        let _ = probe.look = look
        Text("Probe")
    }
}

/// The sRGB `[red, green, blue]` of the 2x pixel at `point` (in points) of
/// `view`, laid out `width` wide in `scheme`. Premultiplied, so a pixel the
/// view leaves translucent reads as if over black: give the view an opaque
/// background to compare colors.
@MainActor
func renderedPixel<V: View>(
    of view: V,
    at point: CGPoint,
    scheme: ColorScheme,
    width: CGFloat = 402
) throws -> [Int] {
    let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
    renderer.proposedSize = ProposedViewSize(width: width, height: nil)
    renderer.scale = 2
    let image = try XCTUnwrap(renderer.cgImage, "nothing rendered")
    let x = Int(point.x * 2), y = Int(point.y * 2)
    guard (0..<image.width).contains(x), (0..<image.height).contains(y) else {
        throw PixelOutsideImage(point: point, size: CGSize(width: image.width / 2, height: image.height / 2))
    }
    let context = try XCTUnwrap(CGContext(
        data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
        space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ))
    // Core Graphics counts rows from the bottom.
    context.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
    let pixel = try XCTUnwrap(context.data?.assumingMemoryBound(to: UInt8.self))
    return (0..<3).map { Int(pixel[$0]) }
}

/// The sRGB `[red, green, blue]` that `style` composites to over
/// `background` in `scheme`: what a surface filled with `style` should show
/// over that background.
@MainActor
func referencePixel(of style: some ShapeStyle, scheme: ColorScheme, over background: Color) throws -> [Int] {
    try renderedPixel(
        of: Rectangle().fill(style).frame(width: 8, height: 8).background(background),
        at: CGPoint(x: 4, y: 4),
        scheme: scheme,
        width: 8
    )
}

/// The sRGB `[red, green, blue]` bytes down the middle column of `view`,
/// rendered at 1x in `scheme`: everything text drawn down that column would
/// sit on.
@MainActor
func column<V: View>(of view: V, _ scheme: ColorScheme) throws -> [[Int]] {
    let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
    renderer.scale = 1
    let image = try XCTUnwrap(renderer.cgImage, "nothing rendered")
    let height = image.height
    var bytes = [UInt8](repeating: 0, count: height * 4)
    let context = try XCTUnwrap(CGContext(
        data: &bytes, width: 1, height: height, bitsPerComponent: 8, bytesPerRow: 4,
        space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ))
    context.draw(image, in: CGRect(x: -CGFloat(image.width / 2), y: 0, width: CGFloat(image.width), height: CGFloat(height)))
    return stride(from: 0, to: bytes.count, by: 4).map { [Int(bytes[$0]), Int(bytes[$0 + 1]), Int(bytes[$0 + 2])] }
}

/// The relative luminance of sRGB bytes `[red, green, blue]`, the measure
/// contrast ratios are taken between.
func luminance(_ rgb: [Int]) -> Double {
    func linear(_ value: Int) -> Double {
        let c = Double(value) / 255
        return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }
    return 0.2126 * linear(rgb[0]) + 0.7152 * linear(rgb[1]) + 0.0722 * linear(rgb[2])
}

/// The contrast ratio between two relative luminances, from 1 to 21.
func contrast(_ a: Double, _ b: Double) -> Double {
    (max(a, b) + 0.05) / (min(a, b) + 0.05)
}

/// Asserts each channel of `actual` lies within `tolerance` of `expected`'s.
func assertPixel(
    _ actual: [Int],
    _ expected: [Int],
    within tolerance: Int = 2,
    _ message: String = "",
    file: StaticString = #filePath,
    line: UInt = #line
) {
    let close = actual.count == expected.count
        && zip(actual, expected).allSatisfy { abs($0 - $1) <= tolerance }
    let detail = "\(actual) is not within \(tolerance) of \(expected)"
    XCTAssertTrue(close, message.isEmpty ? detail : "\(detail): \(message)", file: file, line: line)
}

/// `renderedPixel` was asked for a point outside the rendered view.
struct PixelOutsideImage: Error, CustomStringConvertible {
    let point: CGPoint
    let size: CGSize

    var description: String { "\(point) is outside the \(size.width) × \(size.height) pt render" }
}
