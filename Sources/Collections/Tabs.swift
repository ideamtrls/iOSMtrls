import SwiftUI

/// In-page content switcher: a tab strip header plus a content area that
/// swaps between tab views as the selection changes. *Not* a screen-level tab
/// bar — iOSMtrls intentionally uses `IMFloatingActionButton` +
/// `IMActionsOverlay` for that navigation role.
///
/// Header style is an underlined-segmented strip — caller's label per tab,
/// with the active tab carrying an underline accent. Tap any tab to switch;
/// content cross-fades with a spring keyed on the selection.
///
/// Tabs are declared via a result builder so the call site reads like SwiftUI:
///
/// ```
/// IMTabs(selection: $current) {
///     IMTab(id: "posts",   label: "Posts")   { PostsView() }
///     IMTab(id: "replies", label: "Replies") { RepliesView() }
/// }
/// ```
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
        .background(
            RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous)
                .fill(IMTheme.Surface.primary)
        )
        .clipShape(RoundedRectangle(cornerRadius: tokens.radius.lg, style: .continuous))
    }
}

/// One tab in a `IMTabs` builder. Identity comes from `id` (matched against
/// `IMTabs.selection`); label is shown in the strip; content is the view that
/// renders below when the tab is active.
///
/// Content is stored as a `() -> AnyView` closure rather than eagerly
/// evaluated into an `AnyView` at init time, so inactive tabs' content trees
/// never get constructed — only the selected tab pays the build cost. The
/// `AnyView` boxing itself is the price of the result-builder API: tabs in
/// the array are heterogeneous View types, and runtime selection requires
/// uniform storage.
///
/// Labels follow the same type-erasure pattern: both the string and custom-
/// view paths produce an `AnyView`-backed `labelView` so the strip can
/// render every tab uniformly without knowing the concrete label type.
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
    internal let labelView: AnyView
    /// Lazily-built, type-erased content for the tab's active pane — see the
    /// type-level note on why this is a closure rather than a stored view.
    public let content: () -> AnyView

    /// String label — builds `labelView` as a `Text` with
    /// `.font(.subheadline.weight(.semibold))` baked in here; the strip adds
    /// only the selected/unselected foreground tint.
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
    /// Font styling (if any) is the caller's responsibility.
    ///
    /// ```swift
    /// IMTab(id: "camera", content: { CameraView() }) {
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
/// declarations into the array the strip renders, with `for`/`if`/`else`
/// support so tab sets can be conditional.
@resultBuilder
public enum IMTabsBuilder<Selection: Hashable> {
    /// Plain sequence of tab declarations.
    public static func buildBlock(_ tabs: IMTab<Selection>...) -> [IMTab<Selection>] {
        tabs
    }

    /// `for` loops over tab declarations.
    public static func buildArray(_ components: [[IMTab<Selection>]]) -> [IMTab<Selection>] {
        components.flatMap { $0 }
    }

    /// `if` without an `else` — absent branch contributes no tabs.
    public static func buildOptional(_ component: [IMTab<Selection>]?) -> [IMTab<Selection>] {
        component ?? []
    }

    /// `if`/`else` — taken branch, `if` side.
    public static func buildEither(first component: [IMTab<Selection>]) -> [IMTab<Selection>] {
        component
    }

    /// `if`/`else` — taken branch, `else` side.
    public static func buildEither(second component: [IMTab<Selection>]) -> [IMTab<Selection>] {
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
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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

private struct TabsPreviewContent: View {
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
