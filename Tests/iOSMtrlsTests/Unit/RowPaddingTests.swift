import SwiftUI
import XCTest
@testable import iOSMtrls

/// `.imRowPadding()` is the library row rhythm: custom content padded with it
/// matches a picker row's height and text inset, and follows token overrides.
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
}
