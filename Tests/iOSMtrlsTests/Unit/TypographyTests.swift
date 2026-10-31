import SwiftUI
import XCTest
@testable import iOSMtrls

/// The typography roles: the `IMTheme.Typography` defaults are the system
/// text styles the components render, and an `.imTokens` typography override
/// reaches the components that read each role.
@MainActor
final class TypographyTests: XCTestCase {
    // MARK: Defaults

    func testThemeDefaults() {
        XCTAssertEqual(IMTheme.Typography.pageTitle, .title.weight(.bold))
        XCTAssertEqual(IMTheme.Typography.sectionHeader, .callout.weight(.semibold))
        XCTAssertEqual(IMTheme.Typography.rowTitle, .headline)
        XCTAssertEqual(IMTheme.Typography.body, .body)
        XCTAssertEqual(IMTheme.Typography.caption, .caption)
        XCTAssertEqual(IMTheme.Typography.code, .system(.footnote, design: .monospaced))
    }

    func testStandardTypographyEqualsThemeStatics() {
        let typography = IMTokens.standard.typography
        XCTAssertEqual(typography.pageTitle, IMTheme.Typography.pageTitle)
        XCTAssertEqual(typography.sectionHeader, IMTheme.Typography.sectionHeader)
        XCTAssertEqual(typography.rowTitle, IMTheme.Typography.rowTitle)
        XCTAssertEqual(typography.body, IMTheme.Typography.body)
        XCTAssertEqual(typography.caption, IMTheme.Typography.caption)
        XCTAssertEqual(typography.code, IMTheme.Typography.code)
    }

    // MARK: Section header

    /// The section header lays out exactly like a semibold callout line: the
    /// font comes from the role, and the string label adds no tracking.
    func testSectionHeaderRendersAtCalloutSemibold() {
        let header = size(of: IMSectionHeader("Recents").fixedSize())
        let callout = size(of: Text("Recents").font(.callout.weight(.semibold)).fixedSize())
        XCTAssertEqual(header.height, callout.height, accuracy: 0.01)
    }

    func testSectionHeaderFollowsTypographyOverride() {
        let standard = size(of: IMSectionHeader("Recents")).height
        let overridden = size(of: IMSectionHeader("Recents")
            .imTokens { $0.typography.sectionHeader = .system(size: 60) }).height
        XCTAssertGreaterThan(overridden, standard * 2)
    }

    func testFieldLabelFollowsSectionHeaderOverride() {
        let standard = size(of: IMFieldLabel("Title")).height
        let overridden = size(of: IMFieldLabel("Title")
            .imTokens { $0.typography.sectionHeader = .system(size: 60) }).height
        XCTAssertGreaterThan(overridden, standard * 2)
    }

    // MARK: Other roles

    func testPageHeaderFollowsTypographyOverride() {
        let standard = size(of: IMPageHeader("Library")).height
        let overridden = size(of: IMPageHeader("Library")
            .imTokens { $0.typography.pageTitle = .system(size: 80) }).height
        XCTAssertGreaterThan(overridden, standard * 1.5)
    }

    /// `IMListRow` pins its height with a hidden title/subtitle placeholder
    /// that reads the same roles, so a bigger `rowTitle` grows the row.
    func testListRowFollowsRowTitleOverride() {
        let standard = size(of: IMListRow(title: "Storage", subtitle: "82% used")).height
        let overridden = size(of: IMListRow(title: "Storage", subtitle: "82% used")
            .imTokens { $0.typography.rowTitle = .system(size: 60) }).height
        XCTAssertGreaterThan(overridden, standard + 30)
    }

    func testCaptionOverrideReachesTag() {
        let standard = size(of: IMTag("Active")).height
        let overridden = size(of: IMTag("Active")
            .imTokens { $0.typography.caption = .system(size: 60) }).height
        XCTAssertGreaterThan(overridden, standard * 2)
    }

    // MARK: Helpers

    /// Lays `view` out offscreen at the snapshot device width and returns its
    /// size.
    private func size<V: View>(of view: V) -> CGSize {
        let recorder = GeometryRecorder()
        performLayout(of: view.recordSize(into: recorder), width: 402)
        guard let size = recorder.size else {
            XCTFail("view was never laid out")
            return .zero
        }
        return size
    }
}
