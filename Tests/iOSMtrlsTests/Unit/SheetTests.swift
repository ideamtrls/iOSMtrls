import SwiftUI
import XCTest
@testable import iOSMtrls

/// Call-shape pins for `.imSheet`'s `title:`: both presentation forms take it
/// after `height:` and before the content builder, and leaving it out (or
/// passing `nil`) still resolves to the untitled sheet. And for
/// `.imDiscardGuard(_:)`, inside either form's content or outside a sheet.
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

    /// Both forms take every surface, `.frosted` included, after `title:`.
    func testFrostedSurfaceResolvesInBothSheetForms() {
        let presented = Text("").imSheet(isPresented: .constant(false), title: "Queue", surface: .frosted) { Text("") }
        let item = Text("").imSheet(item: .constant(SampleItem?.none), height: .content, title: "Info", surface: .frosted) { item in
            Text(item.title)
        }
        XCTAssertNotNil(presented)
        XCTAssertNotNil(item)
    }

    /// The opaque surfaces paint a color; glass paints none and takes the
    /// frosted recipe instead.
    func testOnlyFrostedSurfaceIsGlass() {
        XCTAssertNotNil(IMSheetSurface.primary.color)
        XCTAssertNotNil(IMSheetSurface.page.color)
        XCTAssertNil(IMSheetSurface.frosted.color)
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
