import SwiftUI

/// Compact icon-first button for use inside cards. Renders an SF Symbol with
/// an optional trailing text label (typically a count or short verb), in
/// muted color. Pressed state dims the contents — no fill, no shadow, since
/// the surrounding card already supplies those.
///
/// Designed for the inline action rows at the bottom of social-feed cards,
/// comment threads, attachment chips, etc. — `[reply 12] [repost 3]
/// [like 48] [share]`. For an icon-only "more" affordance, omit `label`.
///
/// Visual treatment is fixed (caption font, `IMTheme.Icon.muted`) so action
/// rows look consistent across the system. For a larger, filled tap target
/// use `IMActionGridButton`; for a floating circular primary action use
/// `IMFloatingActionButton`.
///
/// **Active state** — defaults to `false`: the quiet, muted look. Pass
/// `active: true` to render the label (icon and count) in `activeTint`
/// instead of the muted icon color, highlighting toggle actions like
/// like/repost as "on" without hand-rolling a separate colored label.
/// `activeTint` defaults to `IMTheme.Semantic.info`; pass a `.imTheme`
/// semantic color (e.g. `tokens.semantic.destructive` for a filled heart).
/// (The `false` default *highlights when true* — the opposite of
/// `IMIconButton`, whose `active` defaults to `true` and *mutes when false*.)
///
/// The generic `Label` slot customises *content* (custom glyph, formatted
/// count, icon+badge composite) while keeping the fixed treatment — caption
/// font, muted/active foreground, press-dim — applied in the generic body.
///
/// **Large text** — the label scales with text size up to `.xxxLarge`, the
/// largest non-accessibility size, and stops there, always on one line at its
/// ideal width, so a count never wraps or clips and a row of card buttons
/// keeps fitting beside the card's content.
///
/// **Hit area** — the button draws only as large as its icon and count, but
/// takes taps across at least 44 × 44 pt (the HIG minimum), centered on its
/// content, without changing layout. **Large Content Viewer** — at
/// accessibility text sizes a long press shows the button's symbol and count
/// (or `accessibilityLabel`, when icon-only); a custom label shows its own
/// content.
public struct IMCardButton<Label: View>: View {
    public var active: Bool
    public var activeTint: Color
    public let accessibilityLabel: String
    public let action: () -> Void
    public let label: Label
    /// What the Large Content Viewer shows for the string convenience; `nil`
    /// for a custom label, which shows its own content.
    private let largeContent: IMCardButtonLargeContent?

    @Environment(\.imTokens) private var tokens

    /// Creates a card button with a custom label. The fixed treatment —
    /// caption font, muted/active foreground, press-dim — is applied over
    /// whatever the builder produces. Pass `active: true` (with an optional
    /// `activeTint`) to color the label as a toggled-on action.
    public init(
        active: Bool = false,
        activeTint: Color = IMTheme.Semantic.info,
        accessibilityLabel: String,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.init(
            active: active,
            activeTint: activeTint,
            accessibilityLabel: accessibilityLabel,
            largeContent: nil,
            action: action,
            label: label
        )
    }

    fileprivate init(
        active: Bool,
        activeTint: Color,
        accessibilityLabel: String,
        largeContent: IMCardButtonLargeContent?,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.active = active
        self.activeTint = activeTint
        self.accessibilityLabel = accessibilityLabel
        self.largeContent = largeContent
        self.action = action
        self.label = label()
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: tokens.spacing.xs) {
                label
            }
            .font(tokens.typography.caption)
            .foregroundStyle(active ? activeTint : IMTheme.Icon.muted)
            // One line at its ideal width: a count never wraps a digit per
            // line or truncates.
            .fixedSize()
            // A compact action stops growing at the largest non-accessibility
            // size, so a row of them keeps fitting beside the card's content.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            // Takes taps across at least 44 × 44 pt around the drawn icon
            // and count (an icon-only "•••" draws about 13 × 3 pt).
            .imMinimumHitArea()
        }
        .buttonStyle(IMGlyphPressStyle())
        .accessibilityLabel(accessibilityLabel)
        .modifier(IMCardButtonLargeContentViewer(content: largeContent))
    }
}

/// The symbol and title the Large Content Viewer shows for a string-label
/// `IMCardButton`.
private struct IMCardButtonLargeContent {
    let title: String
    let systemImage: String
}

/// Shows a card button in the Large Content Viewer: the string convenience's
/// symbol and title, or a custom label's own content.
private struct IMCardButtonLargeContentViewer: ViewModifier {
    let content: IMCardButtonLargeContent?

    func body(content button: Content) -> some View {
        if let content {
            button.accessibilityShowsLargeContentViewer {
                Label(content.title, systemImage: content.systemImage)
            }
        } else {
            button.accessibilityShowsLargeContentViewer()
        }
    }
}

// MARK: - String/systemImage convenience

/// Label view rendered by the string/systemImage convenience init — an SF
/// Symbol with an optional monospaced-digit text. Public only because it
/// names that init's `Label` type; not intended for direct construction.
public struct IMCardButtonStringLabel: View {
    let systemImage: String
    let text: String?

    public var body: some View {
        Image(systemName: systemImage)
        if let text {
            Text(text).monospacedDigit()
        }
    }
}

extension IMCardButton where Label == IMCardButtonStringLabel {
    /// Creates a card button with an SF Symbol and an optional trailing text
    /// label (e.g. a count) — the common action-row case. Pass `active: true`
    /// (with an optional `activeTint`) to color the icon and count as a
    /// toggled-on action. Use the `@ViewBuilder` init for custom glyphs or
    /// composite content.
    public init(
        systemImage: String,
        label: String? = nil,
        active: Bool = false,
        activeTint: Color = IMTheme.Semantic.info,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.init(
            active: active,
            activeTint: activeTint,
            accessibilityLabel: accessibilityLabel,
            // The visible count, or the spoken label when icon-only.
            largeContent: IMCardButtonLargeContent(
                title: label ?? accessibilityLabel,
                systemImage: systemImage
            ),
            action: action,
            label: { IMCardButtonStringLabel(systemImage: systemImage, text: label) }
        )
    }
}

// MARK: - Previews

struct CardButtonPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Typical social-feed action row, hosted inside a card the way
            // the component is designed to be used.
            HStack(spacing: IMTheme.Spacing.xl) {
                IMCardButton(
                    systemImage: "arrowshape.turn.up.left",
                    label: "12",
                    accessibilityLabel: "Reply"
                ) {}
                // Active repost — tinted with the info semantic (default).
                IMCardButton(
                    systemImage: "arrow.2.squarepath",
                    label: "4",
                    active: true,
                    accessibilityLabel: "Reposted"
                ) {}
                // Active like — filled heart tinted destructive/red.
                IMCardButton(
                    systemImage: "heart.fill",
                    label: "49",
                    active: true,
                    activeTint: IMTheme.destructive,
                    accessibilityLabel: "Liked"
                ) {}
                Spacer()
                // Icon-only variant — omit `label` for a "more" affordance.
                IMCardButton(
                    systemImage: "ellipsis",
                    accessibilityLabel: "More"
                ) {}
            }
            .padding()
            .imCard()
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("CardButton") {
    CardButtonPreviewContent()
}

#Preview("CardButton · Dark") {
    CardButtonPreviewContent()
        .preferredColorScheme(.dark)
}
