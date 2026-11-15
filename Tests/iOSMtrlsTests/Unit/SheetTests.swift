import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// Call-shape pins for `.imSheet`'s `title:`: both presentation forms take it
/// after `height:` and before the content builder, and leaving it out (or
/// passing `nil`) still resolves to the untitled sheet. What a presented
/// sheet's content sits on, in a kept window: frost, in either setting. And
/// for `.imDiscardGuard(_:)`, inside either form's content or outside a sheet.
@MainActor
final class SheetTests: XCTestCase {
    func testUntitledSheetResolves() {
        let view = Text("").imSheet(isPresented: .constant(false)) { Text("") }
        XCTAssertNotNil(view)
    }

    func testTitledSheetResolves() {
        let view = Text("").imSheet(isPresented: .constant(false), title: "Help") { Text("") }
        XCTAssertNotNil(view)
    }

    func testTitleFollowsHeight() {
        let view = Text("").imSheet(isPresented: .constant(false), height: .content, title: "Help") { Text("") }
        XCTAssertNotNil(view)
    }

    func testNilTitleResolves() {
        let view = Text("").imSheet(isPresented: .constant(false), title: nil) { Text("") }
        XCTAssertNotNil(view)
    }

    func testItemSheetTakesTitle() {
        let view = Text("").imSheet(item: .constant(SampleItem?.none), title: "Story") { item in
            Text(item.title)
        }
        XCTAssertNotNil(view)
    }

    func testItemSheetTitleFollowsHeight() {
        let view = Text("").imSheet(item: .constant(SampleItem?.none), height: .content, title: "Story") { item in
            Text(item.title)
        }
        XCTAssertNotNil(view)
    }

    // MARK: - Surface

    /// Every sheet is frosted; its content sits on frost and takes the next look
    /// from the setting where the sheet is attached.
    func testSheetContentSitsOnFrostInEitherSetting() throws {
        for fill in [IMSurfaceFill.solid, .frosted] {
            let background = BackgroundProbe(), look = LookProbe()
            let screen = try HostedScreen(Color.clear
                .imSheet(isPresented: .constant(true), title: "Search") {
                    VStack { BackgroundProbeView(probe: background); LookProbeView(probe: look) }
                }
                .imTokens { $0.surfaceFill = fill })
            screen.run(1.2)
            XCTAssertEqual(background.background, .frosted, "\(fill)")
            XCTAssertEqual(look.look, fill == .frosted ? .tinted : .solid, "\(fill)")
        }
    }

    /// A bottom bar in a sheet's content (a form's Save) sits on the same frost.
    func testASheetsBottomBarSitsOnFrost() throws {
        let look = LookProbe()
        let screen = try HostedScreen(Color.clear
            .imSheet(isPresented: .constant(true), title: "Checkout") {
                ScrollView { Text("Form") }.safeAreaBar(edge: .bottom) { LookProbeView(probe: look) }
            }
            .imTokens { $0.surfaceFill = .frosted })
        screen.run(1.2)
        XCTAssertEqual(look.look, .tinted)
    }

    // MARK: - Discard guard

    /// `.imDiscardGuard(_:)` goes inside the content of either sheet form.
    func testDiscardGuardResolvesInBothSheetForms() {
        let presented = Text("").imSheet(isPresented: .constant(false)) {
            Text("").imDiscardGuard(true)
        }
        let item = Text("").imSheet(item: .constant(SampleItem?.none)) { item in
            Text(item.title).imDiscardGuard(true)
        }
        XCTAssertNotNil(presented)
        XCTAssertNotNil(item)
    }

    /// Outside a sheet the guard still compiles; it does nothing there.
    func testDiscardGuardOutsideASheetResolves() {
        let view = Text("").imDiscardGuard(true)
        XCTAssertNotNil(view)
    }
}

/// A screen in swift-snapshot-testing's off-screen window, kept there (the
/// `CardStackMotionTests` technique), so a presented sheet's content is laid
/// out and reads its environment.
@MainActor
private final class HostedScreen<Root: View> {
    private let host: WindowKeepingHost<Root>

    init(_ root: Root) throws {
        host = WindowKeepingHost(rootView: root)
        let rendered = XCTestExpectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        _ = XCTWaiter.wait(for: [rendered], timeout: 10)
        let window = try XCTUnwrap(host.window, "the off-screen window never took the screen")
        window.rootViewController = host
        host.view.layoutIfNeeded()
        run(0.3)
    }

    /// Pumps the run loop for `seconds` of real time.
    func run(_ seconds: TimeInterval) {
        let end = Date(timeIntervalSinceNow: seconds)
        while Date() < end {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.008))
        }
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
