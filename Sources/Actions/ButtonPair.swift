import SwiftUI

/// Two page buttons that share a row: side by side at equal widths, or
/// stacked at full width when either label won't fit on one line at half the
/// row — a long label on a narrow phone, or any label at a large text size.
///
/// You supply exactly two ordinary `Button`s, styled as you like — usually a
/// filled `.imPrimary` and `.imSecondary`, which take the width the pair gives
/// them. The pair owns only their arrangement: it splits the row evenly while
/// each label fits on one line in half of it, and otherwise stacks them, the
/// first above the second. Labels never shrink to fit; stacked, a label too
/// long even for the full row wraps. VoiceOver reads the first button first
/// either way.
///
/// ```swift
/// IMButtonPair {
///     Button("Play", systemImage: "play.fill") { play() }
///         .buttonStyle(.imPrimary)
///     Button("Remove Download", systemImage: "trash", role: .destructive) { remove() }
///         .buttonStyle(.imSecondary)
/// }
/// ```
///
/// The buttons sit `spacing.md` apart, beside each other or stacked. A pair
/// that closes a form sheet is `IMFormActions`.
public struct IMButtonPair<Content: View>: View {
    private let content: Content

    @Environment(\.imTokens) private var tokens

    /// A pair of the two buttons the builder makes, the first leading or on
    /// top. A builder of one view, or of three, doesn't compile.
    public init<First: View, Second: View>(
        @ViewBuilder content: () -> Content
    ) where Content == TupleView<(First, Second)> {
        self.content = content()
    }

    public var body: some View {
        IMButtonPairLayout(spacing: tokens.spacing.md) {
            content
        }
    }
}

/// Lays two views out side by side at half the width each, less the
/// spacing, while each one's ideal width — a label on one line — fits in its
/// half; otherwise stacks them at the full width.
struct IMButtonPairLayout: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = rowWidth(proposal, subviews)
        if sharesRow(width, subviews) {
            let half = ProposedViewSize(width: halfWidth(width), height: nil)
            let height = subviews.map { $0.sizeThatFits(half).height }.max() ?? 0
            return CGSize(width: width, height: height)
        }
        let full = ProposedViewSize(width: width, height: nil)
        let heights = subviews.map { $0.sizeThatFits(full).height }
        return CGSize(width: width, height: heights.reduce(0, +) + spacing * CGFloat(max(heights.count - 1, 0)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        if sharesRow(bounds.width, subviews) {
            let half = halfWidth(bounds.width)
            for (index, subview) in subviews.enumerated() {
                subview.place(
                    at: CGPoint(x: bounds.minX + CGFloat(index) * (half + spacing), y: bounds.midY),
                    anchor: .leading,
                    proposal: ProposedViewSize(width: half, height: nil)
                )
            }
        } else {
            let full = ProposedViewSize(width: bounds.width, height: nil)
            var y = bounds.minY
            for subview in subviews {
                subview.place(at: CGPoint(x: bounds.minX, y: y), proposal: full)
                y += subview.sizeThatFits(full).height + spacing
            }
        }
    }

    /// The width proposed, or with none, the two side by side at the wider
    /// one's ideal width.
    private func rowWidth(_ proposal: ProposedViewSize, _ subviews: Subviews) -> CGFloat {
        if let width = proposal.width, width.isFinite { return width }
        let widest = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        return widest * 2 + spacing
    }

    private func halfWidth(_ width: CGFloat) -> CGFloat {
        max(0, (width - spacing) / 2)
    }

    /// Whether each view, at its ideal width, fits in half of `width`.
    private func sharesRow(_ width: CGFloat, _ subviews: Subviews) -> Bool {
        let half = halfWidth(width)
        return subviews.allSatisfy { $0.sizeThatFits(.unspecified).width <= half }
    }
}

// MARK: - Previews

struct ButtonPairPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.xl) {
            // Short labels share the row.
            IMButtonPair {
                Button("Play", systemImage: "play.fill") {}
                    .buttonStyle(.imPrimary)
                Button("Shuffle", systemImage: "shuffle") {}
                    .buttonStyle(.imSecondary)
            }

            // A label too long for half the row stacks the pair.
            IMButtonPair {
                Button("Share", systemImage: "square.and.arrow.up") {}
                    .buttonStyle(.imSecondary)
                Button("Remove Download", systemImage: "trash", role: .destructive) {}
                    .buttonStyle(.imSecondary)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMButtonPair") {
    ButtonPairPreviewContent()
}

#Preview("IMButtonPair · Dark") {
    ButtonPairPreviewContent()
        .preferredColorScheme(.dark)
}
