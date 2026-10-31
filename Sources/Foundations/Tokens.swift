import SwiftUI

/// The overridable half of the iOSMtrls token system.
///
/// iOSMtrls splits its design tokens into two tiers:
///
/// - **Signature tokens** stay locked as `IMTheme` statics: the inverted
///   white/black floating surfaces, the two-layer shadow recipe, hairline
///   width, selection ring, and text/icon colors. These are the aesthetic
///   point of the library and are not themable.
/// - **Style tokens** live here: semantic tints, the spacing scale, corner
///   radii, input metrics, type roles, and motion. They flow through the SwiftUI
///   environment, so a consumer can re-tune them per app or per subtree with
///   `.imTokens(_:)` while every primitive keeps the signature look.
///
/// The default value everywhere is `.standard`, whose members equal the
/// matching `IMTheme` statics — apps that never touch `IMTokens` render
/// exactly the stock iOSMtrls appearance.
///
/// ```swift
/// // Re-tune a single token for one subtree:
/// ContentView()
///     .imTokens { $0.semantic.info = .teal }
///
/// // Or install a whole custom set at the app root:
/// var brand = IMTokens.standard
/// brand.radius = .init(sm: 4, md: 6, lg: 10)
/// RootView().imTokens(brand)
/// ```
public struct IMTokens: Sendable, Equatable {
    /// Semantic tint roles used by `IMTag`, `IMBanner`, `IMAlert`, and the
    /// destructive treatment in button styles.
    public struct Semantic: Sendable, Hashable {
        public var info: Color
        public var success: Color
        public var warning: Color
        public var destructive: Color

        public init(
            info: Color = IMTheme.Semantic.info,
            success: Color = IMTheme.Semantic.success,
            warning: Color = IMTheme.Semantic.warning,
            destructive: Color = IMTheme.Semantic.destructive
        ) {
            self.info = info
            self.success = success
            self.warning = warning
            self.destructive = destructive
        }
    }

    /// Spacing scale. Standard values sit on a 4pt grid.
    public struct Spacing: Sendable, Hashable {
        public var xs: CGFloat
        public var sm: CGFloat
        public var md: CGFloat
        public var lg: CGFloat
        public var xl: CGFloat
        public var xxl: CGFloat

        public init(
            xs: CGFloat = IMTheme.Spacing.xs,
            sm: CGFloat = IMTheme.Spacing.sm,
            md: CGFloat = IMTheme.Spacing.md,
            lg: CGFloat = IMTheme.Spacing.lg,
            xl: CGFloat = IMTheme.Spacing.xl,
            xxl: CGFloat = IMTheme.Spacing.xxl
        ) {
            self.xs = xs
            self.sm = sm
            self.md = md
            self.lg = lg
            self.xl = xl
            self.xxl = xxl
        }
    }

    /// Corner radii for surface primitives.
    public struct Radius: Sendable, Hashable {
        public var sm: CGFloat
        public var md: CGFloat
        public var lg: CGFloat

        public init(
            sm: CGFloat = IMTheme.Radius.sm,
            md: CGFloat = IMTheme.Radius.md,
            lg: CGFloat = IMTheme.Radius.lg
        ) {
            self.sm = sm
            self.md = md
            self.lg = lg
        }
    }

    /// Metrics for the text-input primitives (`IMTextField`,
    /// `IMSecureField`, `IMSearchField`, `IMTextEditor`). `inset` defaults to
    /// 16, the row recipe's side inset; the inputs and `IMFieldLabel` take
    /// their side inset from the row recipe (`spacing.lg`), so they line up
    /// with every other row under any spacing override.
    public struct Input: Sendable, Hashable {
        public var inset: CGFloat
        public var radius: CGFloat

        public init(
            inset: CGFloat = IMTheme.Input.inset,
            radius: CGFloat = IMTheme.Input.radius
        ) {
            self.inset = inset
            self.radius = radius
        }
    }

    /// Type roles shared across the system. Same roles as
    /// `IMTheme.Typography` — see there for which components read each one.
    /// Every default is a system text style, so a role keeps scaling with
    /// Dynamic Type unless an override opts out. Text colors are not part of
    /// this set: they stay the locked `IMTheme.Text` colors.
    ///
    /// ```swift
    /// SettingsScreen()
    ///     .imTokens { $0.typography.sectionHeader = .subheadline.weight(.semibold) }
    /// ```
    public struct Typography: Sendable, Hashable {
        public var pageTitle: Font
        public var sectionHeader: Font
        public var rowTitle: Font
        public var body: Font
        public var caption: Font
        public var code: Font

        public init(
            pageTitle: Font = IMTheme.Typography.pageTitle,
            sectionHeader: Font = IMTheme.Typography.sectionHeader,
            rowTitle: Font = IMTheme.Typography.rowTitle,
            body: Font = IMTheme.Typography.body,
            caption: Font = IMTheme.Typography.caption,
            code: Font = IMTheme.Typography.code
        ) {
            self.pageTitle = pageTitle
            self.sectionHeader = sectionHeader
            self.rowTitle = rowTitle
            self.body = body
            self.caption = caption
            self.code = code
        }
    }

