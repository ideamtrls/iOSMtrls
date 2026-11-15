import SwiftUI

/// Bottom-anchored transient pill for short confirmations ("Saved", "Copied",
/// "Added to queue"). Distinct from `IMBanner`, which is top-anchored and
/// full-width with a longer dwell — `IMToast` is small, single-line, and
/// disappears quickly.
///
/// Toasts are deliberately neutral — no semantic tint (no red/orange/green).
/// For tinted or semantic feedback use `IMBanner`.
///
/// Shows on a `IMToast.Item?` binding becoming non-nil, auto-dismisses after
/// `duration`, downward swipe dismisses immediately. Attach
/// `.imToast(item: $item)` to your scene-root view so the toast presents at
/// screen level. Anchor defaults to `.center`; `.trailing`/`.leading` pin the
/// pill to a bottom corner when centered content shouldn't be covered.
///
/// Use via `.imToast(item: $item)` — pattern mirrors
/// `.imBanner(item: $item)` and `.sheet(item:)`.
public enum IMToast {
    /// Payload that drives a single toast presentation. Set the binding to a
    /// non-nil `Item` to present the toast; it clears itself after
    /// `duration`, on tap, or on a downward swipe.
    public struct Item: Identifiable, Hashable, Sendable, IMTransientItem {
        public let id: UUID
        public var text: String
        public var systemImage: String?
        public var duration: Duration

        public init(
            id: UUID = UUID(),
            text: String,
            systemImage: String? = nil,
            duration: Duration = .seconds(2)
        ) {
            self.id = id
            self.text = text
            self.systemImage = systemImage
            self.duration = duration
        }
    }

    /// Where along the bottom edge the toast pill rides.
    public enum Anchor: Sendable, Hashable {
        /// Centered on the bottom edge (default).
        case center
        /// Pinned to the bottom-trailing corner.
        case trailing
        /// Pinned to the bottom-leading corner.
        case leading

        fileprivate var alignment: Alignment {
            switch self {
            case .center:   return .bottom
            case .trailing: return .bottomTrailing
            case .leading:  return .bottomLeading
            }
        }
    }
}

private struct ToastModifier: ViewModifier {
    @Binding var item: IMToast.Item?
    let anchor: IMToast.Anchor
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            // Report presentation UP the tree so an enclosing
            // `.imFloatingActions` hub moves its button out of the toast's
            // way. ORed into the subtree's value (`transformPreference`) so
            // stacked overlay modifiers' reports compose.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || (item != nil) }
            .overlay(alignment: anchor.alignment) {
                // ZStack matches the overlay's anchor alignment so the toast
                // stays pinned to its corner, and the present/dismiss animation
                // is scoped here — it can't leak into the wrapped app content.
                ZStack(alignment: anchor.alignment) {
                    if let item {
                        ToastView(item: item)
                            .padding(.bottom, tokens.spacing.xl)
                            .padding(.horizontal, tokens.spacing.lg)
                            .imDragDismiss(
                                direction: .down,
                                threshold: tokens.motion.dismissThresholdCompact,
                                onDismiss: { self.item = nil }
                            )
                            .onTapGesture { self.item = nil }
                            // Slides up from the bottom under normal motion;
                            // straight cross-dissolve under Reduce Motion.
                            .transition(.imPresentationEdge(.bottom, reduceMotion: reduceMotion))
                    }
                }
                // Present/dismiss with `presentSpring`; softened to `overlayFade`
                // under Reduce Motion. Scoped to the overlay, not the content.
                .animation(tokens.motion.resolved(tokens.motion.presentSpring, reduceMotion: reduceMotion), value: item?.id)
            }
            .imAutoDismiss($item)
    }
}

private struct ToastView: View {
    let item: IMToast.Item
    @Environment(\.imTokens) private var tokens
    @Environment(\.imSurfaceLook) private var look

    /// Extra vertical padding over `sm` so the pill clears the capsule curve
    /// and doesn't pinch the single line of text.
    private let verticalPadBump: CGFloat = 2

    var body: some View {
        let pill = Capsule(style: .continuous)
        if look == .solid {
            label
                // The opaque capsule fill casts the shadow, not the label
                // above it.
                .background {
                    pill
                        .fill(IMTheme.Surface.primary)
                        .imElevation(.low)
                }
                .imHairline(pill)
        } else {
            // Frosted wherever the toast is attached: the pill floats over
            // the screen, never on a surface, so even attached on frost (a
            // sheet's content) it blurs what's under it. The tint has no
            // blur of its own and would let that content show through.
            label.imElevatedSurface(pill, elevation: .low, look: .frosted)
        }
    }

    private var label: some View {
        HStack(spacing: tokens.spacing.sm) {
            if let symbol = item.systemImage {
                Image(systemName: symbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
            }
            Text(item.text)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(IMTheme.Text.primary)
                .lineLimit(1)
        }
        .padding(.horizontal, tokens.spacing.md)
        .padding(.vertical, tokens.spacing.sm + verticalPadBump)
    }
}

extension View {
    /// Show a bottom-anchored toast whenever `item.wrappedValue` is non-nil.
    /// Toasts auto-dismiss after `item.duration`; tapping or swiping down
    /// dismisses immediately, setting the item back to `nil`. Mirrors
    /// `.sheet(item:)`. Pass `anchor:` to pin the pill to a bottom corner
    /// instead of the center. Attach to your scene-root view so the toast
    /// presents at screen level.
    ///
    /// The pill follows the app's surface setting (`IMTokens.surfaceFill`):
    /// solid, or, in a frosted app, frosted wherever the toast is attached;
    /// solid under Reduce Transparency.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the toast's way — overlays take the user's
    /// attention and always render above a floating hub.
    public func imToast(
        item: Binding<IMToast.Item?>,
        anchor: IMToast.Anchor = .center
    ) -> some View {
        modifier(ToastModifier(item: item, anchor: anchor))
    }
}

// MARK: - Previews

struct ToastPreviewContent: View {
    @State private var item: IMToast.Item? = IMToast.Item(
        text: "Copied to clipboard",
        systemImage: "doc.on.doc",
        duration: .seconds(60)
    )

    var body: some View {
        ScrollView {
            VStack(spacing: IMTheme.Spacing.lg) {
                ForEach(0..<20, id: \.self) { i in
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(height: 64)
                        .overlay(
                            Text("Placeholder row \(i + 1)")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                        )
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
        .imToast(item: $item)
    }
}

#Preview("IMToast") {
    ToastPreviewContent()
}

#Preview("IMToast · Dark") {
    ToastPreviewContent()
        .preferredColorScheme(.dark)
}
