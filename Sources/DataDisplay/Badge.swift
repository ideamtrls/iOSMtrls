import SwiftUI

/// Micro-indicator that attaches to another element to signal "there's
/// something here." Two flavors: a dot (unread state, generic attention) and a
/// count (notifications, queued items). The badge sits at the top-trailing
/// corner of its host, slightly outside the host's bounds — the standard iOS
/// notification-pip position.
///
/// A thin ring in `IMTheme.Surface.primary` (the page's floating-surface color)
/// outlines the badge so it stays legible when the host has a non-white
/// background — matches Apple's own treatment on icons with dark backgrounds.
/// The count's number is black on a light tint and white on a dark one, so it
/// reads on any `tint`.
///
/// A badge is chrome sized to the glyph it marks, so it stops growing at the
/// default text size (`DynamicTypeSize.large`) and never truncates — "99+"
/// always shows in full.
///
/// Apply via the `.imBadge` view modifier:
///
/// ```
/// IMAvatar(url: nil, name: "Jane Doe").imBadge()            // dot
/// IMAvatar(url: nil, name: "Jane Doe").imBadge(count: 12)   // count
/// Image(systemName: "bell").imBadge(count: 3, tint: .blue)
/// ```
///
/// Passing `count: 0` (the default zero state) hides the badge — so callers
/// can bind a live count without conditionally applying the modifier.
public struct IMBadge: View {

    /// The two badge flavors: a bare attention dot, or a numeric count
    /// capsule ("99+" past two digits, hidden at zero).
    public enum Content: Sendable, Hashable {
        /// 8pt unread/attention pip with no text.
        case dot
        /// Count capsule; zero hides the badge, values over 99 render "99+".
        case count(Int)
    }

    /// Which flavor to render — dot or count.
    public let content: Content
    /// Badge fill; `nil` defaults to the inherited destructive token.
    public let tint: Color?

    @Environment(\.imTokens) private var tokens
    /// The whole environment, to resolve `tint` for the number's color.
    @Environment(\.self) private var environment

    /// Pip metrics — sized to the standard iOS notification treatment, not
    /// the spacing grid: an 8pt dot, a 16pt-minimum count capsule, and a
    /// hairline-and-a-half surface ring that keeps the badge legible on
    /// non-white hosts.
    private static let dotDiameter: CGFloat = 8
    private static let countMinSize: CGFloat = 16
    private static let countHorizontalPadding: CGFloat = 5
    private static let ringWidth: CGFloat = 1.5

    /// Creates a standalone badge. Most callers should prefer the `.imBadge`
    /// view modifiers, which also handle the corner positioning.
    nonisolated public init(content: Content, tint: Color? = nil) {
        self.content = content
        self.tint = tint
    }

    public var body: some View {
        pip
            // Chrome sized to the glyph it marks: the count stays at its
            // default size while the text around it grows.
            .dynamicTypeSize(...DynamicTypeSize.large)
    }

    @ViewBuilder private var pip: some View {
        let tint = tint ?? tokens.semantic.destructive
        switch content {
        case .dot:
            Circle()
                .fill(tint)
                .frame(width: Self.dotDiameter, height: Self.dotDiameter)
                .overlay(
                    Circle().strokeBorder(IMTheme.Surface.primary, lineWidth: Self.ringWidth)
                )
                .accessibilityHidden(true)
        case .count(let value):
            if value > 0 {
                Text(displayText(for: value))
                    .font(.caption2.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Self.numberColor(on: tint.resolve(in: environment)))
                    // The number keeps its ideal width, so "99+" never
                    // truncates to "9…" inside a narrow host.
                    .fixedSize()
                    .padding(.horizontal, Self.countHorizontalPadding)
                    .frame(minWidth: Self.countMinSize, minHeight: Self.countMinSize)
                    .background(Capsule().fill(tint))
                    .overlay(
                        Capsule().strokeBorder(IMTheme.Surface.primary, lineWidth: Self.ringWidth)
                    )
                    .accessibilityLabel("\(value) notifications")
            }
        }
    }

    private func displayText(for count: Int) -> String {
        count > 99 ? "99+" : "\(count)"
    }

    /// The count's number color on a `fill`: black once the fill's relative
    /// luminance passes 0.5, white otherwise — so the red, blue, and black
    /// discs keep a white number and a white or yellow disc gets a black one.
    nonisolated static func numberColor(on fill: Color.Resolved) -> Color {
        relativeLuminance(of: fill) > 0.5 ? .black : .white
    }

    /// Relative luminance (WCAG) of a resolved color, from its linear
    /// components: 0 for black, 1 for white.
    nonisolated static func relativeLuminance(of color: Color.Resolved) -> Float {
        0.2126 * color.linearRed + 0.7152 * color.linearGreen + 0.0722 * color.linearBlue
    }
}

// MARK: - View modifiers

extension View {
    /// Overlays the badge at the top-trailing corner, pulled half-outside the
    /// host bounds via `alignmentGuide` — the standard iOS notification-pip
    /// position. Both public `.imBadge` modifiers delegate here so the corner
    /// geometry lives in exactly one place.
    fileprivate func imBadgeOverlay(_ content: IMBadge.Content, tint: Color?) -> some View {
        overlay(alignment: .topTrailing) {
            IMBadge(content: content, tint: tint)
                .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                .alignmentGuide(.trailing) { $0[HorizontalAlignment.center] }
        }
    }

    /// Attach a single-dot badge to the top-trailing corner of this view —
    /// for unread / new-content indicators. `tint: nil` defaults to the
    /// inherited destructive token.
    public func imBadge(tint: Color? = nil) -> some View {
        imBadgeOverlay(.dot, tint: tint)
    }

    /// Attach a count badge to the top-trailing corner of this view. Counts
    /// over 99 display as "99+". Zero hides the badge — callers can bind a
    /// live count without conditional application. `tint: nil` defaults to
    /// the inherited destructive token.
    public func imBadge(count: Int, tint: Color? = nil) -> some View {
        imBadgeOverlay(.count(count), tint: tint)
    }
}

// MARK: - Previews

struct BadgePreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            HStack(spacing: IMTheme.Spacing.xl) {
                // Dot, small count, overflow count, hidden zero count.
                Image(systemName: "bell.fill")
                    .font(.title2)
                    .imBadge()
                Image(systemName: "envelope.fill")
                    .font(.title2)
                    .imBadge(count: 3)
                Image(systemName: "tray.fill")
                    .font(.title2)
                    .imBadge(count: 120)
                Image(systemName: "bookmark.fill")
                    .font(.title2)
                    .imBadge(count: 0)
            }
            HStack(spacing: IMTheme.Spacing.xl) {
                // Custom tint over the default destructive token.
                Image(systemName: "message.fill")
                    .font(.title2)
                    .imBadge(count: 7, tint: .blue)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMBadge") {
    BadgePreviewContent()
}

#Preview("IMBadge · Dark") {
    BadgePreviewContent()
        .preferredColorScheme(.dark)
}
