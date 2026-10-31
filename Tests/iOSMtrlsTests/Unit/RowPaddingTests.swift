import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `.imRowPadding()` is the one row recipe: custom content padded with it
/// matches a picker row's height and text inset, every library row (list
/// rows, labeled content, text inputs) lands on the same height and inset,
/// and the recipe follows token overrides.
@MainActor
final class RowPaddingTests: XCTestCase {
    private let width: CGFloat = 402
    private let space = NamedCoordinateSpace.named("row")

    /// A one-line custom row is exactly as tall and as wide as a menu-picker
    /// row, and its text starts at the picker label's inset.
    func testMatchesPickerRowHeightAndInset() {
        let custom = geometry {
            Text("Project Atlas")
                .font(.headline)
                .recordFrame(into: $0, id: 0, in: space)
                .imRowPadding()
        }
        let picker = geometry { recorder in
            IMMenuPicker(selection: .constant(1), options: [1, 2], display: { "\($0)" }) {
                Text("Padding")
                    .recordFrame(into: recorder, id: 0, in: space)
            }
        }

        XCTAssertEqual(custom.size, picker.size)
        XCTAssertEqual(custom.size, CGSize(width: width, height: IMTheme.rowMinHeight))
        XCTAssertEqual(custom.textX, picker.textX, accuracy: 0.01)
        XCTAssertEqual(custom.textX, IMTheme.Spacing.lg, accuracy: 0.01)
    }

    /// The universal row: one- and two-line list rows, a labeled-content row,
    /// and a text field are all exactly `rowMinHeight` (64) tall at the default
    /// text size.
    func testEveryRowIsTheUniversalHeight() {
        let oneLine = geometry { _ in IMListRow(title: "Account") }
        let twoLine = geometry { _ in IMListRow(title: "Notifications", subtitle: "Alerts and sounds") }
        let labeled = geometry { _ in
            LabeledContent("Plan", value: "Pro")
                .labeledContentStyle(.imRow)
        }
        let field = hostedTextField()

        for (name, size) in [
            ("one-line list row", oneLine.size),
            ("two-line list row", twoLine.size),
            ("labeled content", labeled.size),
            ("text field", field.size),
        ] {
            XCTAssertEqual(size, CGSize(width: width, height: IMTheme.rowMinHeight), name)
        }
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
        let field = hostedTextField()

        XCTAssertEqual(IMTheme.Spacing.lg, 16)
        XCTAssertEqual(listRow.textX, IMTheme.Spacing.lg, accuracy: 0.01, "list row")
        XCTAssertEqual(labeled.textX, IMTheme.Spacing.lg, accuracy: 0.01, "labeled content")
        XCTAssertEqual(field.textX, IMTheme.Spacing.lg, accuracy: 0.01, "text field")
    }

    /// Content taller than the minimum grows the row by the vertical inset.
    func testTallContentAddsVerticalInset() {
        let content = geometry { _ in tallContent }
        let padded = geometry { _ in tallContent.imRowPadding() }
        XCTAssertEqual(padded.size.height, content.size.height + 2 * IMTheme.Spacing.md, accuracy: 0.01)
    }

    /// The insets come from the inherited token set.
    func testFollowsSpacingTokens() {
        let row = geometry { recorder in
            Text("Project Atlas")
                .recordFrame(into: recorder, id: 0, in: space)
                .imRowPadding()
                .imTokens { $0.spacing.lg = 30 }
        }
        XCTAssertEqual(row.textX, 30, accuracy: 0.01)
    }

    // MARK: Helpers

    private var tallContent: some View {
        Color.clear.frame(width: 10, height: 100)
    }

    private func geometry<V: View>(
        @ViewBuilder _ content: (GeometryRecorder) -> V
    ) -> (size: CGSize, textX: CGFloat) {
        let recorder = GeometryRecorder()
        let view = content(recorder)
            .recordSize(into: recorder)
            .coordinateSpace(space)
        performLayout(of: view, width: width)
        guard let size = recorder.size else {
            XCTFail("view was never laid out")
            return (.zero, 0)
        }
        return (size, recorder.frames[0]?.minX ?? -1)
    }

    /// Lays out an `IMTextField` in an off-screen window — its `UITextField`
    /// bridge doesn't lay out under `ImageRenderer` — and returns the field's
    /// size and the `UITextField`'s leading edge, where its text starts.
    private func hostedTextField() -> (size: CGSize, textX: CGFloat) {
        let recorder = GeometryRecorder()
        let host = UIHostingController(rootView:
            IMTextField(text: .constant("Project Atlas"), placeholder: "Title")
                .recordSize(into: recorder)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea()
        )
        let window = UIWindow()
        window.frame = CGRect(x: 0, y: 0, width: width, height: 400)
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        host.view.frame = window.bounds
        host.view.layoutIfNeeded()

        guard let size = recorder.size, let textField = host.view.firstSubview(of: UITextField.self) else {
            XCTFail("text field was never laid out")
            return (.zero, -1)
        }
        return (size, textField.convert(textField.bounds, to: host.view).minX)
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
