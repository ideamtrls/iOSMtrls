import SwiftUI

/// Icon-only button with a proper tap target. Bare SF Symbol in primary
/// text color — no fill, no chrome. Use anywhere a tappable icon belongs:
/// transport controls in a media player, secondary actions inline with
/// content, navigation affordances that aren't toolbar chips.
///
/// **Text form** — `init(label:…)` shows a short value as text in place of
/// the glyph, for a value that sits in a row of icon buttons (a playback
/// speed, "1.25×"). The text takes the glyph's point size and weight, so it
/// lines up with the symbols beside it, on one line that never wraps or
/// truncates, with monospaced digits so the value doesn't shift as it
/// changes. Its frame is the size's height and at least as wide; press
/// feedback and hit area are the glyph form's. `accessibilityLabel` names it
/// for VoiceOver apart from the visible text ("Playback speed, 1.25 times").
///
/// **Sizes** — `small`: 32pt frame / 16pt glyph; `medium` (default):
/// 44pt / 22pt; `large`: 56pt / 28pt. Every size takes taps across at least
/// 44 × 44 pt (the HIG minimum) — `small` extends its hit area past its frame
/// without changing layout.
///
/// **Large text** — the glyph and the text are a fixed point size, so at
/// accessibility text sizes a long press shows them in the Large Content
/// Viewer: the glyph with `accessibilityLabel`, the text as it reads.
///
/// **Active state** — defaults to `true`: the *active* look is the plain,
/// not-muted glyph, so a bare `IMIconButton` reads as a normal button. Pass
/// `active: false` to render the glyph in the muted `IMTheme.Icon.muted`
/// color, a toggled-off state marker (shuffle-off, repeat-off) that doesn't
/// disable the button. (Note the inverted default versus `IMCardButton` /
/// `IMActionGridButton`, whose `active` defaults to `false` and *highlights*
/// when true — those toggle *on*, this one toggles *off*.)
///
/// **On state** — `isOn` makes the button a toggle: on, it's tinted with the
/// accent (`Color.accentColor`), and on frosted glass with
/// `IMTheme.Frosted.tint`, which holds 4.5:1 there; VoiceOver hears a toggle button with its state, as it hears SwiftUI's
/// button-style `Toggle`. Use it for a mode that's on while something runs —
/// a sleep timer — with an action that changes it. `nil`, the default, is a
/// plain button with no toggle semantics. On outranks `active: false`.
///
/// **Disabled state** — honors `.disabled(_:)` like any `Button`: a disabled
/// environment greys the glyph to `IMTheme.Icon.disabled` (over the muted
/// inactive look) and stops taps.
///
/// **Badges** — badges anchor to the glyph corner (not the outer tap target)
/// so they don't float in dead space. `badgeTint` defaults to the primary
/// label color; pass `IMTheme.destructive` explicitly for
/// notification counts where red conveys urgency.
///
/// Sibling primitives, when to reach for which:
/// - `IMCardButton`: caption-sized muted icon for social-feed-style action
///   rows inside cards (`[reply 12] [share]`). Deliberately flat and quiet.
/// - `IMToolbarButton`: 36×36 round chip with surface fill and elevation,
///   for toolbars and panel title bars.
/// - `IMActionGridButton`: 76pt tall tile with icon and label for the grids
///   inside `.imActionsOverlay`.
/// - `IMFloatingActionButton`: 56pt circular FAB with a fixed plus icon.
public struct IMIconButton: View {
    /// The SF Symbol the glyph form shows; `nil` for the text form.
    public let systemImage: String?
    /// The text the text form shows; `nil` for the glyph form.
    public let label: String?
    public let accessibilityLabel: String
    public var size: IMIconButtonSize
    public var active: Bool
    /// `nil` for a plain button; `true` or `false` for a toggle in that state.
    public var isOn: Bool?
    public var badge: IMBadge.Content?
    public var badgeTint: Color
    public let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    /// `badgeTint` defaults to the primary label color rather than IMBadge's
    /// own `.destructive` default. Icon-button badges are usually state
    /// markers (repeat-one, on/off variant) where red reads as an error;
    /// pass `IMTheme.destructive` explicitly for true notification counts.
    public init(
        systemImage: String,
        size: IMIconButtonSize = .medium,
        active: Bool = true,
        isOn: Bool? = nil,
        badge: IMBadge.Content? = nil,
        badgeTint: Color = .primary,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.label = nil
        self.size = size
        self.active = active
        self.isOn = isOn
        self.badge = badge
        self.badgeTint = badgeTint
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    /// The text form: `label` in place of the glyph, for a short value in a
    /// row of icon buttons. `accessibilityLabel` is what VoiceOver speaks, so
    /// it names the value in words.
    ///
    /// ```swift
    /// IMIconButton(label: "1.25×", accessibilityLabel: "Playback speed, 1.25 times") {
    ///     cycleSpeed()
    /// }
    /// ```
    public init(
        label: String,
        size: IMIconButtonSize = .medium,
        active: Bool = true,
        isOn: Bool? = nil,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = nil
        self.label = label
        self.size = size
        self.active = active
        self.isOn = isOn
        self.badge = nil
        self.badgeTint = .primary
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            face
                // Takes taps across at least 44 × 44 pt, so `.small` still
                // meets the HIG minimum without growing its 32 pt frame.
                .imMinimumHitArea()
        }
        .buttonStyle(IMGlyphPressStyle())
        .accessibilityLabel(accessibilityLabel)
        .modifier(IMIconButtonToggleState(isOn: isOn))
        // The glyph and the text don't grow with text size, so a long press
        // at accessibility sizes shows them in the Large Content Viewer.
        .accessibilityShowsLargeContentViewer {
            if let label {
                Text(label)
            } else if let systemImage {
                Label(accessibilityLabel, systemImage: systemImage)
            }
        }
    }

