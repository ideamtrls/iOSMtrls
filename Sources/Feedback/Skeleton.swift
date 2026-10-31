import SwiftUI

/// Shimmer-animated loading placeholders.
///
/// **Preferred: shimmer the real layout.** Rather than hand-build a skeleton
/// twin that has to be kept in sync with the real view, render the *real* view
/// redacted and shimmer it — one source of truth for the layout:
///
/// ```swift
/// PostCard(post: post)
///     .redacted(reason: .placeholder)
///     .imShimmer()
/// ```
///
/// `.imShimmer()` (below) runs the sweep over *any* content, masked to what it
/// draws, so the loading state reuses the finished layout exactly.
///
/// **Alternative: compose primitives.** When there is no real view to redact
/// (a bespoke loading arrangement), build the shape you'll show once data
/// arrives from `IMSkeleton.rect/circle/text` and swap to real content on
/// completion:
///
/// ```swift
/// HStack {
///     IMSkeleton.circle(diameter: 40)
///     IMSkeleton.text(lines: 2)
/// }
/// .padding(IMTheme.Spacing.lg)
/// .imCard()
/// ```
///
/// Both paths share one shimmer implementation: a left-to-right highlight band
/// sweeping over a `IMTheme.separator` base, looping every 1.2s (static under
/// Reduce Motion).
public enum IMSkeleton {
    /// Rounded rectangle placeholder. Width defaults to `.infinity` (fill the
    /// available width); height controls the line/block thickness.
    /// `cornerRadius: nil` defaults to the inherited small-radius token.
    public static func rect(
        width: CGFloat? = nil,
        height: CGFloat = 14,
        cornerRadius: CGFloat? = nil
    ) -> some View {
        SkeletonRect(cornerRadius: cornerRadius)
            .frame(maxWidth: width ?? .infinity)
            .frame(height: height)
    }

    /// Circular placeholder for avatar / icon slots.
    public static func circle(diameter: CGFloat = 40) -> some View {
        SkeletonShape(shape: Circle())
            .frame(width: diameter, height: diameter)
    }

    /// Stacked text-line placeholders. The last line is shortened to 60% width
    /// so the block reads as "text" rather than "blocks" — same affordance as
    /// system content placeholders. `spacing: nil` defaults to the inherited
    /// small-spacing token.
    public static func text(
        lines: Int = 3,
        lineHeight: CGFloat = 12,
        spacing: CGFloat? = nil
    ) -> some View {
        SkeletonTextBlock(lines: lines, lineHeight: lineHeight, spacing: spacing)
    }
}

/// Rounded-rect placeholder body. Exists so a `nil` corner radius can resolve
/// against the inherited `\.imTokens` set rather than the static theme.
private struct SkeletonRect: View {
    let cornerRadius: CGFloat?
    @Environment(\.imTokens) private var tokens

    var body: some View {
        SkeletonShape(
            shape: RoundedRectangle(cornerRadius: cornerRadius ?? tokens.radius.sm, style: .continuous)
        )
    }
}

/// Text-line stack body. Exists so a `nil` line spacing can resolve against
/// the inherited `\.imTokens` set rather than the static theme.
private struct SkeletonTextBlock: View {
    let lines: Int
    let lineHeight: CGFloat
    let spacing: CGFloat?
    @Environment(\.imTokens) private var tokens

    /// Last line shortens to this fraction of the block width so the stack
    /// reads as "text" rather than "blocks."
    private static let lastLineWidthFraction: CGFloat = 0.6

