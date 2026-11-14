import SwiftUI
import XCTest
@testable import iOSMtrls

/// Compile-level checks for the single-trailing-closure call shapes of
/// `IMListRow`, `IMToolbar`, `IMSlider`, and `IMSection`'s title and
/// `header:` forms. Their leading-only conveniences are
/// `@_disfavoredOverload`, so a lone unlabeled closure fills the **trailing**
/// slot (the accessory edge, like `LabeledContent`) instead of being
/// ambiguous, while the labeled `leading:` / `trailing:` forms still pick their
/// own slot. `IMReorderableRowList`'s defaulted `actions:` closure sits ahead
/// of `content:`, so a lone trailing closure skips it and builds the rows. A
/// regression in the overload set stops this file compiling; the type
/// assertions pin which slot each closure landed in. Every value is built
/// without a contextual type so overload resolution alone decides.
@MainActor
final class TrailingClosureSlotTests: XCTestCase {
    // MARK: IMSection

    /// A lone trailing closure after a title is the content; the `header:`
    /// form takes the content first and the header after, like `Section`.
    func testSectionTitleAndHeaderForms() {
        let titled = IMSection("Albums", style: .rows) { Text("Row") }
        XCTAssertTrue(type(of: titled) == IMSection<IMSectionHeaderStringLabel, Text>.self)
        let labeled = IMSection(style: .rows) {
            Text("Row")
        } header: {
            Label("Albums", systemImage: "square.stack")
        }
        XCTAssertTrue(type(of: labeled) == IMSection<Label<Text, Image>, Text>.self)
    }

    // MARK: IMListRow

    func testListRowLoneClosureIsTrailing() {
        let row = IMListRow(title: "Storage") { Text("82%") }
        XCTAssertTrue(type(of: row) == IMListRow<EmptyView, Text, IMListRowStringLabel>.self)
    }

    func testListRowLoneClosureAfterConfigIsTrailing() {
        let row = IMListRow(title: "Storage", subtitle: "Cache", isSelected: true, showsChevron: true) {
            Text("82%")
        }
        XCTAssertTrue(type(of: row) == IMListRow<EmptyView, Text, IMListRowStringLabel>.self)
    }

    func testListRowLabeledLeadingFillsLeading() {
        let row = IMListRow(title: "Account", leading: { Image(systemName: "person") })
        XCTAssertTrue(type(of: row) == IMListRow<Image, EmptyView, IMListRowStringLabel>.self)
    }

    func testListRowLabeledTrailingFillsTrailing() {
        let row = IMListRow(title: "Storage", trailing: { Text("82%") })
        XCTAssertTrue(type(of: row) == IMListRow<EmptyView, Text, IMListRowStringLabel>.self)
    }

    func testListRowBothEdges() {
        let row = IMListRow(title: "Storage") {
            Image(systemName: "internaldrive")
        } trailing: {
            Text("82%")
        }
        XCTAssertTrue(type(of: row) == IMListRow<Image, Text, IMListRowStringLabel>.self)
    }

    // MARK: IMToolbar

    func testToolbarLoneClosureIsTrailing() {
        let bar = IMToolbar { Text("Edit") }
        XCTAssertTrue(type(of: bar) == IMToolbar<EmptyView, Text, EmptyView>.self)
    }

    func testTitledToolbarLoneClosureIsTrailing() {
        let bar = IMToolbar(title: "Inbox") { Text("Edit") }
        XCTAssertTrue(type(of: bar) == IMToolbar<EmptyView, Text, Text>.self)
    }

    func testToolbarLabeledLeadingFillsLeading() {
        let bar = IMToolbar(leading: { Text("Back") })
        XCTAssertTrue(type(of: bar) == IMToolbar<Text, EmptyView, EmptyView>.self)
    }

    func testTitledToolbarLabeledLeadingFillsLeading() {
        let bar = IMToolbar(title: "Photos", leading: { Text("Back") })
        XCTAssertTrue(type(of: bar) == IMToolbar<Text, EmptyView, Text>.self)
    }

    func testToolbarLabeledTrailingFillsTrailing() {
        let bar = IMToolbar(trailing: { Text("Edit") })
        XCTAssertTrue(type(of: bar) == IMToolbar<EmptyView, Text, EmptyView>.self)

        let titled = IMToolbar(title: "Inbox", trailing: { Text("Edit") })
        XCTAssertTrue(type(of: titled) == IMToolbar<EmptyView, Text, Text>.self)
    }

    func testTitledToolbarBothEdges() {
        let bar = IMToolbar(title: "Inbox") {
            Text("Menu")
        } trailing: {
            Image(systemName: "square.and.pencil")
        }
        XCTAssertTrue(type(of: bar) == IMToolbar<Text, Image, Text>.self)
    }

    // MARK: IMSlider

    func testSliderLoneClosureIsTrailing() {
        let slider = IMSlider(value: .constant(0.5), in: 0...1) { Image(systemName: "speaker.wave.3") }
        XCTAssertTrue(type(of: slider) == IMSlider<EmptyView, Image>.self)
    }

    func testSliderLoneClosureAfterConfigIsTrailing() {
        let slider = IMSlider(value: .constant(0.5), in: 0...1, label: "Volume") { Image(systemName: "speaker.wave.3") }
        XCTAssertTrue(type(of: slider) == IMSlider<EmptyView, Image>.self)
    }

    func testSliderLabeledLeadingStaysLeading() {
        let slider = IMSlider(value: .constant(0.5), in: 0...1, leading: { Image(systemName: "speaker") })
        XCTAssertTrue(type(of: slider) == IMSlider<Image, EmptyView>.self)
    }

    func testSliderLabeledTrailingStaysTrailing() {
        let slider = IMSlider(value: .constant(0.5), in: 0...1, trailing: { Image(systemName: "speaker.wave.3") })
        XCTAssertTrue(type(of: slider) == IMSlider<EmptyView, Image>.self)
    }

    func testSliderLoneClosureAfterEditingCallbackIsTrailing() {
        let slider = IMSlider(value: .constant(0.5), in: 0...1, onEditingChanged: { _ in }) {
            Image(systemName: "speaker.wave.3")
        }
        XCTAssertTrue(type(of: slider) == IMSlider<EmptyView, Image>.self)
    }

    func testSliderLeadingAndTrailingClosuresFillBothSlots() {
        let slider = IMSlider(value: .constant(0.5), in: 0...1) {
            Image(systemName: "speaker")
        } trailing: {
            Image(systemName: "speaker.wave.3")
        }
        XCTAssertTrue(type(of: slider) == IMSlider<Image, Image>.self)
    }

    // MARK: IMReorderableRowList

    func testReorderableRowListLoneClosureIsContent() {
        let list = IMReorderableRowList(.constant(SampleItem.stories)) { Text($0.title) }
        XCTAssertTrue(type(of: list) == IMReorderableRowList<SampleItem, Int, Text>.self)
    }

    func testReorderableRowListTrailingClosureAfterActionsIsContent() {
        let list = IMReorderableRowList(.constant(SampleItem.stories), actions: { story in
            [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) { _ = story }]
        }) { Text($0.title) }
        XCTAssertTrue(type(of: list) == IMReorderableRowList<SampleItem, Int, Text>.self)
    }
}
