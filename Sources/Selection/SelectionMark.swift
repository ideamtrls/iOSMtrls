import SwiftUI

/// The selection checkmark that sits in the top-trailing corner of a
/// selectable photo or album tile: a white `checkmark.circle.fill` with a
/// glyph-legibility shadow so it stays readable over any image.
///
/// Legibility here is the same problem `IMSectionHeader` solves — a light glyph
/// floating over a busy, unpredictable substrate — so the mark reuses the same
/// answer: `.imElevation(.text)`, the two-layer near+far shadow tuned tight and
/// dark for glyph edges. That is a signature token, so it replaces the demo's
/// untokenized `.shadow(radius: 2)`. (An `IMBadge`-style `Surface.primary` ring
/// is *not* used: that ring exists to separate a colored badge from a colored
/// host, and a white ring adds nothing around a white glyph.)
///
/// Most callers should reach for the `.imSelectionCheck(_:)` modifier, which
/// positions the mark and shows it only while selected.
public struct IMSelectionMark: View {
    /// Creates a selection checkmark.
    nonisolated public init() {}

    public var body: some View {
        Image(systemName: "checkmark.circle.fill")
            .font(.body)
            .foregroundStyle(.white)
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
    // Light, dark, and mid-tone "photo" tiles so the checkmark's legibility
    // shadow can be read over each. The last tile is unselected (no mark).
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