    var body: some View {
        // One GeometryReader for the whole block — a per-line GeometryReader
        // would force N independent layout measurement passes. Outer
        // `.frame(height:)` constrains the GeometryReader so the block sizes
        // to its content vertically.
        let spacing = spacing ?? tokens.spacing.sm
        let totalHeight = CGFloat(lines) * lineHeight + CGFloat(max(0, lines - 1)) * spacing
        let hasShortLine = lines > 1
        let fullWidthLines = hasShortLine ? lines - 1 : lines
        return GeometryReader { proxy in
            VStack(alignment: .leading, spacing: spacing) {
                // The full-width lines share one shimmer. Band geometry depends
                // only on the container width and the gradient runs
                // horizontally, so one sweep masked to the stack paints each
                // line exactly as a per-line sweep would — one timeline, not
                // n−1. The short last line keeps its own: its narrower
                // container gives a different band.
                if fullWidthLines > 0 {
                    VStack(spacing: spacing) {
                        ForEach(0..<fullWidthLines, id: \.self) { _ in
                            Capsule()
                                .fill(IMTheme.separator)
                                .frame(height: lineHeight)
                        }
                    }
                    .frame(width: proxy.size.width)
                    .imShimmer()
                }
                if hasShortLine {
                    SkeletonShape(shape: Capsule())
                        .frame(width: proxy.size.width * Self.lastLineWidthFraction, height: lineHeight)
                }
            }
        }
        .frame(height: totalHeight)
    }
}

/// Separator-filled shape that shares the one shimmer implementation via
/// `.imShimmer()`. The fill is the skeleton's opaque base; `.imShimmer()` masks
/// the sweep to it, so the highlight stays inside the shape without bleeding
/// into neighbors.
private struct SkeletonShape<S: Shape>: View {
    let shape: S

    var body: some View {
        shape
            .fill(IMTheme.separator)
            .imShimmer()
    }
}

// MARK: - Shimmer modifier

extension View {
    /// Sweep a shimmer highlight across this view — a moving band masked to
    /// whatever the view draws, so it brightens the drawn pixels and leaves the
    /// gaps alone. The one shimmer used across iOSMtrls loading states.
    ///
    /// The preferred loading pattern is to redact the *real* view and shimmer
    /// it, so the placeholder reuses the finished layout instead of a
    /// hand-maintained twin:
    ///
    /// ```swift
    /// PostCard(post: post)
    ///     .redacted(reason: .placeholder)
    ///     .imShimmer()
    /// ```
    ///
    /// The sweep is lifetime-bound (a `TimelineView(.animation)`, not a
    /// `repeatForever` animation, so it stops the instant the view disappears),
    /// pauses while scrolled out of its scroll view's visible region, and
    /// honors Reduce Motion — under `\.accessibilityReduceMotion` the view
    /// renders static with no sweep.
    ///
    /// - Important: The sweep is masked by a second copy of this view, so while
    ///   it runs the view is instantiated twice — `onAppear`, `.task`, `@State`
    ///   and image loads inside it happen in both copies. Keep side effects
    ///   outside the shimmered subtree (start the load in a parent; shimmer only
    ///   the redacted placeholder). Under Reduce Motion there is no mask and the
    ///   view exists once.
    public func imShimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

/// The shimmer mechanic. Overlays a time-driven highlight band masked to the
/// modified content so the sweep tracks the content's own silhouette.
///
/// Driven by `TimelineView(.animation)` rather than a
/// `withAnimation(.repeatForever)` transaction so the shimmer is bound to the
/// view's lifetime — when the content disappears (data arrived, parent
/// removed), the timer stops too. `repeatForever` animations are backed by
/// `CABasicAnimation` and keep running on the render server until explicitly
/// cancelled.
///
/// The second placement of `content` (as the mask) is the cost of the look:
/// SwiftUI has no single-copy way to clip an overlay to its host's silhouette
/// while keeping the `.plusLighter` composite against what's behind it —
/// `.sourceAtop`/`compositingGroup` or a layer shader each change how the
/// band composites over translucent content.
private struct ShimmerModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Whether the shimmer is within its scroll view's visible region. Starts
    /// `true` and only flips from `.onScrollVisibilityChange`, so outside a
    /// scroll view the sweep always runs.
    @State private var isOnScreen = true

