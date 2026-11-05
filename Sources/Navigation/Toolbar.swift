import SwiftUI

/// Top action strip that floats over the page substrate the same way
/// the panel title bar does — no fill, no hairline, just leading and
/// trailing slots flanking an optionally centered title. Pair with
/// `IMToolbarButton` for the round surface-chip affordances that read as part
/// of the system; raw SwiftUI buttons compose too if you want flat label-only
/// actions.
///
/// Visual only — taps inside each slot stay with the caller's content.
///
/// ```
/// IMToolbar(title: "Inbox") {
///     IMToolbarButton(systemImage: "line.3.horizontal", accessibilityLabel: "Menu") { … }
/// } trailing: {
///     IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose") { … }
/// }
/// ```
///
/// Two center forms come with conveniences for every leading/trailing
/// combination (an absent edge is `EmptyView`): the `title:` inits render the
/// standard headline-styled `Text` (`Center == Text`), and the title-less
/// inits leave the center empty (`Center == EmptyView`). For fully custom
/// center content use the designated `init(leading:trailing:center:)`, which
/// spells out every slot. The optical-centering ZStack keeps the center view
/// independent of the leading/trailing cluster widths.
///
/// A single unlabeled trailing closure is the **trailing** cluster — the
/// accessory edge, as with `LabeledContent` — so `IMToolbar(title: "Inbox")
/// { … }` and `IMToolbar { … }` put their buttons on the right. Spell out
/// `leading:` for a leading-only toolbar.
public struct IMToolbar<Leading: View, Trailing: View, Center: View>: View {
    /// Leading-edge cluster, built once at init.
    public let leading: Leading
    /// Trailing-edge cluster, built once at init.
    public let trailing: Trailing
    /// Content rendered at the center of the toolbar, independent of the
    /// leading/trailing cluster widths.
    public let center: Center
    @Environment(\.imTokens) private var tokens

    /// Designated init — a fully custom `center` slot alongside both edge
    /// clusters. The builders run here, so the toolbar stores built views.
    public init(
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder center: () -> Center
    ) {
        self.leading = leading()
        self.trailing = trailing()
        self.center = center()
    }

    public var body: some View {
        ZStack {
            // Centered content is independent of the edge clusters' widths so it
            // stays optically centered regardless of how many leading/trailing
            // items the caller supplied. Same trick as `IMPanelTitleBar`.
            center

            HStack {
                leading
                Spacer(minLength: tokens.spacing.md)
                trailing
            }
        }
        // Padding rhythm mirrors `IMPanelTitleBar` via `tokens.titleBarInsets`
        // so the two read as the same primitive when stacked or used side-by-side.
        .padding(tokens.titleBarInsets)
        .frame(maxWidth: .infinity)
    }
}

/// Round surface-chip button for `IMToolbar` (and panel chrome) action slots.
/// A circle filled with `IMTheme.Surface.primary` and lifted by
/// `.imElevation(.low)`, with a dark-mode `selectionRing` hairline so the chip
/// reads against the near-black page. Same visual recipe at both sizes:
/// `.regular` is the 36×36 toolbar chip; `.prominent` is a 60pt circle with a
/// proportionally larger glyph for a hero action (e.g. a media play/pause).
/// One implementation, used by both the toolbar and the panel's back button so
/// circle-chip affordances stay identical across the system.
///
/// Both sizes take taps across at least 44 × 44 pt (the HIG minimum): the
/// 36 pt `.regular` chip extends its hit area past the circle without changing
/// layout. The chip doesn't grow with text size, so at accessibility sizes a
/// long press shows the glyph and `accessibilityLabel` in the Large Content
/// Viewer.
///
/// Disable it like any `Button`, with `.disabled(_:)`: the chip reads
/// `\.isEnabled` from the environment, greys the glyph to
/// `IMTheme.Icon.disabled`, and stops taps.
///
/// For an icon-first compact button that lives *inside* a card's action row,
/// use `IMCardButton` instead — it's deliberately flat (no fill, no shadow)
/// because the surrounding `.imCard()` already supplies those.
public struct IMToolbarButton: View {
    public let systemImage: String
    public let size: IMToolbarButtonSize
    public let role: ButtonRole?
    public let accessibilityLabel: String
    public let action: () -> Void
    @Environment(\.imTokens) private var tokens
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.imChipColorScheme) private var chipColorScheme

    /// Creates a round surface-chip button. `accessibilityLabel` is required
    /// (the chip shows only a glyph). Disabled state comes from the
    /// environment via `.disabled(_:)`, exactly like `Button`.
    public init(
        systemImage: String,
        size: IMToolbarButtonSize = .regular,
        role: ButtonRole? = nil,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.size = size
        self.role = role
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(role: role, action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size.iconSize, weight: .semibold))
                .foregroundStyle(glyphColor)
                .frame(width: size.diameter, height: size.diameter)
                // Surface fill casting the two-layer `.imElevation(.low)`
                // shadow, plus a dark-mode-only `selectionRing` hairline so the
                // chip registers against the near-black page.
                .imElevatedSurface(Circle())
                // Takes taps across at least 44 × 44 pt, so the 36 pt
                // `.regular` chip still meets the HIG minimum.
                .imMinimumHitArea()
        }
        .buttonStyle(.plain)
        // Inside a panel bar, the page's scheme rather than the bar's flipped one.
        .transformEnvironment(\.colorScheme) { scheme in
            if let chipColorScheme { scheme = chipColorScheme }
        }
        .accessibilityLabel(accessibilityLabel)
        // The chip doesn't grow with text size, so a long press at
        // accessibility sizes shows it in the Large Content Viewer.
        .accessibilityShowsLargeContentViewer {
            Label(accessibilityLabel, systemImage: systemImage)
        }
    }

    /// Glyph color precedence: disabled (read from the environment) greys
    /// out, then a destructive role reddens, otherwise the standard primary
    /// text color — the shared control cascade so toolbar chips can't drift
    /// from filled/ghost buttons.
    private var glyphColor: Color {
        IMTheme.controlForeground(enabled: isEnabled, role: role, semantic: tokens.semantic)
    }
}

