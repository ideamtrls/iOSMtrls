import SwiftUI

/// The selection checkmark that sits in the top-trailing corner of a
/// selectable photo or album tile: a black disc with a white tick, traced by
/// a thin white ring at the disc's edge. It is the same in light and dark
/// mode, because it sits on a photo, not on the page — the black disc carries
/// the tick over a light photo, the white ring separates the disc from a dark
/// one.
///
/// The mark is the `checkmark.circle.fill` symbol at the body font (so it
/// scales with text size) drawn as a palette — white tick, black disc — with
/// an `IMTheme.selectionRingWidth` white ring stroked inside the disc's edge,
/// so the mark keeps the symbol's size. It keeps the glyph-legibility shadow
/// `IMSectionHeader` uses for glyphs over a busy substrate, `.imElevation(.text)`
/// — the two-layer near+far shadow tuned tight and dark for glyph edges.
///
/// Most callers should reach for the `.imSelectionCheck(_:)` modifier, which
/// positions the mark and shows it only while selected.
public struct IMSelectionMark: View {
    /// The symbol's disc is as wide as the body font's point size (17 pt at
    /// the default text size), so scaling 17 pt with `.body` tracks it at
    /// every text size and the ring traces the disc's edge.
    @ScaledMetric(relativeTo: .body) private var discDiameter: CGFloat = 17

    /// Creates a selection checkmark.
    nonisolated public init() {}

    public var body: some View {
        Image(systemName: "checkmark.circle.fill")
            .font(.body)
            .symbolRenderingMode(.palette)
            .foregroundStyle(.white, .black)
            .overlay {
                Circle()
                    .strokeBorder(.white, lineWidth: IMTheme.selectionRingWidth)
                    .frame(width: discDiameter, height: discDiameter)
            }
            .imElevation(.text)
            .accessibilityLabel("Selected")
    }
}

// MARK: - View modifier

extension View {
    /// Overlay a selection checkmark on this view's top-trailing corner while
    /// `isSelected` is true — the standard affordance for a selectable photo or
    /// album tile in a picker grid. Nothing is drawn when `isSelected` is
    /// false, so callers can bind live selection state without conditionally
    /// applying the modifier. The mark is inset by `spacing.xs` from the corner.
    public func imSelectionCheck(_ isSelected: Bool) -> some View {
        modifier(IMSelectionCheckModifier(isSelected: isSelected))
    }
}

/// Positions the selection mark and gates it on `isSelected`. Reads the token
/// set so the corner inset tracks a `.imTokens` spacing override.
private struct IMSelectionCheckModifier: ViewModifier {
    let isSelected: Bool

    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content.overlay(alignment: .topTrailing) {
            if isSelected {
                IMSelectionMark()
                    .padding(tokens.spacing.xs)
            }
        }
    }
}

// MARK: - Previews

struct SelectionMarkPreviewContent: View {
    // Light, dark, and mid-tone "photo" tiles so the mark can be read over
    // each. The last tile is unselected (no mark).
    private struct Tile: Identifiable {
        let id: Int
        let color: Color
        let selected: Bool
    }

    private let tiles: [Tile] = [
        Tile(id: 0, color: Color(red: 0.85, green: 0.87, blue: 0.90), selected: true),
        Tile(id: 1, color: Color(red: 0.20, green: 0.22, blue: 0.28), selected: true),
        Tile(id: 2, color: Color(red: 0.62, green: 0.78, blue: 0.72), selected: false),
    ]

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            ForEach(tiles) { tile in
                RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                    .fill(tile.color)
                    .frame(width: 96, height: 96)
                    .imSelectionCheck(tile.selected)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMSelectionMark") {
    SelectionMarkPreviewContent()
}

#Preview("IMSelectionMark · Dark") {
    SelectionMarkPreviewContent()
        .preferredColorScheme(.dark)
}
