import SwiftUI

/// Top action strip that floats over the page substrate the same way
/// `IMPanel`'s title bar does — no fill, no hairline, just leading and
/// trailing slots flanking an optionally centered title. Pair with
/// `IMToolbarButton` for the round surface-chip affordances that read as part
/// of the system; raw SwiftUI buttons compose too if you want flat label-only
/// actions.
///
/// Visual only — taps inside each slot stay with the caller's content.
///
/// ```
/// IMToolbar(title: "Inbox") {
///     IMToolbarButton(systemImage: "line.3.horizontal") { … }
/// } trailing: {
///     IMToolbarButton(systemImage: "square.and.pencil") { … }
/// }
/// ```
///
/// Supply a `center` `@ViewBuilder` slot for fully custom center content —
/// the optical-centering ZStack keeps the center view independent of the
/// leading/trailing cluster widths. The `title:` string inits render the
/// standard headline-styled `Text` into the slot.
public struct IMToolbar<Leading: View, Trailing: View, Center: View>: View {
    @ViewBuilder public var leading: () -> Leading
    @ViewBuilder public var trailing: () -> Trailing
    /// Content rendered at the center of the toolbar, independent of the
    /// leading/trailing cluster widths.
    @ViewBuilder public var center: () -> Center
    @Environment(\.imTokens) private var tokens

    /// Designated init — supply a fully custom `center` slot.
    public init(
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder trailing: @escaping () -> Trailing,
        @ViewBuilder center: @escaping () -> Center
    ) {
        self.leading = leading
        self.trailing = trailing
        self.center = center
    }

    public var body: some View {
        ZStack {
            // Centered content is independent of the edge clusters' widths so it
            // stays optically centered regardless of how many leading/trailing
            // items the caller supplied. Same trick as `IMPanel`'s title bar.
            center()

            HStack {
                leading()
                Spacer(minLength: tokens.spacing.md)
                trailing()
            }
        }
        // Padding rhythm mirrors `IMPanel`'s title bar via `tokens.titleBarInsets`
        // so the two read as the same primitive when stacked or used side-by-side.
        .padding(tokens.titleBarInsets)
        .frame(maxWidth: .infinity)
    }
}

/// Round surface-chip button for `IMToolbar` (and `IMPanel`) action slots.
/// A circle filled with `IMTheme.Surface.primary` and lifted by
/// `.imElevation(.low)`, with a dark-mode `selectionRing` hairline so the chip
/// reads against the near-black page. Same visual recipe at both sizes:
/// `.regular` is the 36×36 toolbar chip; `.prominent` is a 60pt circle with a
/// proportionally larger glyph for a hero action (e.g. a media play/pause).
/// One implementation, used by both the toolbar and the panel's back button so
/// circle-chip affordances stay identical across the system.
///
/// `disabled: true` greys the glyph to `IMTheme.Icon.disabled` and stops taps.
///
/// For an icon-first compact button that lives *inside* a card's action row,
/// use `IMCardButton` instead — it's deliberately flat (no fill, no shadow)
/// because the surrounding `.imCard()` already supplies those.
public struct IMToolbarButton: View {
    public let systemImage: String
    public let size: IMToolbarButtonSize
    public let role: ButtonRole?
    public let disabled: Bool
    public let accessibilityLabel: String
    public let action: () -> Void
    @Environment(\.imTokens) private var tokens

    public init(
        systemImage: String,
        size: IMToolbarButtonSize = .regular,
        role: ButtonRole? = nil,
        disabled: Bool = false,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.size = size
        self.role = role
        self.disabled = disabled
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(role: role, action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size.iconSize, weight: .semibold))
                .foregroundStyle(glyphColor)
                .frame(width: size.diameter, height: size.diameter)
                .background(Circle().fill(IMTheme.Surface.primary))
                // Dark-mode-only `selectionRing` hairline drawn between the
                // fill and the two-layer `.imElevation(.low)` shadow, so the
                // chip registers against the near-black page.
                .imElevatedHairline(Circle())
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .accessibilityLabel(accessibilityLabel)
    }

    /// Glyph color precedence: disabled greys out, then a destructive role
    /// reddens, otherwise the standard primary text color — the shared control
    /// cascade so toolbar chips can't drift from filled/ghost buttons.
    private var glyphColor: Color {
        IMTheme.controlForeground(enabled: !disabled, role: role, semantic: tokens.semantic)
    }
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
/// `IMPanel`'s trailing accessory slot, so circle-chip affordances stay
/// identical across the system.
enum IMToolbarChipMetrics {
    /// Chip diameter — also sizes `IMPanel`'s trailing slot so accessories align.
    static let size: CGFloat = 36

    /// Glyph point size, proportioned for the 36pt chip.
    static let iconSize: CGFloat = 18
}

// MARK: - String convenience inits

extension IMToolbar {
    /// Renders the title (when non-nil) into the `center` slot as a
    /// headline-styled `Text` in `IMTheme.Text.primary`.
    public init(
        title: String? = nil,
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) where Center == AnyView {
        self.init(leading: leading, trailing: trailing) {
            AnyView(
                Group {
                    if let title {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                    }
                }
            )
        }
    }
}

// MARK: - Empty leading/trailing slot convenience inits

extension IMToolbar where Leading == EmptyView {
    /// No leading slot — title string path.
    public init(
        title: String? = nil,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) where Center == AnyView {
        self.init(title: title, leading: { EmptyView() }, trailing: trailing)
    }

    /// No leading slot — custom `center` slot.
    public init(
        @ViewBuilder trailing: @escaping () -> Trailing,
        @ViewBuilder center: @escaping () -> Center
    ) {
        self.init(leading: { EmptyView() }, trailing: trailing, center: center)
    }
}

extension IMToolbar where Trailing == EmptyView {
    /// No trailing slot — title string path.
    public init(
        title: String? = nil,
        @ViewBuilder leading: @escaping () -> Leading
    ) where Center == AnyView {
        self.init(title: title, leading: leading, trailing: { EmptyView() })
    }

    /// No trailing slot — custom `center` slot.
    public init(
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder center: @escaping () -> Center
    ) {
        self.init(leading: leading, trailing: { EmptyView() }, center: center)
    }
}

extension IMToolbar where Leading == EmptyView, Trailing == EmptyView {
    /// Header-only toolbar — title is required (the receiver has no
    /// leading/trailing slots, so a nil title would render nothing useful).
    /// The leading/trailing-bearing convenience inits take `String?` instead,
    /// since their slot content keeps a no-title toolbar useful.
    public init(title: String) where Center == AnyView {
        self.init(title: title as String?, leading: { EmptyView() }, trailing: { EmptyView() })
    }

    /// No leading or trailing slots — custom `center` slot.
    public init(
        @ViewBuilder center: @escaping () -> Center
    ) {
        self.init(leading: { EmptyView() }, trailing: { EmptyView() }, center: center)
    }
}

// MARK: - Previews

private struct ToolbarPreviewContent: View {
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
                    disabled: true,
                    accessibilityLabel: "Compose unavailable"
                ) {}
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
