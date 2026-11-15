import SwiftUI
import XCTest
@testable import iOSMtrls

/// The art recipe's guarantee, measured on rendered pixels: with the default
/// washes, text on art in the mode's tone — primary, secondary and
/// destructive — holds its contrast over any picture, a white or a black
/// one, and wherever two rows' colors blend; `Frosted.tint` holds on frost
/// over it, and the frosted text colors on the tint laid over that frost;
/// and where there's no art the page color shows exactly.
@MainActor
final class ArtWashTests: XCTestCase {
    /// The art's text colors per tone (`IMArtInk`), as sRGB bytes.
    private static let primary: [ColorScheme: [Int]] = [.light: [0, 0, 0], .dark: [255, 255, 255]]
    private static let secondary: [ColorScheme: [Int]] = [.light: [44, 44, 46], .dark: [209, 209, 214]]
    private static let destructive: [ColorScheme: [Int]] = [.light: [122, 28, 23], .dark: [255, 181, 176]]

    /// Covers whose blends are the hardest on text: the two extremes, and
    /// saturated colors of very different lightness side by side.
    private static let covers: [[Color]] = [
        [.white, .black, .white],
        [.black, .white, .black],
        [Color(red: 0.1, green: 0.2, blue: 0.7), Color(red: 0.95, green: 0.85, blue: 0.2), Color(red: 0.8, green: 0.1, blue: 0.1)],
        [Color(red: 0.05, green: 0.07, blue: 0.2), Color(red: 0.15, green: 0.6, blue: 0.25), Color(red: 0.95, green: 0.7, blue: 0.75)],
    ]

    func testBackdropHoldsTextOverBlackAndWhiteCovers() throws {
        for scheme in [ColorScheme.light, .dark] {
            for cover in [Color.white, .black] {
                let column = try column(of: Color.clear.frame(width: 200, height: 400).imArtBackdrop { cover }, scheme)
                let worst = worstContrast(column, scheme)
                XCTAssertGreaterThanOrEqual(worst.primary, 8.5, "\(scheme) \(cover)")
                XCTAssertGreaterThanOrEqual(worst.secondary, 5.5, "\(scheme) \(cover)")
                XCTAssertGreaterThanOrEqual(worst.destructive, 4.7, "\(scheme) \(cover)")
                print("ART-WASH backdrop \(scheme) \(cover): primary \(worst.primary) secondary \(worst.secondary) destructive \(worst.destructive)")
            }
        }
    }

    /// One wash lands over the blended bands, so the blends hold as well as
    /// the bands do.
    func testArtRowsHoldTextWhereBandsBlend() throws {
        for scheme in [ColorScheme.light, .dark] {
            var worstPrimary = Double.infinity, worstSecondary = Double.infinity
            for covers in Self.covers {
                let rows = VStack(spacing: 0) {
                    ForEach(covers.indices, id: \.self) { index in
                        Color.clear
                            .frame(width: 200, height: 260)
                            .imArtRow { covers[index] }
                    }
                }
                .imArtRows()
                let worst = worstContrast(try column(of: rows, scheme), scheme)
                worstPrimary = min(worstPrimary, worst.primary)
                worstSecondary = min(worstSecondary, worst.secondary)
            }
            XCTAssertGreaterThanOrEqual(worstPrimary, 8.5, "\(scheme)")
            XCTAssertGreaterThanOrEqual(worstSecondary, 5.5, "\(scheme)")
            print("ART-WASH rows \(scheme): primary \(worstPrimary) secondary \(worstSecondary)")
        }
    }

    /// No rows, or a picture that draws nothing yet: the page color, not a
    /// washed page.
    func testNoArtIsThePageColor() throws {
        for scheme in [ColorScheme.light, .dark] {
            let page = renderedColor(of: IMTheme.Surface.page, scheme: scheme).prefix(3).map { $0 }
            let noRows = try column(of: Color.clear.frame(width: 200, height: 300).imArtRows(), scheme)
            let noPicture = try column(of: Color.clear.frame(width: 200, height: 300).imArtBackdrop { Color.clear }, scheme)
            XCTAssertTrue(noRows.allSatisfy { $0 == page }, "\(scheme) rows: \(noRows.first ?? [])")
            XCTAssertTrue(noPicture.allSatisfy { $0 == page }, "\(scheme) backdrop: \(noPicture.first ?? [])")
        }
    }

