import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMTabsBuilder` is array-based — each `IMTab` lifts to a one-element array
/// and blocks concatenate — so `if`, `if`/`else`, `switch`, `for`, and
/// `if #available` compile inside `IMTabs { }` and contribute their tabs in
/// declaration order. Each test is also a compile check for its statement.
@MainActor
final class TabsBuilderTests: XCTestCase {
    private func ids(_ tabs: IMTabs<String>) -> [String] {
        tabs.tabs.map(\.id)
    }

    func testPlainSequenceKeepsDeclarationOrder() {
        let tabs = IMTabs(selection: .constant("posts")) {
            IMTab(id: "posts", label: "Posts") { Text("Posts") }
            IMTab(id: "replies", label: "Replies") { Text("Replies") }
            IMTab(id: "likes", label: "Likes") { Text("Likes") }
        }
        XCTAssertEqual(ids(tabs), ["posts", "replies", "likes"])
    }

    func testConditionalTabAppearsOnlyWhenTrue() {
        for showsDrafts in [true, false] {
            let tabs = IMTabs(selection: .constant("posts")) {
                IMTab(id: "posts", label: "Posts") { Text("Posts") }
                if showsDrafts {
                    IMTab(id: "drafts", label: "Drafts") { Text("Drafts") }
                }
                IMTab(id: "likes", label: "Likes") { Text("Likes") }
            }
            XCTAssertEqual(
                ids(tabs),
                showsDrafts ? ["posts", "drafts", "likes"] : ["posts", "likes"]
            )
        }
    }

    func testIfElseContributesTheTakenBranch() {
        for isOwnProfile in [true, false] {
            let tabs = IMTabs(selection: .constant("posts")) {
                IMTab(id: "posts", label: "Posts") { Text("Posts") }
                if isOwnProfile {
                    IMTab(id: "drafts", label: "Drafts") { Text("Drafts") }
                    IMTab(id: "saved", label: "Saved") { Text("Saved") }
                } else {
                    IMTab(id: "shared", label: "Shared") { Text("Shared") }
                }
            }
            XCTAssertEqual(
                ids(tabs),
                isOwnProfile ? ["posts", "drafts", "saved"] : ["posts", "shared"]
            )
        }
    }

    func testForLoopContributesOneTabPerElement() {
        let sections = ["overview", "activity", "files", "members"]
        let tabs = IMTabs(selection: .constant("overview")) {
            for section in sections {
                IMTab(id: section, label: section.capitalized) { Text(section) }
            }
        }
        XCTAssertEqual(ids(tabs), sections)
        XCTAssertEqual(tabs.tabs.map(\.label), ["Overview", "Activity", "Files", "Members"])
    }

    func testLoopMixesWithFixedAndConditionalTabs() {
        let extras = ["a", "b"]
        let showsLast = false
        let tabs = IMTabs(selection: .constant("first")) {
            IMTab(id: "first", label: "First") { Text("First") }
            for extra in extras {
                IMTab(id: extra, label: extra) { Text(extra) }
            }
            if showsLast {
                IMTab(id: "last", label: "Last") { Text("Last") }
            }
        }
        XCTAssertEqual(ids(tabs), ["first", "a", "b"])
    }

    func testSwitchContributesTheMatchedCase() {
        enum Mode { case reader, editor }
        for mode in [Mode.reader, .editor] {
            let tabs = IMTabs(selection: .constant("read")) {
                switch mode {
                case .reader:
                    IMTab(id: "read", label: "Read") { Text("Read") }
                case .editor:
                    IMTab(id: "read", label: "Read") { Text("Read") }
                    IMTab(id: "edit", label: "Edit") { Text("Edit") }
                }
            }
            XCTAssertEqual(ids(tabs), mode == .reader ? ["read"] : ["read", "edit"])
        }
    }

    func testAvailabilityCheckPassesTabsThrough() {
        // 26.1 sits above the package's iOS 26 floor, so the check is real
        // (no "always true" warning); the expectation follows the runtime.
        let tabs = IMTabs(selection: .constant("posts")) {
            IMTab(id: "posts", label: "Posts") { Text("Posts") }
            if #available(iOS 26.1, *) {
                IMTab(id: "new", label: "New") { Text("New") }
            }
        }
        let expected: [String]
        if #available(iOS 26.1, *) {
            expected = ["posts", "new"]
        } else {
            expected = ["posts"]
        }
        XCTAssertEqual(ids(tabs), expected)
    }
}
