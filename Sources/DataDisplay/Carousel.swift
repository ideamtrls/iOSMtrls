import SwiftUI

/// Horizontal pager with peek-of-neighbors. Each item snaps to fill the
/// container minus a side inset, so the previous/next cards poke into view as
/// edge hints. Drag horizontally; release past a distance or velocity
/// threshold flips the page, otherwise springs back.
///
/// Visual mechanics only — caller owns the items and the current-index
/// binding. Pair with `IMPageIndicator` for the dot strip.
///
/// Like `ForEach`, `Identifiable` items need no `id:`; pass an `id:` key path
/// for anything else.
///
/// ```
/// IMCarousel(stories, currentIndex: $page) { story in
///     StoryCardView(story: story).imCard()
/// }
/// .frame(height: 220)
/// ```
public struct IMCarousel<Item, ID, Content>: View where ID: Hashable, Content: View {

    /// Bounce-back spring for a drag that ends while the geometry is
    /// degenerate (zero stride / no items) — there's no page to snap to, so
    /// the offset just settles home. Softer than the page-snap `modalSpring`
    /// because nothing is traveling a page's distance.
    private static var degenerateReturnSpring: Animation {
        .spring(response: 0.35, dampingFraction: 0.82)
    }

    private let items: [Item]
    private let idKeyPath: KeyPath<Item, ID>
    private let sideInset: CGFloat?
    private let spacing: CGFloat?
    @Binding private var currentIndex: Int
    private let content: (Item) -> Content

    @Environment(\.imTokens) private var tokens

    /// `sideInset` and `spacing` default to the inherited tokens
    /// (`spacing.lg` / `spacing.md`) when passed as `nil`.
    public init(
        _ items: [Item],
        id: KeyPath<Item, ID>,
        currentIndex: Binding<Int>,
        sideInset: CGFloat? = nil,
        spacing: CGFloat? = nil,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.items = items
        self.idKeyPath = id
        self._currentIndex = currentIndex
        self.sideInset = sideInset
        self.spacing = spacing
        self.content = content
    }

