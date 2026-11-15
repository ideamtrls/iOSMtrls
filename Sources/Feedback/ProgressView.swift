import SwiftUI

// MARK: - Spinner

/// Centered indeterminate spinner with `configuration.label` below. When
/// `compact == false`, the spinner is framed in a `.imCard()` for use as a
/// full-screen loading view; when `compact == true`, the card is omitted so
/// the spinner composes inline (e.g., inside an existing card).
public struct IMSpinnerProgressViewStyle: ProgressViewStyle {
    /// When `true`, omits the surrounding card so the spinner composes inline.
    public let compact: Bool
    @Environment(\.imTokens) private var tokens
    /// Creates the spinner style; `compact: false` (the default) wraps the
    /// spinner in a `.imCard()`.
    nonisolated public init(compact: Bool = false) { self.compact = compact }

    public func makeBody(configuration: Configuration) -> some View {
        Group {
            if compact {
                spinner(configuration: configuration)
            } else {
                spinner(configuration: configuration)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, tokens.spacing.xl)
                    .padding(.vertical, tokens.spacing.lg)
                    .imCard()
            }
        }
    }

    @ViewBuilder
    private func spinner(configuration: Configuration) -> some View {
        VStack(spacing: tokens.spacing.md) {
            ProgressView()
                .progressViewStyle(.circular)
            configuration.label
                .font(tokens.typography.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
    }
}

// MARK: - Bar

/// Linear determinate progress on a full-bleed row. Renders the supplied
/// `configuration.label` above the bar and `configuration.currentValueLabel`
/// trailing the title, padded with the row recipe (`.imRowPadding()`: 16
/// sides, 22 top/bottom).
///
/// Like `IMListRow`, the row paints its own fill only when standing on its
/// own (`\.imSurfaceStyle == .elevated`); inside a `.imCard()` (`.flat`) it
/// paints none, so the card's rounded corners show. The fill follows the
/// app's surface setting (`IMTokens.surfaceFill`): `IMTheme.Surface.primary`
/// in a solid app; in a frosted app frosted on the page or over art, and the
/// tint on frost; solid under Reduce Transparency.
public struct IMBarProgressViewStyle: ProgressViewStyle {
    @Environment(\.imTokens) private var tokens
    /// Creates the bar style. Prefer the `.imBar` static accessor at call sites.
    nonisolated public init() {}

    /// Track thickness for the linear bar — deliberately slimmer than any
    /// spacing token so the bar reads as an indicator, not a layout band.
    private static let barHeight: CGFloat = 6

    public func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: tokens.spacing.sm) {
            HStack {
                configuration.label
                    .font(tokens.typography.rowTitle)
                    .foregroundStyle(IMTheme.Text.primary)
                Spacer()
                configuration.currentValueLabel
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(IMTheme.separator)
                    Capsule()
                        .fill(Color.accentColor)
                        .frame(width: geo.size.width * CGFloat(configuration.fractionCompleted ?? 0))
                }
            }
            .frame(height: Self.barHeight)
        }
        .imRowPadding()
        .imFlatRowSurface()
    }
}

// MARK: - Static accessors

extension ProgressViewStyle where Self == IMSpinnerProgressViewStyle {
    /// Card-framed centered spinner with a caption label.
    public static var imSpinner: IMSpinnerProgressViewStyle { .init() }

    /// Inline spinner — no surrounding card, for embedding inside an existing card.
    public static func imSpinner(compact: Bool) -> IMSpinnerProgressViewStyle {
        .init(compact: compact)
    }
}

extension ProgressViewStyle where Self == IMBarProgressViewStyle {
    /// Full-bleed linear progress bar. Uses `configuration.label` as the title
    /// and `configuration.currentValueLabel` as the trailing value readout.
    public static var imBar: IMBarProgressViewStyle { .init() }
}

// MARK: - Previews

struct ProgressViewPreviewContent: View {
    @State private var progress = 0.6

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Card-framed spinner.
            ProgressView("Loading…")
                .progressViewStyle(.imSpinner)

            // Inline spinner — no card.
            ProgressView("Syncing…")
                .progressViewStyle(.imSpinner(compact: true))

            // Determinate bar with title + trailing value readout.
            ProgressView(value: progress) {
                Text("Uploading")
            } currentValueLabel: {
                Text(progress, format: .percent.precision(.fractionLength(0)))
            }
            .progressViewStyle(.imBar)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMProgressView") {
    ProgressViewPreviewContent()
}

#Preview("IMProgressView · Dark") {
    ProgressViewPreviewContent()
        .preferredColorScheme(.dark)
}
