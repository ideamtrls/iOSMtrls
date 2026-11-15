import SwiftUI
import XCTest
@testable import iOSMtrls

/// `IMTokens`: defaults mirror the `IMTheme` statics, the environment default
/// is `.standard`, `.imTokens` overrides reach descendants (and compose), and
/// the small policy helpers that read tokens resolve correctly.
@MainActor
final class TokensTests: XCTestCase {
    // MARK: Defaults

    func testStandardEqualsThemeStatics() {
        assertMatchesTheme(IMTokens.standard)
    }

    func testDefaultInitEqualsThemeStatics() {
        assertMatchesTheme(IMTokens())
    }

    func testEnvironmentDefaultIsStandard() {
        assertMatchesTheme(EnvironmentValues().imTokens)
    }

    func testSurfaceFillDefaultsToSolid() {
        XCTAssertEqual(IMTokens.standard.surfaceFill, .solid)
        XCTAssertEqual(IMTokens().surfaceFill, .solid)
        XCTAssertEqual(EnvironmentValues().imTokens.surfaceFill, .solid)
    }

    // MARK: Environment overrides

    func testTransformOverrideReachesDescendants() {
        let seen = tokens(seenBy: { reader in
            reader.imTokens { $0.semantic.info = .teal }
        })
        XCTAssertEqual(seen.semantic.info, .teal)
        // Everything the transform didn't touch is still standard.
        XCTAssertEqual(seen.semantic.success, IMTheme.Semantic.success)
        XCTAssertEqual(seen.spacing.lg, IMTheme.Spacing.lg)
        XCTAssertEqual(seen.motion.snapSpring, IMTheme.Motion.snapSpring)
        XCTAssertEqual(seen.typography, IMTokens.Typography())
    }

    func testTypographyOverrideReachesDescendants() {
        let seen = tokens(seenBy: { reader in
            reader.imTokens { $0.typography.sectionHeader = .largeTitle }
        })
        XCTAssertEqual(seen.typography.sectionHeader, .largeTitle)
        XCTAssertEqual(seen.typography.rowTitle, IMTheme.Typography.rowTitle)
    }

    func testSurfaceFillOverrideReachesDescendants() {
        let seen = tokens(seenBy: { reader in reader.imTokens { $0.surfaceFill = .frosted } })
        XCTAssertEqual(seen.surfaceFill, .frosted)
        XCTAssertEqual(seen.spacing.lg, IMTheme.Spacing.lg)
    }

    func testNestedTransformsCompose() {
        let seen = tokens(seenBy: { reader in
            reader
                .imTokens { $0.semantic.info = .teal }   // inner
                .imTokens { $0.spacing.lg = 20 }         // outer
        })
        XCTAssertEqual(seen.semantic.info, .teal)
        XCTAssertEqual(seen.spacing.lg, 20)
    }

    func testInnerTransformWinsOverOuter() {
        let seen = tokens(seenBy: { reader in
            reader
                .imTokens { $0.radius.md = 3 }    // inner
                .imTokens { $0.radius.md = 30 }   // outer
        })
        XCTAssertEqual(seen.radius.md, 3)
    }

    func testWholeSetOverrideReplacesTokens() {
        var brand = IMTokens.standard
        brand.radius = .init(sm: 4, md: 6, lg: 10)
        brand.motion.dismissThreshold = 99
        let seen = tokens(seenBy: { reader in reader.imTokens(brand) })
        XCTAssertEqual(seen.radius.sm, 4)
        XCTAssertEqual(seen.radius.md, 6)
        XCTAssertEqual(seen.radius.lg, 10)
        XCTAssertEqual(seen.motion.dismissThreshold, 99)
    }

    func testTransformStartsFromInheritedSet() {
        var brand = IMTokens.standard
        brand.spacing.xl = 40
        let seen = tokens(seenBy: { reader in
            reader
                .imTokens { $0.semantic.warning = .pink }
                .imTokens(brand)
        })
        XCTAssertEqual(seen.spacing.xl, 40)
        XCTAssertEqual(seen.semantic.warning, .pink)
    }

    // MARK: Derived insets