    @ViewBuilder
    private var face: some View {
        if let label {
            // At the glyph's point size and weight, so the text lines up with
            // the symbols beside it. The frame takes its ideal width, so the
            // text is one line that never wraps or truncates however narrow
            // the row, and the hit area spans all of it.
            Text(label)
                .font(.system(size: size.iconSize, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .foregroundStyle(Self.foreground(enabled: isEnabled, active: active, isOn: isOn))
                .frame(minWidth: size.tapSize)
                .frame(height: size.tapSize)
                .fixedSize()
        } else if let systemImage {
            // The icon sits in its own subview sized to the glyph, so a badge
            // overlay anchors to the glyph's edge rather than the outer
            // tap-target frame (where the badge would float in dead space).
            Image(systemName: systemImage)
                .font(.system(size: size.iconSize, weight: .semibold))
                .foregroundStyle(Self.foreground(enabled: isEnabled, active: active, isOn: isOn))
                .overlay(alignment: .topTrailing) {
                    if let badge {
                        IMBadge(content: badge, tint: badgeTint)
                            .alignmentGuide(.top) { d in d[VerticalAlignment.center] }
                            .alignmentGuide(.trailing) { d in d[HorizontalAlignment.center] }
                    }
                }
                .frame(width: size.tapSize, height: size.tapSize)
        }
    }

    /// Disabled greys whatever the state; on takes the accent, and
    /// `IMTheme.Frosted.tint` on glass; inactive mutes.
    static func foreground(enabled: Bool, active: Bool, isOn: Bool?) -> AnyShapeStyle {
        if !enabled { return AnyShapeStyle(IMTheme.Icon.disabled) }
        if isOn == true { return AnyShapeStyle(IMTextStyle.tint) }
        if !active { return AnyShapeStyle(IMTheme.Icon.muted) }
        return AnyShapeStyle(IMTheme.Text.primary)
    }
}

/// A toggle's semantics for an `IMIconButton` with an on state: the toggle
/// trait and a value of "1" or "0", which is how SwiftUI's button-style
/// `Toggle` reads. A plain button gets neither.
private struct IMIconButtonToggleState: ViewModifier {
    let isOn: Bool?

    func body(content: Content) -> some View {
        if let isOn {
            content
                .accessibilityAddTraits(.isToggle)
                .accessibilityValue(Text(verbatim: isOn ? "1" : "0"))
        } else {
            content
        }
    }
}

/// Size variants for `IMIconButton`. `medium` (44pt frame, 22pt glyph)
/// is the default — meets the iOS HIG minimum and works in most contexts.
/// Pick `small` for compact toolbars/rows where space is tight (its hit area
/// still extends to 44 × 44 pt), and `large` for prominent media-control rows
/// where the icon is the primary affordance.
public enum IMIconButtonSize: Sendable {
    /// 32 pt frame, 16 pt glyph — compact toolbars and dense rows. Its hit
    /// area extends past the frame to 44 × 44 pt.
    case small
    /// 44 pt frame, 22 pt glyph — the HIG-minimum default.
    case medium
    /// 56 pt frame, 28 pt glyph — prominent media-control rows.
    case large

    fileprivate var tapSize: CGFloat {
        switch self {
        case .small:  return 32
        case .medium: return 44
        case .large:  return 56
        }
    }

    fileprivate var iconSize: CGFloat {
        switch self {
        case .small:  return 16
        case .medium: return 22
        case .large:  return 28
        }
    }
}

// MARK: - Previews

struct IconButtonPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Size variants
            HStack(spacing: IMTheme.Spacing.lg) {
                IMIconButton(systemImage: "play.fill", size: .small, accessibilityLabel: "Play") {}
                IMIconButton(systemImage: "play.fill", size: .medium, accessibilityLabel: "Play") {}
                IMIconButton(systemImage: "play.fill", size: .large, accessibilityLabel: "Play") {}
            }

            // Text form: a value among glyphs
            HStack(spacing: IMTheme.Spacing.lg) {
                IMIconButton(systemImage: "gobackward.15", accessibilityLabel: "Back 15 seconds") {}
                IMIconButton(label: "1.25×", accessibilityLabel: "Playback speed, 1.25 times") {}
                IMIconButton(systemImage: "goforward.30", accessibilityLabel: "Forward 30 seconds") {}
            }

            // Active / inactive (muted) / disabled; on (accent) and off
            HStack(spacing: IMTheme.Spacing.lg) {
                IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle on") {}
                IMIconButton(systemImage: "shuffle", active: false, accessibilityLabel: "Shuffle off") {}
                IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle unavailable") {}
                    .disabled(true)
                IMIconButton(systemImage: "moon.zzz", isOn: true, accessibilityLabel: "Sleep timer") {}
                IMIconButton(systemImage: "moon.zzz", isOn: false, accessibilityLabel: "Sleep timer") {}
            }

            // Badges: state marker (default tint) and notification count
            HStack(spacing: IMTheme.Spacing.lg) {
                IMIconButton(
                    systemImage: "repeat",
                    badge: .count(1),
                    accessibilityLabel: "Repeat one"
                ) {}
                IMIconButton(
                    systemImage: "bell",
                    badge: .count(3),
                    badgeTint: IMTheme.destructive,
                    accessibilityLabel: "Notifications, 3 unread"
                ) {}
                IMIconButton(
                    systemImage: "tray",
                    badge: .dot,
                    badgeTint: IMTheme.destructive,
                    accessibilityLabel: "Inbox, new items"
                ) {}
            }
        }
        .padding()
        .background(IMTheme.Surface.page)
    }
}

#Preview("IconButton") {
    IconButtonPreviewContent()
}

#Preview("IconButton · Dark") {
    IconButtonPreviewContent()
        .preferredColorScheme(.dark)
}