extension EnvironmentValues {
    /// The color scheme an `IMToolbarButton` draws in, when it differs from
    /// the one around it. Set by the panel chrome's bar.
    @Entry var imChipColorScheme: ColorScheme? = nil
}

/// Size axis for `IMToolbarButton`. `regular` is the standard toolbar chip;
/// `prominent` is a hero-sized circle (e.g. a media transport play/pause).
/// Both share the same surface-fill + hairline + `.imElevation(.low)` recipe —
/// only the diameter and glyph scale change.
public enum IMToolbarButtonSize: Sendable {
    /// 36pt chip, 18pt glyph — the default toolbar/panel affordance.
    case regular
    /// 60pt circle, 30pt glyph — a hero action such as a media play/pause.
    case prominent

    /// Circle diameter for the size.
    var diameter: CGFloat {
        switch self {
        case .regular:   return IMToolbarChipMetrics.size
        case .prominent: return 60
        }
    }

    /// Glyph point size, proportioned to the diameter.
    var iconSize: CGFloat {
        switch self {
        case .regular:   return IMToolbarChipMetrics.iconSize
        case .prominent: return 30
        }
    }
}

// MARK: - Chip metrics

/// Round-chip geometry shared by the `.regular` `IMToolbarButton` and
/// `IMPanelTitleBar`'s trailing accessory slot, so circle-chip affordances stay
/// identical across the system.
enum IMToolbarChipMetrics {
    /// Chip diameter — also sizes `IMPanelTitleBar`'s trailing slot so accessories align.
    static let size: CGFloat = 36

    /// Glyph point size, proportioned for the 36pt chip.
    static let iconSize: CGFloat = 18
}

// MARK: - Title / no-title convenience inits

extension IMToolbar where Center == Text {
    /// Renders `title` into the `center` slot as a headline-styled `Text` in
    /// `IMTheme.Text.primary`.
    public init(
        title: String,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(leading: leading, trailing: trailing) {
            Text(title)
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
        }
    }
}

extension IMToolbar where Center == EmptyView {
    /// No title — the leading and trailing clusters only.
    public init(
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(leading: leading, trailing: trailing) { EmptyView() }
    }
}

// MARK: - Empty leading/trailing slot convenience inits

extension IMToolbar where Leading == EmptyView {
    /// No leading slot — title plus the trailing cluster.
    public init(
        title: String,
        @ViewBuilder trailing: () -> Trailing
    ) where Center == Text {
        self.init(title: title, leading: { EmptyView() }, trailing: trailing)
    }

    /// No leading slot and no title — the trailing cluster only.
    public init(
        @ViewBuilder trailing: () -> Trailing
    ) where Center == EmptyView {
        self.init(leading: { EmptyView() }, trailing: trailing)
    }
}

// The leading-only forms are disfavored so a lone unlabeled trailing closure
// resolves to the trailing-only forms above (the accessory edge) instead of
// being ambiguous. Spelled with `leading:`, they are the only match and still
// resolve normally.
extension IMToolbar where Trailing == EmptyView {
    /// No trailing slot — the leading cluster plus title. Spell out the
    /// `leading:` label: an unlabeled trailing closure is the trailing cluster.
    @_disfavoredOverload
    public init(
        title: String,
        @ViewBuilder leading: () -> Leading
    ) where Center == Text {
        self.init(title: title, leading: leading, trailing: { EmptyView() })
    }

    /// No trailing slot and no title — the leading cluster only. Spell out the
    /// `leading:` label: an unlabeled trailing closure is the trailing cluster.
    @_disfavoredOverload
    public init(
        @ViewBuilder leading: () -> Leading
    ) where Center == EmptyView {
        self.init(leading: leading, trailing: { EmptyView() })
    }
}

extension IMToolbar where Leading == EmptyView, Trailing == EmptyView, Center == Text {
    /// Header-only toolbar — just the centered title.
    public init(title: String) {
        self.init(title: title, leading: { EmptyView() }, trailing: { EmptyView() })
    }
}

// MARK: - Previews

struct ToolbarPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Full toolbar: leading + title + trailing
            IMToolbar(title: "Inbox") {
                IMToolbarButton(systemImage: "line.3.horizontal", accessibilityLabel: "Menu") {}
            } trailing: {
                IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose") {}
            }

            // Title only
            IMToolbar(title: "Library")

            // Leading only
            IMToolbar(leading: {
                IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back") {}
            })

            // Disabled chip + prominent hero button (media transport play).
            HStack(spacing: IMTheme.Spacing.xl) {
                IMToolbarButton(
                    systemImage: "square.and.pencil",
                    accessibilityLabel: "Compose unavailable"
                ) {}
                .disabled(true)
                IMToolbarButton(
                    systemImage: "play.fill",
                    size: .prominent,
                    accessibilityLabel: "Play"
                ) {}
            }
        }
        .padding(.vertical, IMTheme.Spacing.lg)
    }
}

#Preview("Toolbar") {
    ToolbarPreviewContent()
        .background(IMTheme.Surface.page)
}

#Preview("Toolbar · Dark") {
    ToolbarPreviewContent()
        .background(IMTheme.Surface.page)
        .preferredColorScheme(.dark)
}
