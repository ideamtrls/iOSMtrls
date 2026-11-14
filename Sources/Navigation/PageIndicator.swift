import SwiftUI

/// Dot-strip indicator for paginated content. Pairs with `IMCarousel` (or any
/// other current-index-driven primitive) to show which page of N is current.
///
/// Visual-only — reads the current index, does not write back. The active dot
/// elongates to a 18×6 capsule in `IMTheme.Text.primary`; inactive dots stay
/// 6×6 circles in a muted gray. The width change animates with the carousel's
/// own `modalSpring` paging curve, so paging the carousel and the indicator
/// settle in lockstep; both soften to the gentle `overlayFade` ease under
/// Reduce Motion.
///
/// ```
/// IMCarousel(stories, id: \.id, currentIndex: $page) { ... }
/// IMPageIndicator(count: stories.count, currentIndex: page)
/// ```
public struct IMPageIndicator: View {

    /// Inactive dot diameter — also the height of every dot, so the active
    /// capsule elongates without changing the strip's height.
    private static let dotSize: CGFloat = 6

    /// Width the active dot stretches to (3× `dotSize`): long enough to read
    /// as "current," short enough to stay a dot rather than a progress bar.
    private static let activeDotWidth: CGFloat = 18

    /// Dim applied to `Text.secondary` for inactive dots, pushing them into
    /// quiet background texture so the active capsule carries the state.
    private static let inactiveDotOpacity: Double = 0.35

    private let count: Int
    private let currentIndex: Int

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// `currentIndex` is clamped into `0..<count` at render time, so a
    /// briefly out-of-range index never draws an empty strip.
    nonisolated public init(count: Int, currentIndex: Int) {
        self.count = count
        self.currentIndex = currentIndex
    }

    public var body: some View {
        HStack(spacing: tokens.spacing.sm) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(
                        index == clampedIndex
                            ? AnyShapeStyle(IMTheme.Text.primary)
                            : AnyShapeStyle(IMTheme.Text.secondary.opacity(Self.inactiveDotOpacity))
                    )
                    .frame(
                        width: index == clampedIndex ? Self.activeDotWidth : Self.dotSize,
                        height: Self.dotSize
                    )
            }
        }
        // Match the carousel's `modalSpring` paging curve so the dot strip and
        // the carousel settle in lockstep; gentle `overlayFade` under RM.
        .animation(tokens.motion.resolved(tokens.motion.modalSpring, reduceMotion: reduceMotion), value: clampedIndex)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(clampedIndex + 1) of \(max(count, 1))")
    }

    private var clampedIndex: Int {
        imClampIndex(currentIndex, count: count)
    }
}

// MARK: - Previews

struct PageIndicatorPreviewContent: View {
    @State private var page = 1

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            IMPageIndicator(count: 5, currentIndex: page)

            HStack(spacing: IMTheme.Spacing.md) {
                Button("Back") { page = max(0, page - 1) }
                Button("Next") { page = min(4, page + 1) }
            }
            .font(.caption.weight(.semibold))
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMPageIndicator") {
    PageIndicatorPreviewContent()
}

#Preview("IMPageIndicator · Dark") {
    PageIndicatorPreviewContent()
        .preferredColorScheme(.dark)
}