    /// Animation curves and gesture thresholds shared across the system.
    /// Same roles as `IMTheme.Motion` — see there for when each applies.
    /// `Equatable` but not `Hashable`, because SwiftUI's `Animation` is only
    /// `Equatable` — which is also why `IMTokens` itself stops at `Equatable`.
    public struct Motion: Sendable, Equatable {
        public var snapSpring: Animation
        public var presentSpring: Animation
        public var modalSpring: Animation
        public var overlayFade: Animation
        public var pressFade: Animation
        public var selectionFade: Animation
        public var dismissThreshold: CGFloat
        public var dismissThresholdCompact: CGFloat

        public init(
            snapSpring: Animation = IMTheme.Motion.snapSpring,
            presentSpring: Animation = IMTheme.Motion.presentSpring,
            modalSpring: Animation = IMTheme.Motion.modalSpring,
            overlayFade: Animation = IMTheme.Motion.overlayFade,
            pressFade: Animation = IMTheme.Motion.pressFade,
            selectionFade: Animation = IMTheme.Motion.selectionFade,
            dismissThreshold: CGFloat = IMTheme.Motion.dismissThreshold,
            dismissThresholdCompact: CGFloat = IMTheme.Motion.dismissThresholdCompact
        ) {
            self.snapSpring = snapSpring
            self.presentSpring = presentSpring
            self.modalSpring = modalSpring
            self.overlayFade = overlayFade
            self.pressFade = pressFade
            self.selectionFade = selectionFade
            self.dismissThreshold = dismissThreshold
            self.dismissThresholdCompact = dismissThresholdCompact
        }
    }

    public var semantic: Semantic
    public var spacing: Spacing
    public var radius: Radius
    public var input: Input
    public var typography: Typography
    public var motion: Motion

    public init(
        semantic: Semantic = .init(),
        spacing: Spacing = .init(),
        radius: Radius = .init(),
        input: Input = .init(),
        typography: Typography = .init(),
        motion: Motion = .init()
    ) {
        self.semantic = semantic
        self.spacing = spacing
        self.radius = radius
        self.input = input
        self.typography = typography
        self.motion = motion
    }

    /// The stock iOSMtrls appearance — every member equals its `IMTheme`
    /// static counterpart.
    public static let standard = IMTokens()
}

// MARK: - Derived insets

extension IMTokens {
    /// The row recipe's insets (horizontal `lg`, vertical `md`) resolved
    /// against this token set — the padding `.imRowPadding()` gives every
    /// row-like primitive. Environment-aware counterpart of `EdgeInsets.imRow`.
    public var rowInsets: EdgeInsets {
        EdgeInsets(top: spacing.md, leading: spacing.lg, bottom: spacing.md, trailing: spacing.lg)
    }

    /// Uniform `lg` insets for prose / block cards. Counterpart of
    /// `EdgeInsets.imBlock`.
    public var blockInsets: EdgeInsets {
        EdgeInsets(top: spacing.lg, leading: spacing.lg, bottom: spacing.lg, trailing: spacing.lg)
    }

    /// Title-strip padding shared by `IMPanel` and `IMToolbar`: 10 vertical,
    /// 14 horizontal. Fixed and tighter than the row recipe, so a bar reads
    /// as chrome rather than as a row. Counterpart of `EdgeInsets.imTitleBar`.
    public var titleBarInsets: EdgeInsets {
        EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14)
    }
}

// MARK: - Environment plumbing

extension EnvironmentValues {
    @Entry public var imTokens: IMTokens = .standard
}

extension View {
    /// Install a custom style-token set for this view and its descendants.
    /// Signature tokens (`IMTheme.Surface`, shadows, hairlines) are not
    /// affected — they are the locked core of the iOSMtrls look.
    public func imTokens(_ tokens: IMTokens) -> some View {
        environment(\.imTokens, tokens)
    }

    /// Tweak individual style tokens for this view and its descendants,
    /// starting from whatever set is inherited from the environment.
    ///
    /// ```swift
    /// FeedView().imTokens { $0.spacing.lg = 20 }
    /// ```
    public func imTokens(_ transform: @escaping (inout IMTokens) -> Void) -> some View {
        modifier(IMTokensTransformModifier(transform: transform))
    }
}

private struct IMTokensTransformModifier: ViewModifier {
    @Environment(\.imTokens) private var inherited
    let transform: (inout IMTokens) -> Void

    func body(content: Content) -> some View {
        var tokens = inherited
        transform(&tokens)
        return content.environment(\.imTokens, tokens)
    }
}

// MARK: - Previews

struct TokensOverridePreviewContent: View {
    @Environment(\.imTokens) private var tokens

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // Standard info tint
            Text("Info (standard)")
                .padding(IMTheme.Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md)
                        .fill(IMTheme.Semantic.info.opacity(0.15))
                )
                .foregroundStyle(IMTheme.Semantic.info)

            // Overridden info tint via .imTokens { $0.semantic.info = .teal }
            Text("Info (overridden → teal)")
                .padding(IMTheme.Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md)
                        .fill(tokens.semantic.info.opacity(0.15))
                )
                .foregroundStyle(tokens.semantic.info)
        }
        .padding(IMTheme.Spacing.lg)
    }
}

#Preview("Tokens") {
    TokensOverridePreviewContent()
        .imTokens { $0.semantic.info = .teal }
        .background(IMTheme.Surface.page)
}

#Preview("Tokens · Dark") {
    TokensOverridePreviewContent()
        .imTokens { $0.semantic.info = .teal }
        .background(IMTheme.Surface.page)
        .preferredColorScheme(.dark)
}