    func testDerivedInsetsFollowTheTokenSet() {
        var custom = IMTokens.standard
        custom.spacing = .init(xs: 1, sm: 2, md: 3, lg: 5, xl: 8, xxl: 13)
        // Rows follow the side spacing; their top and bottom padding is fixed.
        XCTAssertEqual(custom.rowInsets, EdgeInsets(top: 22, leading: 5, bottom: 22, trailing: 5))
        XCTAssertEqual(custom.blockInsets, EdgeInsets(top: 5, leading: 5, bottom: 5, trailing: 5))
        // The title bar is fixed chrome: no spacing override moves it.
        XCTAssertEqual(custom.titleBarInsets, EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14))
    }

    func testStaticInsetsAreTheStandardSetsInsets() {
        XCTAssertEqual(EdgeInsets.imRow, IMTokens.standard.rowInsets)
        XCTAssertEqual(EdgeInsets.imBlock, IMTokens.standard.blockInsets)
        XCTAssertEqual(EdgeInsets.imTitleBar, IMTokens.standard.titleBarInsets)
        XCTAssertEqual(EdgeInsets.imRow, EdgeInsets(top: 22, leading: 16, bottom: 22, trailing: 16))
        XCTAssertEqual(EdgeInsets.imTitleBar, EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14))
    }

    // MARK: Reduce Motion resolvers

    func testResolvedSoftensToOverlayFadeUnderReduceMotion() {
        var motion = IMTokens.Motion()
        motion.overlayFade = .linear(duration: 0.5)
        let full = Animation.spring(response: 0.2, dampingFraction: 0.5)
        XCTAssertEqual(motion.resolved(full, reduceMotion: false), full)
        XCTAssertEqual(motion.resolved(full, reduceMotion: true), .linear(duration: 0.5))
    }

    func testResolvedOrNilDropsAnimationUnderReduceMotion() {
        let motion = IMTokens.Motion()
        let full = Animation.spring(response: 0.2, dampingFraction: 0.5)
        XCTAssertEqual(motion.resolvedOrNil(full, reduceMotion: false), full)
        XCTAssertNil(motion.resolvedOrNil(full, reduceMotion: true))
    }

    // MARK: Semantic axis

    func testSemanticColorReadsTheGivenTokenSet() {
        let custom = IMTokens.Semantic(info: .teal, success: .mint, warning: .pink, destructive: .purple)
        XCTAssertEqual(IMSemantic.info.color(custom), .teal)
        XCTAssertEqual(IMSemantic.success.color(custom), .mint)
        XCTAssertEqual(IMSemantic.warning.color(custom), .pink)
        XCTAssertEqual(IMSemantic.destructive.color(custom), .purple)
    }

    func testSemanticGlyphs() {
        XCTAssertEqual(IMSemantic.info.systemImage, "info.circle.fill")
        XCTAssertEqual(IMSemantic.success.systemImage, "checkmark.circle.fill")
        XCTAssertEqual(IMSemantic.warning.systemImage, "exclamationmark.triangle.fill")
        XCTAssertEqual(IMSemantic.destructive.systemImage, "xmark.octagon.fill")
    }

    // MARK: Control foreground cascade

    func testControlForegroundPrecedence() {
        var tokens = IMTokens.standard
        tokens.semantic.destructive = .purple
        func painted(_ style: some ShapeStyle) -> [Int] { renderedColor(of: style, tokens: tokens) }
        // Disabled beats every role.
        XCTAssertEqual(painted(IMTheme.controlForeground(enabled: false, role: .destructive)), painted(IMTheme.Icon.disabled))
        XCTAssertEqual(painted(IMTheme.controlForeground(enabled: false, role: nil)), painted(IMTheme.Icon.disabled))
        // Destructive reads the overridable token, not the static.
        XCTAssertEqual(painted(IMTheme.controlForeground(enabled: true, role: .destructive)), painted(Color.purple))
        // Everything else is primary text.
        XCTAssertEqual(painted(IMTheme.controlForeground(enabled: true, role: nil)), painted(Color.primary))
        XCTAssertEqual(painted(IMTheme.controlForeground(enabled: true, role: .cancel)), painted(Color.primary))
    }

    // MARK: Overlay coordination

    func testOverlayActivePreferenceORsReports() {
        XCTAssertFalse(IMOverlayActivePreferenceKey.defaultValue)
        for (current, next, expected) in [(false, false, false), (false, true, true), (true, false, true), (true, true, true)] {
            var value = current
            IMOverlayActivePreferenceKey.reduce(value: &value) { next }
            XCTAssertEqual(value, expected, "\(current) || \(next)")
        }
    }

    // MARK: Helpers

    /// Lays out `wrap(reader)` offscreen and returns the tokens the reader saw.
    private func tokens<V: View>(seenBy wrap: (TokenReader) -> V) -> IMTokens {
        let box = TokenBox()
        performLayout(of: wrap(TokenReader(box: box)), width: 100)
        guard let seen = box.tokens else {
            XCTFail("token reader was never evaluated")
            return .standard
        }
        return seen
    }

    private func assertMatchesTheme(_ tokens: IMTokens, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(tokens.semantic.info, IMTheme.Semantic.info, file: file, line: line)
        XCTAssertEqual(tokens.semantic.success, IMTheme.Semantic.success, file: file, line: line)
        XCTAssertEqual(tokens.semantic.warning, IMTheme.Semantic.warning, file: file, line: line)
        XCTAssertEqual(tokens.semantic.destructive, IMTheme.Semantic.destructive, file: file, line: line)

        XCTAssertEqual(tokens.spacing.xs, IMTheme.Spacing.xs, file: file, line: line)
        XCTAssertEqual(tokens.spacing.sm, IMTheme.Spacing.sm, file: file, line: line)
        XCTAssertEqual(tokens.spacing.md, IMTheme.Spacing.md, file: file, line: line)
        XCTAssertEqual(tokens.spacing.lg, IMTheme.Spacing.lg, file: file, line: line)
        XCTAssertEqual(tokens.spacing.xl, IMTheme.Spacing.xl, file: file, line: line)
        XCTAssertEqual(tokens.spacing.xxl, IMTheme.Spacing.xxl, file: file, line: line)

        XCTAssertEqual(tokens.radius.sm, IMTheme.Radius.sm, file: file, line: line)
        XCTAssertEqual(tokens.radius.md, IMTheme.Radius.md, file: file, line: line)
        XCTAssertEqual(tokens.radius.lg, IMTheme.Radius.lg, file: file, line: line)

        XCTAssertEqual(tokens.typography.pageTitle, IMTheme.Typography.pageTitle, file: file, line: line)
        XCTAssertEqual(tokens.typography.sectionHeader, IMTheme.Typography.sectionHeader, file: file, line: line)
        XCTAssertEqual(tokens.typography.rowTitle, IMTheme.Typography.rowTitle, file: file, line: line)
        XCTAssertEqual(tokens.typography.body, IMTheme.Typography.body, file: file, line: line)
        XCTAssertEqual(tokens.typography.caption, IMTheme.Typography.caption, file: file, line: line)
        XCTAssertEqual(tokens.typography.code, IMTheme.Typography.code, file: file, line: line)

        XCTAssertEqual(tokens.motion.snapSpring, IMTheme.Motion.snapSpring, file: file, line: line)
        XCTAssertEqual(tokens.motion.presentSpring, IMTheme.Motion.presentSpring, file: file, line: line)
        XCTAssertEqual(tokens.motion.modalSpring, IMTheme.Motion.modalSpring, file: file, line: line)
        XCTAssertEqual(tokens.motion.overlayFade, IMTheme.Motion.overlayFade, file: file, line: line)
        XCTAssertEqual(tokens.motion.pressFade, IMTheme.Motion.pressFade, file: file, line: line)
        XCTAssertEqual(tokens.motion.selectionFade, IMTheme.Motion.selectionFade, file: file, line: line)
        XCTAssertEqual(tokens.motion.dismissThreshold, IMTheme.Motion.dismissThreshold, file: file, line: line)
        XCTAssertEqual(tokens.motion.dismissThresholdCompact, IMTheme.Motion.dismissThresholdCompact, file: file, line: line)
    }
}

@MainActor
private final class TokenBox {
    var tokens: IMTokens?
}

/// Captures the `\.imTokens` value in effect where it is placed.
private struct TokenReader: View {
    let box: TokenBox
    @Environment(\.imTokens) private var tokens

    var body: some View {
        let _ = box.tokens = tokens
        Color.clear.frame(width: 1, height: 1)
    }
}