    // Bespoke shimmer recipe — deliberately not theme tokens. The loading
    // affordance's rhythm and highlight shouldn't drift when an app re-tunes
    // motion or color tokens.

    /// Length of one full sweep across the bounds.
    private static let cycle: TimeInterval = 1.2

    /// Peak opacity of the white highlight band at its center stop.
    private static let highlightOpacity: Double = 0.55

    /// Additive blend so the highlight brightens the base in both light and
    /// dark mode instead of washing it gray.
    private static let highlightBlendMode: BlendMode = .plusLighter

    /// Highlight band sized relative to the container, with a floor so the
    /// sweep stays visible on very narrow content.
    private static let bandWidthFraction: CGFloat = 0.4
    private static let bandMinWidth: CGFloat = 60

    /// Visible fraction below which the sweep pauses — near zero, so it stops
    /// only once fully scrolled away. Tracked outside the Reduce Motion branch
    /// so the flag stays current while the sweep is absent.
    private static let visibilityThreshold: Double = 0.001

    /// The highlight band, built once — the per-frame closure only moves it.
    private static let band = LinearGradient(
        stops: [
            .init(color: Color.white.opacity(0), location: 0),
            .init(color: Color.white.opacity(highlightOpacity), location: 0.5),
            .init(color: Color.white.opacity(0), location: 1),
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    func body(content: Content) -> some View {
        content
            .overlay {
                // Under Reduce Motion the overlay is empty — the content renders
                // static with no sweep, and no TimelineView timer is created.
                if !reduceMotion {
                    sweep.mask(content)
                }
            }
            .onScrollVisibilityChange(threshold: Self.visibilityThreshold) { isOnScreen = $0 }
    }

    private var sweep: some View {
        // Band geometry depends only on the container, so the GeometryReader
        // sits outside the timeline and each frame only recomputes the offset.
        GeometryReader { proxy in
            let width = proxy.size.width
            // Start off-screen left at phase 0 and slide off-screen right
            // at phase 1 so the sweep enters and exits cleanly.
            let bandWidth = max(width * Self.bandWidthFraction, Self.bandMinWidth)
            let startX = -bandWidth
            let endX = width

            TimelineView(.animation(paused: !isOnScreen)) { context in
                // Phase is a linear sawtooth on the wall clock: it ramps 0 → 1
                // over `cycle` seconds, then snaps back with no reverse sweep,
                // and a resumed sweep picks up in step. The wrap point is
                // invisible because only the band's transparent leading stop
                // is still on-screen when the phase resets.
                let elapsed = context.date.timeIntervalSinceReferenceDate
                let phase = CGFloat(
                    elapsed.truncatingRemainder(dividingBy: Self.cycle) / Self.cycle
                )

                Self.band
                    .frame(width: bandWidth)
                    .offset(x: startX + (endX - startX) * phase)
                    .blendMode(Self.highlightBlendMode)
            }
        }
    }
}

// MARK: - Previews

struct SkeletonPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Fake feed row: avatar circle + two text lines.
            HStack(spacing: IMTheme.Spacing.md) {
                IMSkeleton.circle(diameter: 44)
                IMSkeleton.text(lines: 2)
            }

            // Block placeholder (thumbnail / media slot).
            IMSkeleton.rect(height: 96)

            // Standalone text block — last line shortens to 60%.
            IMSkeleton.text()

            // Preferred pattern: the real layout, redacted and shimmered.
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("Ada Lovelace")
                    .font(.subheadline.weight(.semibold))
                Text("Wrote the first algorithm intended for a machine.")
                    .font(.subheadline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .redacted(reason: .placeholder)
            .imShimmer()
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMSkeleton") {
    SkeletonPreviewContent()
}

#Preview("IMSkeleton · Dark") {
    SkeletonPreviewContent()
        .preferredColorScheme(.dark)
}
