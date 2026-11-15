import SwiftUI

/// In-page content switcher: a tab strip header plus a content area that
/// swaps between tab views as the selection changes. *Not* a screen-level tab
/// bar — iOSMtrls intentionally uses the `.imFloatingActions` hub for that
/// navigation role.
///
/// Header style is an underlined-segmented strip — caller's label per tab,
/// with the active tab carrying an underline accent. Tap any tab to switch;
/// content cross-fades with a spring keyed on the selection.
///
/// Tabs are declared via a result builder so the call site reads like SwiftUI,
/// including `if`/`else` and `for` for conditional or data-driven tab sets:
///
/// ```
/// IMTabs(selection: $current) {
///     IMTab(id: "posts",   label: "Posts")   { PostsView() }
///     IMTab(id: "replies", label: "Replies") { RepliesView() }
///     if showsDrafts {
///         IMTab(id: "drafts", label: "Drafts") { DraftsView() }
///     }
/// }
/// ```
///
/// The tabs' surface follows the app's surface setting
/// (`IMTokens.surfaceFill`), like the cards around them: solid in a solid
/// app; in a frosted app frosted on the page or over art, and tinted on
/// frost — the card's recipe with no shadow; solid under Reduce
/// Transparency.
public struct IMTabs<Selection: Hashable>: View {
    /// Content cross-fade spring. Quicker than `snapSpring` — the swap is a
    /// stationary fade keyed off the strip's selection, so it should settle
    /// just behind the underline, not travel like a surface.
    private static var contentSwapSpring: Animation {
        .spring(response: 0.28, dampingFraction: 0.86)
    }

    /// Caller-owned selection — matched against each tab's `id` to decide
    /// which content renders and where the strip's underline sits.
    @Binding public var selection: Selection
    /// Tabs in declaration order, as produced by the result builder.
    public let tabs: [IMTab<Selection>]

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Builds the tab set via `IMTabsBuilder` — see the type-level example.
    public init(
        selection: Binding<Selection>,
        @IMTabsBuilder<Selection> _ tabs: () -> [IMTab<Selection>]
    ) {
        self._selection = selection
        self.tabs = tabs()
    }

    public var body: some View {
        VStack(spacing: 0) {
            IMTabStrip(selection: $selection, tabs: tabs)

            ZStack {
                ForEach(tabs) { tab in
                    if tab.id == selection {
                        tab.content()
                            .transition(.opacity)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // The content rides on the tabs' surface, as inside a card: a card
            // in it draws nothing and a flat row paints no fill of its own.
            .imSurfaceStyle(.flat)
            // Content crossfades on ANY selection change — tap or programmatic —
            // keyed to `selection`, so external selection changes animate exactly
            // like taps. Softened to `overlayFade` under Reduce Motion (the swap
            // stays a crossfade either way).
            .animation(tokens.motion.resolved(Self.contentSwapSpring, reduceMotion: reduceMotion), value: selection)
        }
        // One continuous flat surface for the strip and the content area
        // below it. Rounded corners match the rest of the system's surface
        // vocabulary; no elevation, so the surface reads as flat rather
        // than as a lifted card. The clip ensures the strip's bottom
        // hairline doesn't run past the rounded edges.
        .modifier(TabsSurface(shape: RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous)))
    }
}

/// The tabs' one surface, in the look the app's setting gives it here: the
/// solid page-card fill, clipped to `shape` with the content; or the card's
/// frosted or tinted recipe with no shadow (`ElevatedSurfaceBackground` and
/// `ElevatedSurfaceEdge`) around the content clipped to `shape`. The look
/// changes only what the backgrounds and the overlay draw, so the active
/// tab's content keeps its identity, and its state, when the look changes
/// (Reduce Transparency turned on, a new setting).
private struct TabsSurface<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.imSurfaceLook) private var look

