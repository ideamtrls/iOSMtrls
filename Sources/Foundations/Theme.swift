import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Design tokens shared across iOSMtrls primitives. Static enum form is Apple's
/// own namespacing pattern (`UIFont.TextStyle`, `UIColor.systemBackground`).
public enum IMTheme {
    // MARK: - Surfaces

    public enum Surface {
        /// Pill / circle background for floating surfaces (URL bar, action
        /// grid, panel buttons). Maps to `UIColor.systemBackground`: pure
        /// white in light mode, pure black in dark mode. Floating surfaces
        /// are intentionally inverted from typical Apple layering — they sit
        /// on top of brighter content rather than being a lifted variant of
        /// the page background. Shadows still cast onto the brighter
        /// substrate so they remain visible.
        public static let primary = Color(uiColor: .systemBackground)

        /// Page background behind floating surfaces. Light mode uses Apple's
        /// `secondarySystemBackground` (RGB 242,242,247). Dark mode uses a
        /// custom off-black (RGB 20,20,22) — deliberately darker than Apple's
        /// lifted gray elevation tone (28,28,30), and light enough above pure
        /// black that the pure-black `Surface.primary` cards stand out against
        /// it, while still registering as floating layers via their drop shadow.
        public static let page = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 20/255, green: 20/255, blue: 22/255, alpha: 1)
                : UIColor.secondarySystemBackground
        })
    }

    // MARK: - Frosted surface

    /// The frosted surface recipe — `IMSurfaceFill.frosted`, the app's
    /// surface setting (`IMTokens.surfaceFill`) — the tint pieces sitting on
    /// frost draw, and the colors content on them uses. A frosted surface blurs what's behind it
    /// at `blurRadius`, lays `fill` over the blur, and outlines itself with
    /// `edge`; its shadow falls outside the shape only. A tinted piece lays
    /// `embeddedFill` over the frost with no blur, outlined with `edge`.
    public enum Frosted {
        /// The frosted fill over the blur: `Surface.primary`, translucent —
        /// white at 0.6 in light mode, black at 0.5 in dark mode. The light
        /// fill keeps `Text.primary`, `secondaryText` and `tint` at 4.5:1 or
        /// better even over near-black art.
        public static let fill = Color(uiColor: UIColor { trait in
            UIColor.systemBackground.resolvedColor(with: trait)
                .withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.5 : 0.6)
        })

        /// The tint: what a piece sitting on frost draws in a frosted app — a
        /// field, row, button or chip in a frosted card or on a sheet.
        /// `Surface.primary`, translucent — white at 0.6 in light mode, black
        /// at 0.5 in dark mode — drawn with no blur of its own over the
        /// frost, with the `edge` hairline, so it reads as the solid surface
        /// made frosty. Laid over `fill` over art at the default washes, it
        /// holds `secondaryText` and `tint` at 4.5:1 or better in both modes.
        /// Its own color, so retuning it never moves `fill`.
        public static let embeddedFill = Color(uiColor: UIColor { trait in
            UIColor.systemBackground.resolvedColor(with: trait)
                .withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.5 : 0.6)
        })

        /// The hairline outlining a frosted surface, in both modes: white at
        /// 0.6 in light mode, white at 0.15 in dark mode. It takes the place
        /// of the solid surface's dark-mode `selectionRing` hairline.
        public static let edge = adaptiveWhite(dark: 0.15, light: 0.6)

        /// A lifted row on a frosted surface (the playing track): white at
        /// 0.5 in light mode, white at 0.12 in dark mode, over the surface's
        /// own fill.
        public static let highlight = adaptiveWhite(dark: 0.12, light: 0.5)

        /// Secondary text on a frosted surface — darker than
        /// `Text.secondary` in light mode (`#2C2C2E`) and lighter in dark mode
        /// (`#D1D1D6`), so it holds its contrast over the tinted frost.
        public static let secondaryText = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 209/255, green: 209/255, blue: 214/255, alpha: 1)
                : UIColor(red: 44/255, green: 44/255, blue: 46/255, alpha: 1)
        })

        /// Links, on states and tinted glyphs on a frosted surface, where the
        /// stock accent fails contrast: `#004A99` in light mode, `#6CB0FF` in
        /// dark. Over art at the default washes it holds 4.5:1 on `fill` and
        /// on `highlight` in both modes — at worst 6.5:1 on the light fill
        /// over a black cover and 4.5:1 on the dark highlight over a white
        /// one. The library's own tinted controls take it on frost by
        /// themselves (`IMIconButton`'s on state); use it for an app's own
        /// tinted text and glyphs there.
        public static let tint = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0x6C / 255, green: 0xB0 / 255, blue: 0xFF / 255, alpha: 1)
                : UIColor(red: 0x00 / 255, green: 0x4A / 255, blue: 0x99 / 255, alpha: 1)
        })

        /// Backdrop blur radius under a frosted surface, in points. Pure
        /// Gaussian (`IMBackdropBlur`), with no tint or saturation boost.
        public static let blurRadius: CGFloat = 24

        /// A white color whose alpha is trait-adaptive. Shared by `edge` and
        /// `highlight`.
        private static func adaptiveWhite(dark: Double, light: Double) -> Color {
            Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
                ? UIColor.white.withAlphaComponent(dark)
                : UIColor.white.withAlphaComponent(light) })
        }
    }

    // MARK: - Text

    public enum Text {
        /// Primary text and icon color. Resolves from what it sits on
        /// (`IMContentBackground`): the system's primary label on the page,
        /// cards and frost; the art's tone on art.
        public static let primary = IMTextStyle(.primary)

        /// Secondary text color for subtitles, captions, and supporting copy.
        /// Resolves from what it sits on (`IMContentBackground`): the
        /// system's secondary label on the page and solid cards,
        /// `Frosted.secondaryText` on frost, and a secondary that holds 4.5:1
        /// on art.
        public static let secondary = IMTextStyle(.secondary)
    }

    // MARK: - Typography

    /// Type roles shared across the system. Each is a system text style, so
    /// every role scales with Dynamic Type. These are the defaults that seed
    /// the overridable `IMTokens.Typography` set; components read the live
    /// set from the environment, so re-tune a role with `.imTokens { … }`
    /// rather than reading these statics in a component.
    public enum Typography {
        /// Screen title — `IMPageHeader`. Bold `.title`.
        public static let pageTitle: Font = .title.weight(.bold)

        /// Group label — `IMSectionHeader`, and through it `IMFieldLabel`.
        /// Semibold `.callout` (16 pt at the default text size), drawn in
        /// `IMTheme.Text.secondary`.
        public static let sectionHeader: Font = .callout.weight(.semibold)

        /// Headline title of a row-shaped item — `IMListRow`, the labeled-
        /// content and picker rows, the slider and progress-bar labels, the
        /// card disclosure header, timeline entries, and banners.
        public static let rowTitle: Font = .headline

        /// Running text and control labels — the `LabeledContent` row value
        /// and the filled and ghost button labels (each at its own weight).
        public static let body: Font = .body

        /// Supporting text — list-row and timeline subtitles, banner
        /// messages, card-button, action-grid, tag, and chip labels (tags and
        /// chips at semibold), spinner labels, slider text decorations.
        public static let caption: Font = .caption

        /// Code and identifiers. Monospaced `.footnote`.
        public static let code: Font = .system(.footnote, design: .monospaced)
    }

    // MARK: - Icon

    public enum Icon {
        /// Muted glyph color (e.g., clear-X button in a text field).
        public static let muted = Color.secondary

        /// Disabled-state icon color for action grid buttons.
        public static let disabled = Color.secondary.opacity(0.5)
    }

    // MARK: - Control foreground

    /// Foreground color for a control's label or glyph, by the precedence every
    /// filled/ghost button and toolbar button shares: a disabled control greys
    /// to `Icon.disabled`, a `.destructive` role reddens to the overridable
    /// `semantic.destructive` token (with the reds that hold on frost and on
    /// art), otherwise the standard `Text.primary` — the last two resolving
    /// from what the control sits on.
    /// Centralizes the cascade so those sites can't drift.
    static func controlForeground(enabled: Bool, role: ButtonRole?) -> AnyShapeStyle {
        if !enabled { return AnyShapeStyle(IMTheme.Icon.disabled) }
        if role == .destructive { return AnyShapeStyle(IMTextStyle.destructive) }
        return AnyShapeStyle(IMTheme.Text.primary)
    }

    // MARK: - Shadow

    public enum Shadow {
        /// Two-layer drop shadow — near layer (tight, close to surface).
        /// Trait-adaptive: light mode keeps the soft 10% cast onto the
        /// light-gray page; dark mode runs far stronger because a black
        /// shadow must register against the near-black `Surface.page`
        /// (RGB 20,20,22). Used directly by `IMElevation` — most callers
        /// should use `.imElevation(.low)` instead.
        public static let near = adaptiveBlack(dark: 0.55, light: 0.10)

        /// Two-layer drop shadow — far layer (soft, wider cast).
        /// Trait-adaptive like `near` (dark 0.45 / light 0.08).
        public static let far = adaptiveBlack(dark: 0.45, light: 0.08)

        /// Text-legibility shadow — near layer. Paired with `textFar` by
        /// `.imElevation(.text)` so floating labels (`IMSectionHeader`) stay
        /// readable over `IMBackdropBlur` and busy substrates.
        public static let textNear = Color.black.opacity(0.12)

        /// Text-legibility shadow — far layer.
        public static let textFar = Color.black.opacity(0.10)

        /// A black shadow color whose alpha is trait-adaptive — heavier in
        /// dark mode so the cast registers against the near-black
        /// `Surface.page`, lighter in light mode. Shared by the `near`/`far`
        /// drop-shadow layers.
        private static func adaptiveBlack(dark: Double, light: Double) -> Color {
            Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
                ? UIColor.black.withAlphaComponent(dark)
                : UIColor.black.withAlphaComponent(light) })
        }
    }

    // MARK: - Decoration

    /// Selection-ring stroke color for selected rows / cards. Asymmetric by
    /// design: light mode uses `systemGray3` (~`rgba(199,199,204)`), a soft
    /// gray that sits gently on the white surface. Dark mode uses
    /// `systemGray4` (~`rgba(58,58,60)`), a dark gray bright enough to
    /// define pure-black `Surface.primary` against the dark page without
    /// glowing. Selection should feel like a quiet hint of state, not a
    /// border that fights the card.
    public static let selectionRing = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor.systemGray4
            : UIColor.systemGray3
    })

    /// The dark-mode outline of a solid control — filled buttons and toolbar
    /// chips — inside a black card, in place of `selectionRing`:
    /// `systemGray2` (~`rgba(99,99,102)`), a step brighter, so a black control
    /// still reads as raised on black. On the page or on a sheet's frost a
    /// control keeps `selectionRing`, like the cards around it. Light mode
    /// draws no outline (the shadow separates the surface); the light value
    /// is `selectionRing`'s.
    public static let controlOutline = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor.systemGray2
            : UIColor.systemGray3
    })

    /// Hairline divider color matching iOS system separator.
    public static let separator = Color(uiColor: .separator)

    // MARK: - Semantic

    /// Tint for destructive actions (delete, remove, sign out).
    public static let destructive = Color.red

    /// Tint for success / confirmation states (checkmarks, downloaded).
    public static let success = Color.green

    /// Tint for warnings and attention-grabbing states.
    public static let warning = Color.yellow

    // MARK: - Press feedback

    /// Hit-state overlay color for pressable surfaces (button styles, tappable
    /// rows). Applied on top of `Surface.primary` while a press is active.
    public static let press = Color.primary.opacity(0.08)

    /// Subtle neutral fill for resting affordances — `IMTag`'s `.neutral`
    /// tint, a remote image's placeholder, the calendar's selected day and
    /// the segmented control's track in a solid app. Same recipe as `press`
    /// but a distinct role: `press` is a transient hit-state overlay, this
    /// is a resting fill. An unselected chip takes the stronger
    /// `quietChipFill`.
    public static let neutralFill = Color.primary.opacity(0.08)

    /// The quiet chip: the resting fill of an unselected chip in a solid
    /// app. `Color.primary` at 0.16, twice `neutralFill`, so the chip reads
    /// as a filled pill on a white card and on the page alike while staying
    /// clearly quieter than a selected chip's accent.
    static let quietChipFill = Color.primary.opacity(0.16)

    /// The chosen segment of a segmented control in a solid app, a flat
    /// pill on its `neutralFill` track: `Surface.primary` (white) in light
    /// mode and `systemGray2` (~`rgb(99,99,102)`) in dark mode, close to the
    /// gray iOS gives the chosen segment there, where a black pill would
    /// sink into the dark track. Opaque in both modes.
    static let segmentThumbFill = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor.systemGray2
            : UIColor.systemBackground
    })

    /// The label inks of `IMTag`'s charged tones: text-grade shades of the
    /// stock semantic colors, each holding 4.5:1 over its tone's own wash on
    /// every surface a tag stands on — the solid card, the page, frost on the
    /// backdrop and the tint — in both modes. In light mode each is a darker
    /// shade of the system hue; in dark mode the system color where it holds,
    /// lifted toward white where it doesn't. The hardest base is frost over
    /// art at the default washes: over a black cover in light mode, over a
    /// white one in dark. A tag labels in its ink while its role keeps the
    /// stock color; an app's own semantic color labels it as given.
    /// `destructive` is also the stock red of a destructive label on frost
    /// (`IMTextStyle`'s destructive role on `.frosted`).
    enum TagInk {
        /// `#0059A5` light, `#28A2FF` dark. At worst 4.76:1 (light, frost
        /// over a black cover) and 4.78:1 (dark, frost over a white cover).
        static let info = ink(light: sRGB(0x0059A5), dark: sRGB(0x28A2FF))

        /// `#1C682F` light, the system green dark. At worst 4.77:1 (light,
        /// frost over a black cover) and 5.58:1 (dark, frost over a white
        /// cover).
        static let success = ink(light: sRGB(0x1C682F), dark: .systemGreen)

        /// `#725B00` light, the system yellow dark. At worst 4.79:1 (light,
        /// frost over a black cover) and 6.72:1 (dark, frost over a white
        /// cover).
        static let warning = ink(light: sRGB(0x725B00), dark: .systemYellow)

        /// `#A62528` light, `#FF696B` dark. At worst 4.78:1 (light, frost
        /// over a black cover) and 4.77:1 (dark, frost over a white cover)
        /// under the tag's wash; as a destructive label straight on frost,
        /// 5.51:1 and 5.39:1.
        static let destructive = ink(light: sRGB(0xA62528), dark: sRGB(0xFF696B))

        /// The ink of `role`.
        static func color(_ role: IMSemantic) -> Color {
            switch role {
            case .info:        return info
            case .success:     return success
            case .warning:     return warning
            case .destructive: return destructive
            }
        }

        /// `light` in light mode, `dark` in dark mode.
        private static func ink(light: UIColor, dark: UIColor) -> Color {
            Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
        }

        /// An opaque sRGB color from its `0xRRGGBB` value.
        private static func sRGB(_ hex: Int) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
                    green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255,
                    alpha: 1)
        }
    }

    /// Label dim levels applied while a press is active, by affordance
    /// weight: filled surface buttons dim least (the `press` overlay is
    /// already providing feedback), ghost labels more, bare glyphs
    /// (`IMCardButton`, `IMIconButton`) most.
    public enum Press {
        /// Opacity for filled surface buttons while pressed. Least dim because
        /// the `press` overlay already provides visual feedback.
        public static let surfaceOpacity: Double = 0.85
        /// Opacity for ghost-style label buttons while pressed.
        public static let ghostOpacity: Double = 0.6
        /// Opacity for bare glyph buttons (`IMCardButton`, `IMIconButton`) while
        /// pressed — most dim since there is no fill overlay.
        public static let glyphOpacity: Double = 0.5
    }

    // MARK: - Overlay treatment

    /// Shared recipe for full-screen modal overlays (`.imActionsOverlay`,
    /// `.imLoadingOverlay`, `.imAlert`): a pure Gaussian backdrop blur plus a
    /// dark-mode-only black scrim. Centralized so "the world is paused"
    /// reads identically behind every modal layer.
    public enum Overlay {
        /// Default `IMBackdropBlur` radius. Roughly the blur strength of the
        /// system `.systemThinMaterial`.
        public static let blurRadius: CGFloat = 20

        /// Dark-mode scrim opacity layered over the blur.
        public static let scrimOpacity: Double = 0.4
    }

    // MARK: - Semantic group

    /// Grouped accessors for semantic colors. Sub-enum form mirrors `Surface`
    /// and `Text` — useful when a primitive (IMBanner, IMTag) takes a semantic
    /// axis as a parameter rather than picking a single flat color.
    public enum Semantic {
        /// Informational tint (default: system blue).
        public static let info: Color        = .blue
        /// Success / confirmation tint (default: system green).
        public static let success: Color     = IMTheme.success
        /// Warning / attention tint (default: system yellow).
        public static let warning: Color     = IMTheme.warning
        /// Destructive / error tint (default: system red).
        public static let destructive: Color = IMTheme.destructive
    }

    // MARK: - Spacing scale (4pt grid)

    /// 4-point spatial scale shared by all iOSMtrls primitives. Use these instead
    /// of raw constants so spacing adjusts consistently when the token is
    /// overridden via `IMTokens`.
    public enum Spacing {
        /// 4 pt — tight gaps between related glyphs or inline chips.
        public static let xs: CGFloat = 4
        /// 8 pt — compact inter-element spacing within a row.
        public static let sm: CGFloat = 8
        /// 12 pt — standard intra-card vertical spacing.
        public static let md: CGFloat = 12
        /// 16 pt — default card interior padding and inter-section spacing.
        public static let lg: CGFloat = 16
        /// 24 pt — generous breathing room between distinct sections.
        public static let xl: CGFloat = 24
        /// 32 pt — page-level vertical margins and large compositional gaps.
        public static let xxl: CGFloat = 32
    }

    // MARK: - Corner radii

    /// Corner-radius scale for surface primitives. Choose by surface size:
    /// small pills and chips → `.sm`; rows and inputs → `.md`; cards and
    /// panels → `.lg`.
    public enum Radius {
        /// 8 pt — small affordances (chips, badges, compact buttons).
        public static let sm: CGFloat = 8
        /// 12 pt — medium affordances (inputs, toggles, segmented controls).
        public static let md: CGFloat = 12
        /// 16 pt — large floating surfaces (cards, panels, sheets).
        public static let lg: CGFloat = 16
    }

    // MARK: - Decoration metrics

    /// Hairline stroke width used by `.imHairline(_:)` and any primitive that
    /// draws a one-pixel-ish outline (Sheet edge, IMBanner outline, IMAvatar ring,
    /// FAB ring, IMChipGroup outline). Centralized so the hairlines stay in
    /// lockstep across the system.
    public static let hairlineWidth: CGFloat = 0.5

    /// Selection-ring stroke width — 3× the hairline (1.5pt) so a selected
    /// row/tile reads as chosen without becoming a heavy border.
    public static let selectionRingWidth: CGFloat = hairlineWidth * 3

    /// The row recipe's top and bottom padding — the space every row keeps
    /// above and below its content (`.imRowPadding()`). It is the space a
    /// 64 pt row leaves around one line of `typography.rowTitle` text, so a
    /// one-line text row is 64 pt; a second line, a switch, or a segmented
    /// control adds its own height on top. Fixed, like the title-bar insets:
    /// spacing overrides move a row's sides, not this.
    public static let rowVerticalPadding: CGFloat = 22

    // MARK: - Action grid

    /// Fixed metrics of the action grid (`IMActionGrid`, `IMActionGridButton`).
    public enum ActionGrid {
        /// The height of every `IMActionGridButton` tile, so grid rows stay
        /// even whatever their labels. Fixed: it doesn't grow with text size.
        /// Public so a view placed around a grid row (a card that must sit
        /// exactly where a menu's top row sits) reads the real metric.
        public static let tileHeight: CGFloat = 76
    }

    // MARK: - Motion

    /// Animation curves shared across the system. Naming follows the *role*
    /// of the spring (snap to rest, present a surface, transit modally,
    /// fade an overlay) rather than the receiver, so one token covers
    /// every primitive that needs the same feel. Reach for these first;
    /// fall back to bespoke springs only when a primitive has a genuinely
    /// distinct rhythm (e.g., `IMSkeleton`'s shimmer, `IMCardStack`'s
    /// per-fling tuning).
    public enum Motion {
        /// "Snap to rest" spring — settled and responsive. Used for partial
        /// drags returning home (`imDragDismiss`), selection commits
        /// (`IMTabs`), focus reveals (`IMSearchField`), and modal
        /// presentation that should feel decisive (`IMAlert`).
        /// (`IMPageIndicator` deliberately rides `modalSpring` instead, to
        /// stay in lockstep with `IMCarousel`'s page snap.)
        public static let snapSpring: Animation = .spring(response: 0.32, dampingFraction: 0.86)

        /// "Present" spring — slightly softer than `snapSpring` so a
        /// transient surface entering or leaving the screen breathes rather
        /// than snapping. Used by `IMBanner` (top) and `IMToast` (bottom).
        public static let presentSpring: Animation = .spring(response: 0.35, dampingFraction: 0.85)

        /// "Modal" spring — longer response for surfaces that travel a
        /// larger distance, so the motion doesn't read as abrupt over that
        /// distance. Used by `.imSheet`'s slide-in and `IMCarousel`'s page
        /// snap.
        public static let modalSpring: Animation = .spring(response: 0.42, dampingFraction: 0.86)

        /// Quick fade for full-screen overlay layers
        /// (`.imActionsOverlay`, `.imLoadingOverlay`). Short ease so the layer
        /// reads as "appearing" rather than "snapping into existence."
        public static let overlayFade: Animation = .easeInOut(duration: 0.18)

        /// Press-feedback fade for glyph buttons (`IMCardButton`,
        /// `IMIconButton`). Short ease-out so the dim tracks the finger
        /// rather than trailing it.
        public static let pressFade: Animation = .easeOut(duration: 0.12)

        /// Selection-commit fade for toggleable pills (`IMChipGroup`).
        /// Slightly longer than `pressFade` — a state change, not transient
        /// hit feedback.
        public static let selectionFade: Animation = .easeInOut(duration: 0.15)

        /// Translation past this in the dismiss direction commits to a
        /// dismiss. `.imSheet` and `.imActionsOverlay` share this threshold;
        /// `IMBanner` and `IMToast` use `dismissThresholdCompact` because
        /// edge-anchored pills have less travel room.
        public static let dismissThreshold: CGFloat = 60

        /// Dismiss threshold for compact edge-anchored surfaces (`IMBanner`,
        /// `IMToast`).
        public static let dismissThresholdCompact: CGFloat = 30
    }
}
