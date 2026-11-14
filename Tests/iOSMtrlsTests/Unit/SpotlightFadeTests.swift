import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// The spotlight's card fading out in the tree, hosted in a window with
/// real-time run-loop pumping so the fade plays out: as it starts it leaves
/// VoiceOver, once it ends it leaves the tree, and a card that comes back
/// draws the current state.
///
/// A pick in a picker spotlight moves the checked row as the spotlight
/// closes, so the card fades out with that change in it. The card stays in
/// the tree for the fade so SwiftUI lays it out on the main thread; laid out
/// on SwiftUI's async render thread, a main-actor row closure traps under
/// Swift 6. Only a running app has that thread, so this test pins the
/// fade's lifecycle, not the thread.
@MainActor
final class SpotlightFadeTests: XCTestCase {
    func testPickThatChangesTheCardFadesOutAndComesBack() throws {
        let model = SpeedModel()
        let screen = try HostedScreen(model: model)

        model.picking = 1
        screen.run(0.5)
        XCTAssertTrue(screen.labels().contains("Speed 3"), "the spotlight never showed its options")

        // A pick: the checked row moves and the spotlight closes, together.
        for speed in [3, 2, 4] {
            model.speed = speed
            model.picking = nil
            screen.run(0.03)
            XCTAssertFalse(screen.labels().contains("Speed 3"), "the fading card is still in VoiceOver")
            screen.run(0.6)
            XCTAssertFalse(screen.labels().contains("Speed 3"), "the faded card is still in the tree")

            model.picking = 1
            screen.run(0.5)
            XCTAssertEqual(screen.selected(), "Speed \(speed)", "the card shows the wrong pick")
        }
    }
}

@MainActor @Observable
private final class SpeedModel {
    var speed = 1
    var picking: Int?
}

/// A scene root with a picker spotlight, like a playback-speed control's.
private struct SpeedScreen: View {
    let model: SpeedModel

    var body: some View {
        @Bindable var model = model
        Color.clear
            .imSpotlight(item: $model.picking, title: { _ in "Speed" }) { _ in
                SpeedOptions(model: model)
            }
    }
}

/// The options read the model themselves, so a pick re-draws the outgoing
/// card while it fades.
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
    }
}

/// `SpeedScreen` in swift-snapshot-testing's off-screen window, kept there
/// (the `CardStackMotionTests` technique).
@MainActor
private final class HostedScreen {
    private let host: WindowKeepingHost<SpeedScreen>

    init(model: SpeedModel) throws {
        host = WindowKeepingHost(rootView: SpeedScreen(model: model))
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