    public var body: some View {
        GeometryReader { proxy in
            let sideInset = sideInset ?? tokens.spacing.lg
            let spacing = spacing ?? tokens.spacing.md
            let containerWidth = proxy.size.width
            let itemWidth = max(0, containerWidth - sideInset * 2)
            let stride = itemWidth + spacing

            HStack(spacing: spacing) {
                ForEach(items, id: idKeyPath) { item in
                    content(item).frame(width: itemWidth)
                }
            }
            // Offset, drag and the index-keyed animation live in `PageDrag` so
            // a drag frame re-runs only that modifier — the page row (every
            // `content(item)`) isn't rebuilt per frame.
            .modifier(PageDrag(currentIndex: $currentIndex, count: items.count, sideInset: sideInset, stride: stride))
            // VoiceOver can't drag the pager, so expose it as an adjustable
            // element: swipe up/down flips the page by writing `currentIndex`,
            // the exact path an external "next"/"back" button uses — so the
            // single index-keyed animation authority animates it identically.
            .accessibilityElement(children: .contain)
            .accessibilityValue("Page \(clampedIndex + 1) of \(max(items.count, 1))")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    currentIndex = imClampIndex(clampedIndex + 1, count: items.count)
                case .decrement:
                    currentIndex = imClampIndex(clampedIndex - 1, count: items.count)
                @unknown default:
                    break
                }
            }
        }
    }

    private var clampedIndex: Int {
        imClampIndex(currentIndex, count: items.count)
    }

    // MARK: - Drag

    /// Owns the pager's drag. Its `@State dragOffset` re-runs only this
    /// `body(content:)` — the opaque page row passed in as `content` is left
    /// alone. Chain order is load-bearing: offset → gesture → the one
    /// index-keyed animation authority → the stale-offset clear.
    private struct PageDrag: ViewModifier {
        @Binding var currentIndex: Int
        let count: Int
        let sideInset: CGFloat
        let stride: CGFloat

        @Environment(\.imTokens) private var tokens
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @State private var dragOffset: CGFloat = 0

        // `Self.Content`: the carousel's generic `Content` shadows
        // `ViewModifier.Content` inside this nested type.
        func body(content: Self.Content) -> some View {
            content
                .offset(x: sideInset - CGFloat(clampedIndex) * stride + dragOffset)
                .gesture(dragGesture)
                // Single animation authority for index-driven page shifts — drives
                // both the drag-commit snap AND external/programmatic `currentIndex`
                // changes (a "next" button, an `IMPageIndicator` tap) with one
                // package-owned curve. Softened to `overlayFade` under Reduce Motion.
                // The drag onEnded never animates this change itself, so there's
                // no second curve to fight it.
                .animation(tokens.motion.resolved(tokens.motion.modalSpring, reduceMotion: reduceMotion), value: currentIndex)
                // Clear any offset left over from an interrupted drag when the index
                // moves programmatically, so the new page lands centered.
                .onChange(of: currentIndex) { _, _ in
                    if dragOffset != 0 { dragOffset = 0 }
                }
        }

        private var clampedIndex: Int {
            imClampIndex(currentIndex, count: count)
        }

        /// Horizontal-only, so a vertical swipe that starts on the pager
        /// still scrolls an enclosing `ScrollView`.
        private var dragGesture: IMHorizontalPanGesture {
            IMHorizontalPanGesture { translation in
                dragOffset = translation.width
            } onEnded: { _, predicted in
                guard stride > 0, count > 0 else {
                    // Degenerate geometry: no page to snap to, just settle home.
                    withAnimation(tokens.motion.resolved(IMCarousel.degenerateReturnSpring, reduceMotion: reduceMotion)) {
                        dragOffset = 0
                    }
                    return
                }

                // Negative drag (leftward) advances; positive (rightward) goes back.
                // Use the predicted end translation so a quick flick commits even
                // when the finger hasn't crossed the geometric threshold.
                let pageShift = Int((-predicted.width / stride).rounded())
                let target = imClampIndex(clampedIndex + pageShift, count: count)

                if target == clampedIndex {
                    // No page change (rejected drag) — the index-keyed authority
                    // won't fire, so spring the drag offset home explicitly.
                    withAnimation(tokens.motion.resolved(IMCarousel.degenerateReturnSpring, reduceMotion: reduceMotion)) {
                        dragOffset = 0
                    }
                } else {
                    // Page change — plain assignments; the single index-keyed
                    // `.animation(value: currentIndex)` authority animates the
                    // index shift and the offset reset together as one motion.
                    currentIndex = target
                    dragOffset = 0
                }
            }
        }
    }
}

extension IMCarousel where Item: Identifiable, ID == Item.ID {
    /// Creates a carousel keyed on each item's `Identifiable` id — the
    /// `ForEach(_:content:)` shape. `currentIndex`, `sideInset`, and
    /// `spacing` behave as in `init(_:id:currentIndex:sideInset:spacing:content:)`.
    public init(
        _ items: [Item],
        currentIndex: Binding<Int>,
        sideInset: CGFloat? = nil,
        spacing: CGFloat? = nil,
        @ViewBuilder content: @escaping (Item) -> Content
    ) {
        self.init(items, id: \.id, currentIndex: currentIndex, sideInset: sideInset, spacing: spacing, content: content)
    }
}

// MARK: - Previews

struct CarouselPreviewContent: View {
    struct Story: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
    }

    private let stories: [Story] = [
        Story(id: 1, title: "Morning Light", subtitle: "A walk through the harbor"),
        Story(id: 2, title: "City of Doors", subtitle: "Photo essay · 12 images"),
        Story(id: 3, title: "Field Notes", subtitle: "Dispatches from the trail"),
        Story(id: 4, title: "Night Market", subtitle: "Sounds and signs after dark")
    ]

    @State private var page = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCarousel(stories, currentIndex: $page) { story in
                RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                    .fill(IMTheme.Surface.primary)
                    .overlay(
                        VStack(spacing: IMTheme.Spacing.sm) {
                            Text(story.title)
                                .font(.headline)
                                .foregroundStyle(IMTheme.Text.primary)
                            Text(story.subtitle)
                                .font(.caption)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    )
                    .imElevation(.low)
            }
            .frame(height: 220)

            IMPageIndicator(count: stories.count, currentIndex: page)
        }
        .padding(.vertical, IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMCarousel") {
    CarouselPreviewContent()
}

#Preview("IMCarousel · Dark") {
    CarouselPreviewContent()
        .preferredColorScheme(.dark)
}
