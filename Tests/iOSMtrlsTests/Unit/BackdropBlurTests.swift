import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `IMBackdropBlur` is a bare blur in either appearance and after any switch
/// between them, in a kept window. The window's render draws nothing where
/// the blur samples, so over black the blur reads black and any tint the
/// effect shows reads as gray (a dark tint over black is about 20, 20, 20;
/// a light one about 77, 77, 77).
@MainActor
final class BackdropBlurTests: XCTestCase {
    /// Drawn in light, the blur stays bare as the window turns dark and then
    /// light again.
    func testTheBlurStaysBareAcrossAppearanceSwitches() throws {
        let screen = try BlurScreen(ZStack { Color.black; IMBackdropBlur() }, style: .light)
        assertPixel(try screen.pixel(at: Self.inTheBlur), Self.black, "light")
        screen.switchTo(.dark)
        assertPixel(try screen.pixel(at: Self.inTheBlur), Self.black, "after turning dark")
        screen.switchTo(.light)
        assertPixel(try screen.pixel(at: Self.inTheBlur), Self.black, "after turning light again")
    }

    /// Drawn in dark, the blur is bare, and stays bare as the window turns
    /// light.
    func testABlurDrawnInDarkIsBare() throws {
        let screen = try BlurScreen(ZStack { Color.black; IMBackdropBlur(.frost) }, style: .dark)
        assertPixel(try screen.pixel(at: Self.inTheBlur), Self.black, "dark")
        screen.switchTo(.light)
        assertPixel(try screen.pixel(at: Self.inTheBlur), Self.black, "after turning light")
    }

    /// The `.page` paused backdrop drawn in light and turned dark shows only
    /// its wash over the picture, the same pixel as one drawn in dark.
    func testThePageWashTurnedDarkMatchesOneDrawnInDark() throws {
        let turned = try BlurScreen(Color.black.imPausedBackdrop(.page), style: .light)
        turned.switchTo(.dark)
        let drawn = try BlurScreen(Color.black.imPausedBackdrop(.page), style: .dark)
        let wash = try drawn.pixel(at: Self.inTheBlur)
        XCTAssertNotEqual(wash, Self.black, "the dark wash shows over black")
        assertPixel(try turned.pixel(at: Self.inTheBlur), wash, "turned dark")
    }

    /// Halfway down the screen, in the blur.
    private static let inTheBlur = CGPoint(x: 100, y: 437)
    private static let black = [0, 0, 0]
}

/// A screen in swift-snapshot-testing's off-screen window, kept there, that
/// starts in one appearance and switches the window's.
@MainActor
private final class BlurScreen<Root: View> {
    private let host: WindowKeepingHost<Root>
    private let window: UIWindow

    init(_ root: Root, style: UIUserInterfaceStyle) throws {
        host = WindowKeepingHost(rootView: root)
        // Set before the view loads, so the blur is made in this appearance.
        host.overrideUserInterfaceStyle = style
        let rendered = XCTestExpectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        _ = XCTWaiter.wait(for: [rendered], timeout: 10)
        window = try XCTUnwrap(host.window, "the off-screen window never took the screen")
        window.rootViewController = host
        host.view.layoutIfNeeded()
        run(0.3)
    }

    /// Switches the appearance the way an app's does, then lets layout and
    /// the effect's update play out.
    func switchTo(_ style: UIUserInterfaceStyle) {
        host.overrideUserInterfaceStyle = style
        run(0.5)
    }

    /// Pumps the run loop for `seconds` of real time.
    func run(_ seconds: TimeInterval) {
        let end = Date(timeIntervalSinceNow: seconds)
        while Date() < end {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.008))
        }
    }

    /// The sRGB `[red, green, blue]` of the screen at `point` (in points),
    /// as drawn now.
    func pixel(at point: CGPoint) throws -> [Int] {
        let view = try XCTUnwrap(host.view)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(bounds: view.bounds, format: format).image { context in
            view.layer.render(in: context.cgContext)
        }
        let cgImage = try XCTUnwrap(image.cgImage)
        let context = try XCTUnwrap(CGContext(
            data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        // Core Graphics counts rows from the bottom.
        let x = Int(point.x), y = Int(point.y)
        context.draw(cgImage, in: CGRect(x: -x, y: -(cgImage.height - 1 - y), width: cgImage.width, height: cgImage.height))
        let pixel = try XCTUnwrap(context.data?.assumingMemoryBound(to: UInt8.self))
        return (0..<3).map { Int(pixel[$0]) }
    }
}

/// A hosting controller that remembers the window it last appeared in.
private final class WindowKeepingHost<Content: View>: UIHostingController<Content> {
    private(set) var window: UIWindow?

    override init(rootView: Content) {
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        window = view.window
    }
}
