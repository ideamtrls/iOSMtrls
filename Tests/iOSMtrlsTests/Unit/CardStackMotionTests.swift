import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// A bound card stack stepping in real time, hosted in a window: whatever the
/// timing of a step back after a card flew off, the stack ends with its top
/// card drawn at rest. A card that comes back must never take over a view of
/// its own that is still on its way out — SwiftUI hands a re-inserted view
/// its old `@State`, and a departed card's state holds it off-screen.
///
/// Cards are solid colours, so the stack's centre shows the top card's
/// colour once it has settled; a missing top card shows a peek instead.
@MainActor
final class CardStackMotionTests: XCTestCase {
    /// Next, then Previous: during the old top's flight, during SwiftUI's
    /// fade of its view after the flight, and after both.
    func testPreviousAfterNextShowsTheCardThatCameBack() throws {
        for delay in [0.1, 0.6, 0.9, 1.5] {
            let stack = try HostedStack(cards: 5, index: 1)
            stack.model.index = 2
            stack.run(delay)
            stack.model.index = 1
            stack.run(HostedStack.settle)
            XCTAssertEqual(stack.topColor(), HostedStack.color(1), "Previous \(delay) s after Next")
        }
    }

    /// A left swipe's fling (VoiceOver's Next), then Previous after the card
    /// has flown off.
    func testPreviousAfterAFlingShowsTheCardThatCameBack() throws {
        for delay in [0.6, 0.9, 1.2] {
            let stack = try HostedStack(cards: 5, index: 1)
            try stack.perform("Next")
            stack.run(delay)
            XCTAssertEqual(stack.model.index, 2, "the fling stepped")
            stack.model.index = 1
            stack.run(HostedStack.settle)
            XCTAssertEqual(stack.topColor(), HostedStack.color(1), "Previous \(delay) s after the fling")
        }
    }

    /// Music's shapes: a three-song album with Repeat off, and with Repeat
    /// All (wrapping). Next, then the right swipe's release path
    /// (VoiceOver's Previous) 0.6 s later.
    func testThreeCardDecksStepBackAfterNext() throws {
        for wraps in [false, true] {
            let stack = try HostedStack(cards: 3, index: 0, wraps: wraps)
            stack.model.index = 1
            stack.run(0.6)
            try stack.perform("Previous")
            stack.run(HostedStack.settle)
            XCTAssertEqual(stack.model.index, 0)
            XCTAssertEqual(stack.topColor(), HostedStack.color(0), "wraps: \(wraps)")
        }
    }

    /// One deep: the right swipe's path sends the top off to the right, and
    /// Next brings it straight back.
    func testAOneDeepCardComesBackAfterLeavingRight() throws {
        let stack = try HostedStack(cards: 5, index: 1, visibleDepth: 1)
        try stack.perform("Previous")
        stack.run(0.6)
        stack.model.index = 1
        stack.run(HostedStack.settle)
        XCTAssertEqual(stack.topColor(), HostedStack.color(1))
    }
}

/// The bound index, held outside the view so a test can write it.
private final class StackIndex: ObservableObject {
    @Published var index: Int
    init(_ index: Int) { self.index = index }
}

private struct StackView: View {
    @ObservedObject var model: StackIndex
    let cards: Int
    let visibleDepth: Int
    let wraps: Bool

    var body: some View {
        IMCardStack(Array(0..<cards), id: \.self, currentIndex: $model.index, visibleDepth: visibleDepth, wraps: wraps) { card in
            Color(uiColor: HostedStack.color(card))
                .accessibilityElement()
                .accessibilityLabel("Card \(card)")
        }
        .frame(width: 300, height: 300)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}

/// A bound stack in the window swift-snapshot-testing lays a view out in
/// (the same harness `FocusTests` uses), with real-time run-loop pumping so
/// its animations and their completions play out.
@MainActor
private final class HostedStack {
    /// Long enough for every spring, exit and removal fade to finish.
    static let settle: TimeInterval = 1.8

    static func color(_ card: Int) -> UIColor {
        [UIColor(red: 1, green: 0, blue: 0, alpha: 1),
         UIColor(red: 0, green: 1, blue: 0, alpha: 1),
         UIColor(red: 0, green: 0, blue: 1, alpha: 1),
         UIColor(red: 1, green: 1, blue: 0, alpha: 1),
         UIColor(red: 1, green: 0, blue: 1, alpha: 1)][card]
    }

    let model: StackIndex
    private let host: WindowKeepingHost<StackView>

    init(cards: Int, index: Int, visibleDepth: Int = 3, wraps: Bool = false) throws {
        model = StackIndex(index)
        host = WindowKeepingHost(rootView: StackView(model: model, cards: cards, visibleDepth: visibleDepth, wraps: wraps))
        let rendered = XCTestExpectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        _ = XCTWaiter.wait(for: [rendered], timeout: 10)
        let window = try XCTUnwrap(host.window, "the snapshot harness never put the stack in a window")
        window.rootViewController = host
        host.view.layoutIfNeeded()
        run(0.4)
    }

    /// Pumps the run loop for `seconds` of real time.
    func run(_ seconds: TimeInterval) {
        let end = Date(timeIntervalSinceNow: seconds)
        while Date() < end {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.008))
            host.view.layoutIfNeeded()
        }
    }

    /// Runs the top card's VoiceOver action `name` — the same release path
    /// as the swipe.
    func perform(_ name: String) throws {
        let top = try XCTUnwrap(elements(of: host.view).first, "no top card")
        let action = try XCTUnwrap(top.accessibilityCustomActions?.first { $0.name == name }, "no \(name) action")
        XCTAssertTrue(action.actionHandler?(action) ?? false)
    }

    /// The colour at the stack's centre, where only the top card shows.
    func topColor() -> UIColor {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let point = CGPoint(x: host.view.bounds.midX, y: host.view.bounds.midY)
        let image = UIGraphicsImageRenderer(bounds: CGRect(origin: point, size: CGSize(width: 1, height: 1)), format: format).image { context in
            host.view.layer.render(in: context.cgContext)
        }
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        if let cgImage = image.cgImage {
            context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        // Round to the card colours' 0 / 1 components; a peek showing through
        // a missing top card lands between them and reads as a different colour.
        func channel(_ value: UInt8) -> CGFloat { value > 240 ? 1 : value < 15 ? 0 : CGFloat(value) / 255 }
        return UIColor(red: channel(pixel[0]), green: channel(pixel[1]), blue: channel(pixel[2]), alpha: 1)
    }

    private func elements(of object: NSObject) -> [NSObject] {
        if object.isAccessibilityElement { return [object] }
        if let children = object.accessibilityElements as? [NSObject] { return children.flatMap { elements(of: $0) } }
        if let view = object as? UIView { return view.subviews.flatMap { elements(of: $0) } }
        return []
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