    func body(content: Content) -> some View {
        let isSolid = look == .solid
        content
            .imContentBackground(isSolid ? .surface : .frosted)
            .background {
                if isSolid { shape.fill(IMTheme.Surface.primary) }
            }
            .clipShape(shape)
            .background {
                if !isSolid { ElevatedSurfaceBackground(shape: shape, elevation: .none, look: look) }
            }
            .overlay {
                if !isSolid { ElevatedSurfaceEdge(shape: shape, look: look) }
            }
    }
}

/// One tab in a `IMTabs` builder. Identity comes from `id` (matched against
/// `IMTabs.selection`); label is shown in the strip; content is the view that
/// renders below when the tab is active.
///
/// Content is built lazily: inactive tabs' content trees never get
/// constructed — only the selected tab pays the build cost.
///
/// Type erasure is an internal detail. Tabs in the builder's array are
/// heterogeneous view types and runtime selection needs uniform storage, so
/// the label and content are boxed internally; the public surface is just
/// `id`, `label`, and the two inits.
public struct IMTab<Selection: Hashable>: Identifiable {
    /// Selection value this tab represents — compared against
    /// `IMTabs.selection` to decide active state.
    public let id: Selection
    /// The tab's string title on the string-label path; `nil` on the custom-
    /// view label path (there is no plain string to report). Public so callers
    /// can read a tab's title.
    public let label: String?
    /// Type-erased label rendered in the strip. Both init paths populate this
    /// so `IMTabStrip` always calls `tab.labelView` — no branching needed there.
    let labelView: AnyView
    /// Lazily-built, type-erased content for the tab's active pane — a closure
    /// rather than a stored view so inactive tabs never build their trees.
    let content: () -> AnyView

    /// String label — rendered as a `Text` in
    /// `.font(.subheadline.weight(.semibold))`; the strip adds only the
    /// selected/unselected foreground tint. `content` builds only while the
    /// tab is selected.
    public init<C: View>(
        id: Selection,
        label: String,
        @ViewBuilder content: @escaping () -> C
    ) {
        self.id = id
        self.label = label
        self.labelView = AnyView(
            Text(label)
                .font(.subheadline.weight(.semibold))
        )
        self.content = { AnyView(content()) }
    }

    /// Custom-view label. The caller supplies any `View` via `@ViewBuilder`;
    /// the strip wraps it in the same equal-width cell and applies the same
    /// selected / unselected foreground treatment as the string path.
    /// Font styling (if any) is the caller's responsibility. Content comes
    /// first and the label last, like `NavigationLink { } label: { }`.
    ///
    /// ```swift
    /// IMTab(id: "camera") {
    ///     CameraView()
    /// } label: {
    ///     Label("Camera", systemImage: "camera")
    /// }
    /// ```
    public init<C: View, L: View>(
        id: Selection,
        @ViewBuilder content: @escaping () -> C,
        @ViewBuilder label: () -> L
    ) {
        self.id = id
        self.label = nil
        self.labelView = AnyView(label())
        self.content = { AnyView(content()) }
    }
}

/// Result builder behind `IMTabs`'s trailing closure. Collects `IMTab`
/// declarations into the array the strip renders. Every component is an
/// array — each `IMTab` expression lifts to a one-element array and blocks
/// concatenate their parts — so `if`, `if`/`else`, `switch`, `for`, and
/// `if #available` all compose inside `IMTabs { }`.
@resultBuilder
public enum IMTabsBuilder<Selection: Hashable> {
    /// A single tab declaration, lifted into the builder's array component.
    public static func buildExpression(_ tab: IMTab<Selection>) -> [IMTab<Selection>] {
        [tab]
    }

    /// A sequence of statements — tabs, conditionals, loops — in order.
    public static func buildBlock(_ parts: [IMTab<Selection>]...) -> [IMTab<Selection>] {
        parts.flatMap { $0 }
    }

    /// `for` loops over tab declarations.
    public static func buildArray(_ components: [[IMTab<Selection>]]) -> [IMTab<Selection>] {
        components.flatMap { $0 }
    }

    /// `if` without an `else` — absent branch contributes no tabs.
    public static func buildOptional(_ component: [IMTab<Selection>]?) -> [IMTab<Selection>] {
        component ?? []
    }

