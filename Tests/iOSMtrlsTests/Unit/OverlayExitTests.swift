import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// The overlays that hold the caller's content leaving in the tree, hosted
/// in a window with real-time run-loop pumping so the exit plays out: as it
/// starts the surface leaves VoiceOver while its content stays drawn, once it
/// ends the content leaves the tree, and a surface that comes back draws the
/// current state. And the actions overlay's content standing on the backdrop
/// layer wherever the overlay is attached.
///
/// A pick in a picker moves the checked row as the overlay closes, so the
/// surface leaves with that change in it. It stays in the tree as it goes so
/// SwiftUI lays it out on the main thread; laid out on SwiftUI's async render
/// thread, a main-actor row closure traps under Swift 6. Only a running app
/// has that thread, so these tests pin the exit's lifecycle, not the thread.
@MainActor
final class OverlayExitTests: XCTestCase {
    func testSpotlightLeavesInTheTree() throws {
        try assertPickLeavesInTheTree(.spotlight, exit: 0.6)
    }

    func testActionsOverlayLeavesInTheTree() throws {
        try assertPickLeavesInTheTree(.actionsOverlay, exit: 0.6)
    }

    func testSheetLeavesInTheTree() throws {
        try assertPickLeavesInTheTree(.sheet, exit: 1.2)
    }

    func testItemSheetLeavesInTheTree() throws {
        try assertPickLeavesInTheTree(.itemSheet, exit: 1.2)
    }

    /// The actions overlay's content stands on the blurred screen, the
    /// backdrop layer, so its tiles are frosted in a frosted app even when
    /// the overlay is attached on frost.
    func testActionsOverlayStandsOnTheBackdropLayer() throws {
        let look = LookProbe()
        let screen = try HostedScreen(Color.clear
            .imActionsOverlay(isPresented: .constant(true)) { LookProbeView(probe: look) }
            .imContentBackground(.frosted)
            .imTokens { $0.surfaceFill = .frosted })
        screen.run(0.6)
        XCTAssertEqual(look.look, .frosted)   // not .tinted: it stands on the blurred screen
    }

    private func assertPickLeavesInTheTree(_ overlay: SpeedOverlay, exit: TimeInterval) throws {
        let model = SpeedModel()
        let screen = try HostedScreen(SpeedScreen(overlay: overlay, model: model))

        model.picking = SpeedPick(id: 1)
        screen.run(exit)
        XCTAssertTrue(screen.labels().contains("Speed 3"), "the overlay never showed its options")

        // A pick: the checked row moves and the overlay closes, together.
        for speed in [3, 2, 4] {
            model.speed = speed
            model.picking = nil
            screen.run(0.03)
            XCTAssertFalse(screen.labels().contains("Speed 3"), "the leaving surface is still in VoiceOver")
            XCTAssertTrue(model.isDrawn, "the surface left the tree before its exit played")
            screen.run(exit)
            XCTAssertFalse(model.isDrawn, "the surface is still in the tree after its exit")

            model.picking = SpeedPick(id: 1)
            screen.run(exit)
            XCTAssertEqual(screen.selected(), "Speed \(speed)", "the surface shows the wrong pick")
        }
    }
}

@MainActor @Observable
private final class SpeedModel {
    var speed = 1
    var picking: SpeedPick?
    /// Whether the options are in the tree, from their appear and disappear.
    var isDrawn = false
}

private struct SpeedPick: Identifiable {
    let id: Int
}

private enum SpeedOverlay {
    case spotlight, actionsOverlay, sheet, itemSheet
}

/// A scene root with speed options in one overlay, like a playback-speed
/// control's.
private struct SpeedScreen: View {
    let overlay: SpeedOverlay
    let model: SpeedModel

    var body: some View {
        @Bindable var model = model
        let isPicking = Binding(
            get: { model.picking != nil },
            set: { if !$0 { model.picking = nil } }
        )
        switch overlay {
        case .spotlight:
            Color.clear.imSpotlight(item: $model.picking, title: { _ in "Speed" }) { _ in
                SpeedOptions(model: model)
            }
        case .actionsOverlay:
            Color.clear.imActionsOverlay(isPresented: isPicking) {
                SpeedOptions(model: model)
            }
        case .sheet:
            Color.clear.imSheet(isPresented: isPicking, height: .content, title: "Speed") {
                SpeedOptions(model: model)
            }
        case .itemSheet:
            Color.clear.imSheet(item: $model.picking, height: .content, title: "Speed") { _ in
                SpeedOptions(model: model)
            }
        }
    }
}

/// The options read the model themselves, so a pick re-draws the outgoing
/// surface while it leaves.
private struct SpeedOptions: View {
    let model: SpeedModel

    var body: some View {
        VStack(spacing: 0) {
            ForEach([1, 2, 3, 4], id: \.self) { option in
                Text("\(option)×")
                    .imRowPadding()
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Speed \(option)")
                    .accessibilityAddTraits(option == model.speed ? .isSelected : [])
            }
        }
        .onAppear { model.isDrawn = true }
        .onDisappear { model.isDrawn = false }
    }
}

/// A screen (`SpeedScreen`, or any other root) in swift-snapshot-testing's
/// off-screen window, kept there (the `CardStackMotionTests` technique).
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

    func labels() -> [String] {
        elements(of: host.view).compactMap(\.accessibilityLabel)
    }

    /// The label of the option marked selected.
    func selected() -> String? {
        elements(of: host.view).first { $0.accessibilityTraits.contains(.selected) }?.accessibilityLabel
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