    /// A row whose picture draws nothing (failed, or still loading) is the
    /// page color, and its neighbors fade into it with no line; rows that
    /// all draw nothing are the page color exactly.
    func testArtRowsBlendIntoARowWithNoPicture() throws {
        for scheme in [ColorScheme.light, .dark] {
            let page = renderedColor(of: IMTheme.Surface.page, scheme: scheme).prefix(3).map { $0 }
            let cover: Color = scheme == .light ? .black : .white
            func rows(_ covers: [Color]) -> some View {
                VStack(spacing: 0) {
                    ForEach(covers.indices, id: \.self) { index in
                        Color.clear
                            .frame(width: 200, height: 260)
                            .imArtRow { covers[index] }
                    }
                }
                .imArtRows()
            }
            let gap = try column(of: rows([cover, .clear, cover]), scheme)
            let steepest = zip(gap, gap.dropFirst())
                .map { pair in zip(pair.0, pair.1).map { abs($0 - $1) }.max() ?? 0 }
                .max() ?? 0
            XCTAssertLessThanOrEqual(steepest, 3, "\(scheme): a hard edge beside the row with no picture")
            XCTAssertEqual(gap[390], page, "\(scheme): the row with no picture is the page color")
            let none = try column(of: rows([.clear, .clear, .clear]), scheme)
            XCTAssertTrue(none.allSatisfy { $0 == page }, "\(scheme) no pictures: \(none.first ?? [])")
        }
    }

    /// A lazy stack lays out only the rows near the screen, so only they
    /// report. Their bands draw exactly as they do with every row laid out —
    /// a band doesn't change as the rows around it come and go — and the
    /// first and last run on past them with no line.
    func testArtRowsDrawTheRowsLaidOutAsTheWholeStackDoes() throws {
        let tints: [Color] = [.black, .white, Color(red: 0.1, green: 0.2, blue: 0.7), Color(red: 0.95, green: 0.85, blue: 0.2)]
        let laidOut = 10...19
        func rows(reporting reports: @escaping (Int) -> Bool) -> some View {
            VStack(spacing: 0) {
                ForEach(0..<30, id: \.self) { index in
                    let row = Color.clear.frame(width: 200, height: 64)
                    if reports(index) {
                        row.imArtRow {
                            LinearGradient(colors: [tints[index % 4], tints[(index + 1) % 4]], startPoint: .top, endPoint: .bottom)
                        }
                    } else {
                        row
                    }
                }
            }
            .imArtRows()
        }
        for scheme in [ColorScheme.light, .dark] {
            let whole = try column(of: rows { _ in true }, scheme)
            let lazy = try column(of: rows { laidOut.contains($0) }, scheme)
            // Clear of the blends into the rows that aren't laid out.
            let inside = (laidOut.lowerBound * 64 + 120)..<((laidOut.upperBound + 1) * 64 - 120)
            let drift = inside.map { y in zip(whole[y], lazy[y]).map { abs($0 - $1) }.max() ?? 0 }.max() ?? 0
            XCTAssertLessThanOrEqual(drift, 2, "\(scheme): a band changed with the rows around it")
            let steepest = zip(lazy, lazy.dropFirst())
                .map { pair in zip(pair.0, pair.1).map { abs($0 - $1) }.max() ?? 0 }
                .max() ?? 0
            XCTAssertLessThanOrEqual(steepest, 3, "\(scheme): a hard edge past the rows laid out")
        }
    }

    /// The light wash below its secondary threshold no longer vouches for
    /// secondary text; the dark wash likewise.
    func testWashesBelowTheThresholdsDropTheSecondary() {
        XCTAssertTrue(IMArtWash(blur: 120, light: 0.7, dark: 0.7).holdsSecondary(in: .light))
        XCTAssertTrue(IMArtWash(blur: 120, light: 0.7, dark: 0.7).holdsSecondary(in: .dark))
        XCTAssertFalse(IMArtWash(blur: 2, light: 0.5, dark: 0.7).holdsSecondary(in: .light))
        XCTAssertFalse(IMArtWash(blur: 2, light: 0.7, dark: 0.4).holdsSecondary(in: .dark))
    }

    // MARK: Helpers