    /// `if`/`else` and `switch` — taken branch, first side.
    public static func buildEither(first component: [IMTab<Selection>]) -> [IMTab<Selection>] {
        component
    }

    /// `if`/`else` and `switch` — taken branch, second side.
    public static func buildEither(second component: [IMTab<Selection>]) -> [IMTab<Selection>] {
        component
    }

    /// `if #available` — the gated tabs pass through unchanged.
    public static func buildLimitedAvailability(_ component: [IMTab<Selection>]) -> [IMTab<Selection>] {
        component
    }
}

// MARK: - Strip

/// Underlined-segmented header. Equal-width tab cells; the underline is a
/// `matchedGeometryEffect`-backed capsule that animates across the strip as
/// selection changes.
private struct IMTabStrip<Selection: Hashable>: View {
    /// Height of the active tab's underline accent. A deliberate 1pt mark —
    /// heavier than the strip's hairline it sits on, independent of
    /// `IMTheme.hairlineWidth` so the accent never thins with it.
    private static var underlineHeight: CGFloat { 1 }

    @Binding var selection: Selection
    let tabs: [IMTab<Selection>]

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var underline

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { tab in
                Button {
                    // Plain assignment — the strip's scoped `.animation(value:)`
                    // below owns the underline slide, so a tap and a programmatic
                    // selection change animate identically and coherently.
                    selection = tab.id
                } label: {
                    // `labelView` is pre-built by the tab's init (either a
                    // styled Text or a custom view). Foreground color is
                    // applied here so the selected / unselected tint works
                    // identically for both label paths.
                    tab.labelView
                        .foregroundStyle(
                            tab.id == selection
                                ? IMTheme.Text.primary
                                : IMTheme.Text.secondary
                        )
                        .padding(.vertical, tokens.spacing.md)
                        .frame(maxWidth: .infinity)
                        // Underline lives at the bottom edge of the cell, on
                        // top of the strip's hairline. Only the selected cell
                        // renders the capsule; because it's an overlay it adds
                        // no height, so the layout doesn't shift when
                        // selection changes.
                        .overlay(alignment: .bottom) {
                            if tab.id == selection {
                                Capsule()
                                    .fill(IMTheme.Text.primary)
                                    .frame(height: Self.underlineHeight)
                                    .matchedGeometryEffect(id: "underline", in: underline)
                            }
                        }
                        // The whole cell, and never less than 44 pt tall.
                        .imMinimumHitArea()
                }
                .buttonStyle(.plain)
                // The active cell reports itself as selected, so VoiceOver
                // announces which tab is showing rather than a row of
                // undifferentiated buttons.
                .accessibilityAddTraits(tab.id == selection ? .isSelected : [])
            }
        }
        // Bottom hairline runs full-width across the strip, separating it
        // from the content area. The active tab's 1pt underline sits on
        // top of this hairline.
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(IMTheme.separator)
                .frame(height: IMTheme.hairlineWidth)
        }
        // Single authority for the `matchedGeometryEffect` underline slide,
        // keyed to `selection` so tap and programmatic changes animate the same
        // way. Under Reduce Motion the underline repositions instantly (no
        // slide) while the content still crossfades — "crossfade only."
        .animation(tokens.motion.resolvedOrNil(tokens.motion.snapSpring, reduceMotion: reduceMotion), value: selection)
    }
}

// MARK: - Previews

struct TabsPreviewContent: View {
    @State private var current = "posts"

    var body: some View {
        IMTabs(selection: $current) {
            IMTab(id: "posts", label: "Posts") {
                Text("12 posts")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            IMTab(id: "replies", label: "Replies") {
                Text("4 replies")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            IMTab(id: "likes", label: "Likes") {
                Text("87 likes")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        .frame(height: 280)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMTabs") {
    TabsPreviewContent()
}

#Preview("IMTabs · Dark") {
    TabsPreviewContent()
        .preferredColorScheme(.dark)
}
