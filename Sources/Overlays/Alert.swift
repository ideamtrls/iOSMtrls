import SwiftUI

/// Modal confirmation overlay — the "are you sure?" prompt that demands an
/// explicit action before it dismisses. Mirrors `.imBanner` / `.imToast`
/// ergonomics with an `Item?` binding: setting the item to non-nil presents
/// the alert, tapping a button runs its action and clears the item.
///
/// Unlike sheets and action overlays, there's no tap-outside dismissal —
/// alerts exist to force a yes/no choice. Backdrop is `IMBackdropBlur` plus a
/// dark-mode scrim, matching `.imLoadingOverlay`'s treatment so the world
/// reads as "paused, waiting on you."
///
/// One-button (acknowledge) alerts pass `cancel: nil`. Two-button (confirm /
/// cancel) alerts pass both. The confirm action's role drives the styling —
/// `.destructive` turns the confirm button red.
///
/// Attach `.imAlert(item: $item)` to your scene-root view so the overlay
/// covers the whole screen.
///
/// ```
/// @State private var alert: IMAlert.Item?
///
/// NavigationStack { ... }
///     .imAlert(item: $alert)
///
/// Button("Delete account") {
///     alert = IMAlert.Item(
///         title: "Delete account?",
///         message: "This permanently removes your queue.",
///         confirm: .init(label: "Delete", role: .destructive) { performDelete() },
///         cancel:  .init(label: "Cancel") { }
///     )
/// }
/// ```
public enum IMAlert {

    /// Payload that drives a single alert presentation. Set the binding to a
    /// non-nil `Item` to present the alert; the modifier clears it when the
    /// user taps a button.
    public struct Item: Identifiable, Sendable {
        /// Stable identity used to animate transitions when one alert replaces
        /// another without passing through nil.
        public let id: UUID
        /// Bold headline displayed at the top of the alert card.
        public var title: String
        /// Optional supporting copy below the title. Omit for terse one-liners.
        public var message: String?
        /// Primary action — always visible. Its `role` drives styling:
        /// `.destructive` renders the button in red.
        public var confirm: Action
        /// Optional secondary action shown alongside `confirm`. Pass `nil` for
        /// single-button (acknowledge-only) alerts.
        public var cancel: Action?

        /// Create an alert item.
        ///
        /// - Parameters:
        ///   - id: Stable identity; defaults to a fresh `UUID()`.
        ///   - title: Bold headline displayed in the card.
        ///   - message: Optional supporting copy below the title.
        ///   - confirm: Primary action button.
        ///   - cancel: Optional secondary action button; omit for one-button alerts.
        public init(
            id: UUID = UUID(),
            title: String,
            message: String? = nil,
            confirm: Action,
            cancel: Action? = nil
        ) {
            self.id = id
            self.title = title
            self.message = message
            self.confirm = confirm
            self.cancel = cancel
        }
    }

    /// A single button in a `IMAlert`. The `role` drives visual styling —
    /// `.destructive` renders the button red; `nil` uses the primary style.
    public struct Action: Sendable {
        /// Button label text.
        public var label: String
        /// Optional semantic role. `.destructive` colors the button red.
        public var role: ButtonRole?
        /// Closure invoked when the button is tapped, before the alert dismisses.
        /// Main-actor isolated — it only ever runs from the alert's buttons, so
        /// callers can touch their view state directly.
        public var action: @MainActor () -> Void

        /// Create an alert action. Mirrors `Button(_:role:action:)`, so the
        /// closure reads as a trailing closure at the call site.
        ///
        /// - Parameters:
        ///   - label: Button label text.
        ///   - role: Optional semantic role (e.g. `.destructive`).
        ///   - action: Called when the button is tapped. Defaults to a no-op.
        public init(
            label: String,
            role: ButtonRole? = nil,
            action: @MainActor @escaping () -> Void = {}
        ) {
            self.label = label
            self.role = role
            self.action = action
        }
    }
}

extension View {
    /// Present a modal confirmation alert whenever `item.wrappedValue` is
    /// non-nil. The alert blocks input — only the buttons inside it dismiss
    /// it, each running its action and then setting the item back to `nil`.
    /// Mirrors `.sheet(item:)`. Attach to your scene-root view so the backdrop
    /// covers the full screen.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the alert's way — overlays take the user's
    /// attention and always render above a floating hub.
    public func imAlert(item: Binding<IMAlert.Item?>) -> some View {
        modifier(IMAlertModifier(item: item))
    }
}

