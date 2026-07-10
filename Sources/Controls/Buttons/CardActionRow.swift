import SwiftUI

/// The action row at the bottom of a card — the container that encodes the
/// system's hard design rule for card actions so call sites can't drift from
/// it. Lays its content out in a single `HStack(spacing: spacing.xl)` with a
/// 2pt top inset that lifts the row off the content above.
///
/// **The arrangement (identical everywhere):** all card actions live on this
/// single bottom row. Count-labeled `IMCardButton`s (`reply 12`, `like 48`)
/// cluster on the **leading** side; a `Spacer()` separates them from the
/// **trailing** cluster of icon-only buttons (share, ellipsis). Within the
/// trailing cluster, **share comes before ellipsis, and ellipsis is always
/// last.** When there are no count-labeled buttons the row is just
/// `Spacer()` + the trailing cluster. Never split actions across two rows.
///
/// ```swift
/// VStack {
///     // …card content…
///     IMCardActionRow {
///         IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply") { … }
///         IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like") { … }
///         Spacer()
///         IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share") { … }
///         IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") { … }
///     }
/// }
/// .imCard()
/// ```
public struct IMCardActionRow<Content: View>: View {
    /// The row's buttons and separating `Spacer()`, in leading-to-trailing
    /// order.
    @ViewBuilder public let content: Content

    @Environment(\.imTokens) private var tokens

    /// Top inset that lifts the action row off the card content above it.
    /// Bespoke per the "hard design rule" — deliberately a private constant,
    /// not a spacing token, so a theme override can't distort the row's fixed
    /// relationship to the content above.
    private static var topInset: CGFloat { 2 }

    /// Creates a card action row from a builder of `IMCardButton`s and a
    /// separating `Spacer()`.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        HStack(spacing: tokens.spacing.xl) {
            content
        }
        .padding(.top, Self.topInset)
    }
}

// MARK: - Previews

private struct CardActionRowPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Counts left, icon-only actions right, hosted inside a card the
            // way the component is designed to be used.
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("A post with a couple of interactions on it.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                IMCardActionRow {
                    IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply") {}
                    IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like") {}
                    Spacer()
                    IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share") {}
                    IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
                }
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard()

            // No counts — just the trailing icon-only cluster.
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("An attachment chip.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                IMCardActionRow {
                    Spacer()
                    IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share") {}
                    IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
                }
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard()
        }
        .padding(IMTheme.Spacing.lg)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMCardActionRow") {
    CardActionRowPreviewContent()
}

#Preview("IMCardActionRow · Dark") {
    CardActionRowPreviewContent()
        .preferredColorScheme(.dark)
}
