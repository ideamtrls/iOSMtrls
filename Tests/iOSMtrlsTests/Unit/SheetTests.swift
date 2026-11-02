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