    /// The sRGB bytes down the middle column of `view`, rendered at 1x.
    private func column<V: View>(of view: V, _ scheme: ColorScheme) throws -> [[Int]] {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, scheme))
        renderer.scale = 1
        let image = try XCTUnwrap(renderer.cgImage, "nothing rendered")
        let height = image.height
        var bytes = [UInt8](repeating: 0, count: height * 4)
        let context = try XCTUnwrap(CGContext(
            data: &bytes, width: 1, height: height, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: -CGFloat(image.width / 2), y: 0, width: CGFloat(image.width), height: CGFloat(height)))
        return stride(from: 0, to: bytes.count, by: 4).map { [Int(bytes[$0]), Int(bytes[$0 + 1]), Int(bytes[$0 + 2])] }
    }

    /// Links and tinted glyphs on frosted glass over art at the default
    /// washes: `Frosted.tint` holds 4.5:1 on the glass's fill and on its
    /// highlight, over a white or a black cover, in both modes.
    func testFrostedTintHoldsOnGlassOverArt() throws {
        for scheme in [ColorScheme.light, .dark] {
            let tint = luminance(Array(renderedColor(of: IMTheme.Frosted.tint, scheme: scheme).prefix(3)))
            for cover in [Color.white, .black] {
                for lifted in [false, true] {
                    let glass = Color.clear
                        .frame(width: 200, height: 400)
                        .imArtBackdrop { cover }
                        .overlay { IMTheme.Frosted.fill }
                        .overlay { if lifted { IMTheme.Frosted.highlight } }
                    let worst = try column(of: glass, scheme).map { contrast(tint, luminance($0)) }.min() ?? 0
                    let layer = lifted ? "highlight" : "fill"
                    XCTAssertGreaterThanOrEqual(worst, 4.5, "\(scheme) \(cover) \(layer)")
                    print("FROSTED-TINT \(scheme) \(cover) \(layer): \(worst)")
                }
            }
        }
    }

    /// Text on the tint — what a piece sitting on frost draws in a frosted
    /// app — over art at the default washes: `Frosted.secondaryText` and
    /// `Frosted.tint` hold 4.5:1 on `Frosted.embeddedFill` laid over the
    /// frosted fill, over a white or a black cover, in both modes.
    func testTextHoldsOnTheTintOverArt() throws {
        for scheme in [ColorScheme.light, .dark] {
            let secondary = luminance(Array(renderedColor(of: IMTheme.Frosted.secondaryText, scheme: scheme).prefix(3)))
            let tint = luminance(Array(renderedColor(of: IMTheme.Frosted.tint, scheme: scheme).prefix(3)))
            for cover in [Color.white, .black] {
                let tinted = Color.clear
                    .frame(width: 200, height: 400)
                    .imArtBackdrop { cover }
                    .overlay { IMTheme.Frosted.fill }
                    .overlay { IMTheme.Frosted.embeddedFill }
                let under = try column(of: tinted, scheme).map(luminance)
                let worstSecondary = under.map { contrast(secondary, $0) }.min() ?? 0
                let worstTint = under.map { contrast(tint, $0) }.min() ?? 0
                XCTAssertGreaterThanOrEqual(worstSecondary, 4.5, "\(scheme) \(cover) secondary")
                XCTAssertGreaterThanOrEqual(worstTint, 4.5, "\(scheme) \(cover) tint")
                print("TINT-TEXT \(scheme) \(cover): secondary \(worstSecondary) tint \(worstTint)")
            }
        }
    }

    private func worstContrast(_ column: [[Int]], _ scheme: ColorScheme) -> (primary: Double, secondary: Double, destructive: Double) {
        let primary = luminance(Self.primary[scheme]!), secondary = luminance(Self.secondary[scheme]!)
        let destructive = luminance(Self.destructive[scheme]!)
        var worst = (primary: Double.infinity, secondary: Double.infinity, destructive: Double.infinity)
        for pixel in column {
            let background = luminance(pixel)
            worst.primary = min(worst.primary, contrast(primary, background))
            worst.secondary = min(worst.secondary, contrast(secondary, background))
            worst.destructive = min(worst.destructive, contrast(destructive, background))
        }
        return worst
    }

    private func luminance(_ rgb: [Int]) -> Double {
        func linear(_ value: Int) -> Double {
            let c = Double(value) / 255
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(rgb[0]) + 0.7152 * linear(rgb[1]) + 0.0722 * linear(rgb[2])
    }

    private func contrast(_ a: Double, _ b: Double) -> Double {
        (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
