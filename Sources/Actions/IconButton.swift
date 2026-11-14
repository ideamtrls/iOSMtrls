import SwiftUI

/// Icon-only button with a proper tap target. Bare SF Symbol in primary
/// text color — no fill, no chrome. Use anywhere a tappable icon belongs:
/// transport controls in a media player, secondary actions inline with
/// content, navigation affordances that aren't toolbar chips.
///
/// **Sizes** — `small`: 32pt frame / 16pt glyph; `medium` (default):
/// 44pt / 22pt; `large`: 56pt / 28pt. Every size takes taps across at least
/// 44 × 44 pt (the HIG minimum) — `small` extends its hit area past its frame
/// without changing layout.
///
/// **Large text** — the glyph is a fixed point size, so at accessibility text
/// sizes a long press shows it, with `accessibilityLabel`, in the Large
/// Content Viewer.
///
/// **Active state** — defaults to `true`: the *active* look is the plain,
/// not-muted glyph, so a bare `IMIconButton` reads as a normal button. Pass
/// `active: false` to render the glyph in the muted `IMTheme.Icon.muted`
/// color, a toggled-off state marker (shuffle-off, repeat-off) that doesn't
/// disable the button. (Note the inverted default versus `IMCardButton` /
/// `IMActionGridButton`, whose `active` defaults to `false` and *highlights*
/// when true — those toggle *on*, this one toggles *off*.)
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
    public let systemImage: String
    public let accessibilityLabel: String
    public var size: IMIconButtonSize
    public var active: Bool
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
        badge: IMBadge.Content? = nil,
        badgeTint: Color = .primary,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.size = size
        self.active = active
        self.badge = badge
        self.badgeTint = badgeTint
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            // The icon sits in its own subview sized to the glyph, so a badge
            // overlay anchors to the glyph's edge rather than the outer
            // tap-target frame (where the badge would float in dead space).
            Image(systemName: systemImage)
                .font(.system(size: size.iconSize, weight: .semibold))
                .foregroundStyle(foregroundColor)
                .overlay(alignment: .topTrailing) {
                    if let badge {
                        IMBadge(content: badge, tint: badgeTint)
                            .alignmentGuide(.top) { d in d[VerticalAlignment.center] }
                            .alignmentGuide(.trailing) { d in d[HorizontalAlignment.center] }
                    }
                }
                .frame(width: size.tapSize, height: size.tapSize)
                // Takes taps across at least 44 × 44 pt, so `.small` still
                // meets the HIG minimum without growing its 32 pt frame.
                .imMinimumHitArea()
        }
        .buttonStyle(IMGlyphPressStyle())
        .accessibilityLabel(accessibilityLabel)
        // The glyph doesn't grow with text size, so a long press at
        // accessibility sizes shows it in the Large Content Viewer.
        .accessibilityShowsLargeContentViewer {
            Label(accessibilityLabel, systemImage: systemImage)
        }
    }

    private var foregroundColor: AnyShapeStyle {
        if !isEnabled { return AnyShapeStyle(IMTheme.Icon.disabled) }
        if !active { return AnyShapeStyle(IMTheme.Icon.muted) }
        return AnyShapeStyle(IMTheme.Text.primary)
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

            // Active / inactive (muted) / disabled
            HStack(spacing: IMTheme.Spacing.lg) {
                IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle on") {}
                IMIconButton(systemImage: "shuffle", active: false, accessibilityLabel: "Shuffle off") {}
                IMIconButton(systemImage: "shuffle", accessibilityLabel: "Shuffle unavailable") {}
                    .disabled(true)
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
