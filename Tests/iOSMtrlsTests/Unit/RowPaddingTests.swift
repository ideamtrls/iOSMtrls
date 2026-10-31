import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `.imRowPadding()` is the one row recipe: every row (custom content, list
/// rows, labeled content, text inputs, picker rows) keeps
/// `IMTheme.rowVerticalPadding` (22) above and below its content and starts
/// its text at the same 16 pt inset, so one line of title text makes a 64 pt
/// row and taller content — a second line, a control — makes a taller row.
@MainActor
final class RowPaddingTests: XCTestCase {
    private let width: CGFloat = 402
    private let space = NamedCoordinateSpace.named("row")

    /// Custom content gets 22 pt above and below and 16 pt at the leading
    /// side, spanning the full width; one line of title text makes a 64 pt
    /// row.
    func testPadsTextOnEveryEdge() {
        let row = geometry {
            Text("Project Atlas")
                .font(.headline)
                .recordFrame(into: $0, id: 0, in: space)
                .imRowPadding()
        }

        XCTAssertEqual(row.size.width, width)
        // One headline line is 20.3 pt, so the row is 64.3 pt on device; the
        // 1x offscreen render rounds the line up to 21, so allow a point.
        XCTAssertEqual(row.size.height, 64, accuracy: 1)
        assertTextPadding(row, "custom row")
        XCTAssertEqual(row.text.minX, IMTheme.Spacing.lg, accuracy: 0.01)
    }

    /// One- and two-line list rows and a labeled-content row keep the same
    /// space above and below their text, so a one-line row is shorter than a
    /// two-line row.
    func testRowsPadTheirText() {
        let oneLine = geometry { recorder in
            IMListRow(leading: { EmptyView() }, trailing: { EmptyView() }) {
                Text("Account")
                    .font(.headline)
                    .recordFrame(into: recorder, id: 0, in: space)
            }
        }
        let twoLine = geometry { recorder in
            IMListRow(leading: { EmptyView() }, trailing: { EmptyView() }) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Notifications").font(.headline)
                    Text("Alerts and sounds").font(.caption)
                }
                .recordFrame(into: recorder, id: 0, in: space)
            }
        }
        let labeled = geometry { recorder in
            LabeledContent {
                Text("Pro")
            } label: {
                Text("Plan")
                    .recordFrame(into: recorder, id: 0, in: space)
            }
            .labeledContentStyle(.imRow)
        }

        assertTextPadding(oneLine, "one-line list row")
        assertTextPadding(twoLine, "two-line list row")
        assertTextPadding(labeled, "labeled content")
        XCTAssertGreaterThan(twoLine.size.height, oneLine.size.height)
    }

    /// A picker row pads its tallest content: a menu picker (text on both
    /// sides) is a one-line text row, and a row whose control is taller than
    /// its label (a stepper's buttons, a switch) is taller than a text row,
    /// with the label centered.
    func testControlRowsPadTheirTallestContent() {
        let text = geometry { _ in
            Text("Padding").font(.headline).imRowPadding()
        }
        let menu = geometry { recorder in
            IMMenuPicker(selection: .constant(1), options: [1, 2], display: { "\($0)" }) {
                Text("Padding")
                    .recordFrame(into: recorder, id: 0, in: space)
            }
        }
        let stepper = geometry { recorder in
            IMStepper(value: .constant(2), in: 0...9) {
                Text("Guests")
                    .recordFrame(into: recorder, id: 0, in: space)
            }
        }
        let toggle = geometry { _ in
            Toggle("Wi-Fi", isOn: .constant(true)).toggleStyle(.imRow)
        }

        assertTextPadding(menu, "menu picker")
        XCTAssertEqual(menu.size, text.size)
        XCTAssertEqual(menu.text.minX, IMTheme.Spacing.lg, accuracy: 0.01)
        XCTAssertGreaterThan(stepper.size.height, text.size.height)
        XCTAssertEqual(stepper.text.midY, stepper.size.height / 2, accuracy: 0.5)
        XCTAssertGreaterThan(toggle.size.height, text.size.height)
    }

    /// A text field keeps 22 pt above and below the `UITextField` and starts
    /// it at the 16 pt inset.
    func testTextFieldPadsItsText() {
        let field = hostedTextField()
        assertTextPadding(field, "text field")
        XCTAssertEqual(field.text.minX, IMTheme.Spacing.lg, accuracy: 0.01)
    }

    /// Every row's text starts at the row recipe's 16 pt side inset.
    func testEveryRowTextStartsAtTheRowInset() {
        let listRow = geometry { recorder in
            IMListRow(leading: { EmptyView() }, trailing: { EmptyView() }) {
                Text("Account")
                    .recordFrame(into: recorder, id: 0, in: space)
            }
        }
        let labeled = geometry { recorder in
            LabeledContent {
                Text("Pro")
            } label: {
                Text("Plan")
                    .recordFrame(into: recorder, id: 0, in: space)
            }
            .labeledContentStyle(.imRow)
        }

        XCTAssertEqual(IMTheme.Spacing.lg, 16)
        XCTAssertEqual(listRow.text.minX, IMTheme.Spacing.lg, accuracy: 0.01, "list row")
        XCTAssertEqual(labeled.text.minX, IMTheme.Spacing.lg, accuracy: 0.01, "labeled content")
    }

    /// Tall content grows the row by exactly the vertical inset.
    func testTallContentAddsVerticalInset() {
        let content = geometry { _ in tallContent }
        let padded = geometry { _ in tallContent.imRowPadding() }
        XCTAssertEqual(padded.size.height, content.size.height + 2 * IMTheme.rowVerticalPadding, accuracy: 0.01)
    }

    /// The side inset comes from the inherited token set; the top and bottom
    /// padding is fixed.
    func testFollowsSpacingTokens() {
        let row = geometry { recorder in
            Text("Project Atlas")
                .recordFrame(into: recorder, id: 0, in: space)
                .imRowPadding()
                .imTokens {
                    $0.spacing.lg = 30
                    $0.spacing.md = 20
                }
        }
        XCTAssertEqual(row.text.minX, 30, accuracy: 0.01)
        XCTAssertEqual(row.text.minY, IMTheme.rowVerticalPadding, accuracy: 0.01)
    }

    // MARK: Helpers

    private var tallContent: some View {
        Color.clear.frame(width: 10, height: 100)
    }

    /// The text frame sits `IMTheme.rowVerticalPadding` (22) below the row's
    /// top edge and above its bottom edge.
    private func assertTextPadding(
        _ row: (size: CGSize, text: CGRect),
        _ name: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(row.text.minY, IMTheme.rowVerticalPadding, accuracy: 0.01, "\(name) top", file: file, line: line)
        XCTAssertEqual(row.size.height - row.text.maxY, IMTheme.rowVerticalPadding, accuracy: 0.01, "\(name) bottom", file: file, line: line)
    }

    private func geometry<V: View>(
        @ViewBuilder _ content: (GeometryRecorder) -> V
    ) -> (size: CGSize, text: CGRect) {
        let recorder = GeometryRecorder()
        let view = content(recorder)
            .recordSize(into: recorder)
            .coordinateSpace(space)
        performLayout(of: view, width: width)
        guard let size = recorder.size else {
            XCTFail("view was never laid out")
            return (.zero, .null)
        }
        return (size, recorder.frames[0] ?? .null)
    }

    /// Lays out an `IMTextField` in a window — its `UITextField` bridge
    /// doesn't lay out under `ImageRenderer`, nor in a view with no window —
    /// and returns the field's size and the `UITextField`'s frame, where its
    /// text sits. The tests run hostless, with no `UIWindowScene` for a
    /// `UIWindow(windowScene:)`, so the window is swift-snapshot-testing's.
    private func hostedTextField() -> (size: CGSize, text: CGRect) {
        let recorder = GeometryRecorder()
        let host = UIHostingController(rootView:
            IMTextField(text: .constant("Project Atlas"), placeholder: "Title")
                .recordSize(into: recorder)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea()
        )
        // Render it once through the snapshot harness's own off-screen
        // window — the one every snapshot test draws in — and read the
        // geometry it leaves behind.
        let laidOut = expectation(description: "text field laid out")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in laidOut.fulfill() }
        wait(for: [laidOut], timeout: 10)

        guard let size = recorder.size, let textField = host.view.firstSubview(of: UITextField.self) else {
            XCTFail("text field was never laid out")
            return (.zero, .null)
        }
        return (size, textField.convert(textField.bounds, to: host.view))
    }
}

private extension UIView {
    func firstSubview<T: UIView>(of type: T.Type) -> T? {
        for subview in subviews {
            if let match = subview as? T ?? subview.firstSubview(of: type) { return match }
        }
        return nil
    }
}