private struct IMAlertModifier: ViewModifier {
    @Binding var item: IMAlert.Item?
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Starting scale for the card's pop-in — slight enough to read as a
    /// settle rather than a zoom.
    private let entryScale: CGFloat = 0.92

    func body(content: Content) -> some View {
        content
            // Report presentation UP the tree so an enclosing
            // `.imFloatingActions` hub moves its button out of the alert's
            // way. ORed into the subtree's value (`transformPreference`) so
            // stacked overlay modifiers' reports compose.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || (item != nil) }
            .overlay {
                ZStack {
                    if let item {
                        // `.blocking` — the tap-catcher swallows outside taps
                        // without dismissing; alerts force a yes/no.
                        IMModalBackdrop(dismiss: .blocking) {
                            IMAlertCard(item: item, onDismiss: dismissNow)
                                // Re-identify on each item so replacing one alert
                                // with another (no nil in between) re-fires the
                                // pop rather than swapping silently.
                                .id(item.id)
                                .padding(.horizontal, tokens.spacing.xl)
                                // The card scales in; its FADE comes from the
                                // backdrop's group opacity transition below, so
                                // it fades exactly once. Under Reduce Motion the
                                // scale drops and the card just rides that fade.
                                .transition(reduceMotion ? .identity : .scale(scale: entryScale))
                        }
                        // The whole backdrop (blur + scrim + catcher + card)
                        // fades in as one; the card additionally scales. The
                        // `.isModal` trait lives on `IMModalBackdrop`, applied
                        // exactly while the alert is in the tree.
                        .transition(.opacity)
                    }
                }
                // Pop keyed to `item?.id`; softened to `overlayFade` under RM.
                .animation(tokens.motion.resolved(tokens.motion.snapSpring, reduceMotion: reduceMotion), value: item?.id)
            }
    }

    private func dismissNow() {
        item = nil
    }
}

/// Internal card that renders the alert content: title, optional message,
/// and one or two buttons. Separate from the modifier so the card itself
/// can carry its own scale/opacity transition without coupling to the
/// full-screen backdrop logic.
private struct IMAlertCard: View {
    let item: IMAlert.Item
    let onDismiss: () -> Void
    @Environment(\.imTokens) private var tokens

    /// Cap on the card's width so two-button alerts stay compact on wide
    /// screens — matches the system alert's footprint.
    private let maxCardWidth: CGFloat = 320

    var body: some View {
        VStack(spacing: tokens.spacing.md) {
            VStack(spacing: tokens.spacing.xs) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                    .multilineTextAlignment(.center)
                if let message = item.message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.top, tokens.spacing.xs)

            if let cancel = item.cancel {
                HStack(spacing: tokens.spacing.md) {
                    Button(role: cancel.role) {
                        cancel.action()
                        onDismiss()
                    } label: {
                        Text(cancel.label).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.imSecondary)

                    Button(role: item.confirm.role) {
                        item.confirm.action()
                        onDismiss()
                    } label: {
                        Text(item.confirm.label).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.imPrimary)
                }
            } else {
                Button(role: item.confirm.role) {
                    item.confirm.action()
                    onDismiss()
                } label: {
                    Text(item.confirm.label).frame(maxWidth: .infinity)
                }
                .buttonStyle(.imPrimary)
            }
        }
        .padding(tokens.spacing.lg)
        .frame(maxWidth: maxCardWidth)
        .imCard()
        // The selection-ring outline while solid; frost and the tint have
        // their own edge.
        .imSolidOutline(RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous))
    }
}

// MARK: - Previews

struct AlertPreviewContent: View {
    @State private var alert: IMAlert.Item? = IMAlert.Item(
        title: "Delete this episode?",
        message: "This permanently removes it from your queue and downloads.",
        confirm: .init(label: "Delete", role: .destructive),
        cancel:  .init(label: "Cancel")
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
        .imAlert(item: $alert)
    }
}

#Preview("IMAlert") {
    AlertPreviewContent()
}

#Preview("IMAlert · Dark") {
    AlertPreviewContent()
        .preferredColorScheme(.dark)
}
