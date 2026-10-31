import XCTest
@testable import iOSMtrls

/// `IMAvatar`'s initials extraction and djb2-derived fallback hue. Expected
/// hues come from an independent djb2 implementation (UInt64, wrapping):
/// `hash = hash * 33 + scalar`, seeded at 5381, then `hash % 360 / 360`.
@MainActor
final class AvatarTests: XCTestCase {
    // MARK: Initials

    func testInitialsTakeFirstLetterOfFirstTwoWords() {
        XCTAssertEqual(IMAvatar.extractInitials("Christopher Knight"), "CK")
        XCTAssertEqual(IMAvatar.extractInitials("Jane Doe"), "JD")
        XCTAssertEqual(IMAvatar.extractInitials("Ada King Lovelace"), "AK")
    }

    func testSingleWordGivesOneInitial() {
        XCTAssertEqual(IMAvatar.extractInitials("Jane"), "J")
    }

    func testInitialsAreUppercased() {
        XCTAssertEqual(IMAvatar.extractInitials("jane doe"), "JD")
        XCTAssertEqual(IMAvatar.extractInitials("\u{E9}lodie durand"), "\u{C9}D")
    }

    func testAnyWhitespaceSeparatesWords() {
        XCTAssertEqual(IMAvatar.extractInitials("  jane   doe  "), "JD")
        XCTAssertEqual(IMAvatar.extractInitials("jane\tdoe"), "JD")
        XCTAssertEqual(IMAvatar.extractInitials("jane\ndoe"), "JD")
    }

    func testMissingOrBlankNameGivesNoInitials() {
        XCTAssertEqual(IMAvatar.extractInitials(nil), "")
        XCTAssertEqual(IMAvatar.extractInitials(""), "")
        XCTAssertEqual(IMAvatar.extractInitials("   "), "")
    }

    func testInitialsKeepWholeGraphemes() {
        XCTAssertEqual(IMAvatar.extractInitials("\u{1F642} Smile"), "\u{1F642}S")
    }

    // MARK: Hue (djb2)

    func testHueMatchesReferenceDJB2() {
        XCTAssertEqual(IMAvatar.hue(for: ""), 341.0 / 360.0)
        XCTAssertEqual(IMAvatar.hue(for: "A"), 158.0 / 360.0)
        XCTAssertEqual(IMAvatar.hue(for: "Jane Doe"), 83.0 / 360.0)
        XCTAssertEqual(IMAvatar.hue(for: "Christopher Knight"), 45.0 / 360.0)
    }

    func testHueHashesUnicodeScalars() {
        XCTAssertEqual(IMAvatar.hue(for: "Zo\u{EB} Salda\u{F1}a"), 104.0 / 360.0)
    }

    func testHueWrapsOnOverflowInsteadOfTrapping() {
        XCTAssertEqual(IMAvatar.hue(for: String(repeating: "z", count: 64)), 45.0 / 360.0)
    }

    func testHueIsStableAndInUnitRange() {
        for name in ["", "A", "Jane Doe", "Christopher Knight", String(repeating: "x", count: 500)] {
            let hue = IMAvatar.hue(for: name)
            XCTAssertEqual(hue, IMAvatar.hue(for: name))
            XCTAssertGreaterThanOrEqual(hue, 0)
            XCTAssertLessThan(hue, 1)
        }
    }

    func testSizePresetDiameters() {
        XCTAssertEqual(IMAvatar.Size.sm.diameter, 32)
        XCTAssertEqual(IMAvatar.Size.md.diameter, 44)
        XCTAssertEqual(IMAvatar.Size.lg.diameter, 64)
    }
}
