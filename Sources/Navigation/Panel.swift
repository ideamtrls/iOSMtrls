import SwiftUI

// MARK: - Panel title bar

/// The iOSMtrls panel chrome: a centered `.headline` title floating over a
/// leading back chip and an optional trailing accessory, padded by
/// `tokens.titleBarInsets` so it reads identically to `IMToolbar`.
///
/// Internal — callers never build this directly. It is hosted in a top
/// `safeAreaBar` by `.imPanelChrome(title:)` (and the `.imPanel(...)`
/// presentation sugar), which supply the back action from the destination's
/// `\.dismiss` so the chip pops the navigation stack.
struct IMPanelTitleBar<Trailing: View>: View {
    let title: String
    let onBack: () -> Void
    /// Trailing accessory, built once at init.
    let trailing: Trailing
    @Environment(\.imTokens) private var tokens

    init(
        title: String,
        onBack: @escaping () -> Void,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.onBack = onBack
        self.trailing = trailing()
    }

    var body: some View {
        ZStack {
            // Title centered in the full bar width, independent of the edge
            // accessories — the same optical-centering trick `IMToolbar` uses.
            Text(title)
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)

            HStack {
                IMPanelBackButton(action: onBack)

                Spacer()

                // Sized to the chip so a trailing accessory aligns with the
                // back button even when the caller supplies none (EmptyView).
                trailing
                    .frame(width: IMToolbarChipMetrics.size, height: IMToolbarChipMetrics.size)
            }
        }
        // Same rhythm as `IMToolbar` so the two read as one primitive.
        .padding(tokens.titleBarInsets)
    }
}

// MARK: - Panel chrome

/// Styles a navigation destination as an iOSMtrls panel. Applied by
/// `.imPanelChrome(...)`; reads the destination's `\.dismiss` so the back chip
/// pops the stack exactly like the system back button.
private struct IMPanelChromeModifier<Trailing: View>: ViewModifier {
    let title: String
    /// Trailing accessory, built once when the modifier is applied.
    let trailing: Trailing
    @Environment(\.dismiss) private var dismiss

    init(
        title: String,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.trailing = trailing()
    }

    func body(content: Content) -> some View {
        content
            // The chrome paints NO background of its own — the title bar is
            // transparent, so the app's backdrop (a scene gradient, a pastel
            // substrate, the plain page surface) runs uninterrupted behind the
            // title and up behind the status bar. The destination supplies
            // whatever fill it wants.
            //
            // A soft top scroll edge (the technique `.imSheet(title:)` uses):
            // the destination's content blurs and fades under the bar and the
            // status bar together.
            .scrollEdgeEffectStyle(.soft, for: .top)
            .imPanelBar {
                IMPanelTitleBar(title: title, onBack: { dismiss() }) { trailing }
            }
    }
}

// MARK: - Shared panel pieces

/// The back chip every panel chrome leads with: a `.regular` toolbar chip
/// holding `chevron.left`, read as "Back", following the app's surface
/// setting as every toolbar chip does. Shared by `IMPanelTitleBar` and
/// `IMArtPanelTitleBar` so the two chromes' back affordance can't drift.
struct IMPanelBackButton: View {
    let action: () -> Void

    var body: some View {
        IMToolbarButton(
            systemImage: "chevron.left",
            accessibilityLabel: "Back",
            action: action
        )
    }
}

extension View {
    /// The bar recipe every panel chrome shares: the native navigation bar
    /// hidden, and `bar` hosted in a top `safeAreaBar` with no spacing, so a
    /// scroll view in the destination starts exactly one bar height below the
    /// status bar and scrolls under it. The system's swipe back, which a
    /// hidden bar switches off, is kept by `IMPanelSwipeBack`.
    fileprivate func imPanelBar<Bar: View>(@ViewBuilder _ bar: () -> Bar) -> some View {
        modifier(IMPanelBarModifier(bar: bar()))
    }
}

/// Hosts the bar, and hands its chips the page's own color scheme. The system
/// flips the appearance inside a `safeAreaBar` to suit what lies under it, so
/// over dark art in light mode a chip would resolve to a black circle and show
/// as a bare white glyph. A chip keeps the page's mode, solid or frosted.
/// The rest of the bar keeps following the system, so a plain title still
/// reads over whatever is under it.
private struct IMPanelBarModifier<Bar: View>: ViewModifier {
    let bar: Bar

    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            // Hiding the bar also turns the system's swipe back away;
            // `IMPanelSwipeBack` keeps it working while the panel is on top.
            .background {
                IMPanelSwipeBack()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaBar(edge: .top, spacing: 0) {
                bar.environment(\.imChipColorScheme, colorScheme)
            }
    }
}

extension View {
    /// Styles this navigation destination as an iOSMtrls **panel**: hides the
    /// native navigation bar and floats an `IMPanelTitleBar` — a centered title
    /// with a leading back chip — in the top safe area.
    ///
    /// The chrome is **transparent** — it paints no fill of its own, so the
    /// app's background (a scene backdrop, a gradient, the plain page surface)
    /// runs uninterrupted behind the title bar and the status bar. The
    /// destination supplies whatever background it wants. A scroll view in the
    /// destination starts below the bar and scrolls softly under it: content
    /// blurs and fades beneath the bar and the status bar together.
    ///
    /// This is a **styled native navigation push**, not a custom overlay. Attach
    /// it to a destination *inside an enclosing `NavigationStack`* (scenes own a
    /// `NavigationStack` at their root). The back chip runs the destination's
    /// `\.dismiss` action, so it pops the stack exactly like the system back
    /// button.
    ///
    /// Push/pop motion, the interactive finger-tracking back-swipe, and Reduce
    /// Motion all come from the system by design — the package deliberately adds
    /// **no** transition or animation code. A hidden navigation bar would
    /// normally switch the back-swipe off; the chrome keeps it, from the
    /// leading edge and, as on any iOS 26 push, across the content. The title
    /// bar is the only iOSMtrls chrome the panel supplies.
    public func imPanelChrome(title: String) -> some View {
        modifier(IMPanelChromeModifier(title: title, trailing: { EmptyView() }))
    }

    /// Panel chrome with a trailing accessory in the title bar (sized to the
    /// back chip). The `trailing` builder runs here, so the title bar stores
    /// the built view. See `imPanelChrome(title:)` for the transparent-chrome
    /// stance, the enclosing-`NavigationStack` requirement, and the
    /// system-motion behavior.
    public func imPanelChrome<Trailing: View>(
        title: String,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        modifier(IMPanelChromeModifier(title: title, trailing: trailing))
    }
}

// MARK: - Art panel chrome

/// The art bar strip's wash over its blur, toward the art's tone — white on
/// light art, black on dark — the art's own default wash. Whatever scrolls
/// under the strip, sharp or blurred (a black cover card, a white frosted
/// card), the bar's primary text holds 8.5:1 and its secondary 5.5:1.
private let artStripWashOpacity: Double = 0.7

/// Blur radius of the art bar strip — the frosted surfaces' blur.
private let artStripBlurRadius: CGFloat = 24

/// Opacity of the hairline along the art bar strip's bottom edge, in the
/// tone opposite the strip: white on a dark strip, black on a light one.
private let artStripDarkHairlineOpacity: Double = 0.25
private let artStripLightHairlineOpacity: Double = 0.12

/// The art panel chrome's bar: the shared back chip, then the title over the
/// subtitle in art text in `tone`, leading and one line each, padded by
/// `tokens.titleBarInsets`. Behind it, the art bar strip fades in while
/// `isScrolled`, covering the bar and the status bar.
///
/// Internal — callers style a destination with `.imArtPanelChrome(...)`,
/// which supplies the back action from the destination's `\.dismiss`.
struct IMArtPanelTitleBar: View {
    let title: String?
    let subtitle: String?
    let isScrolled: Bool
    let tone: IMArtTone
    let onBack: () -> Void

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: tokens.spacing.md) {
            IMPanelBackButton(action: onBack)

            if title != nil || subtitle != nil {
                VStack(alignment: .leading, spacing: 0) {
                    if let title {
                        Text(title)
                            .font(.title3.bold())
                            .accessibilityAddTraits(.isHeader)
                    }
                    if let subtitle {
                        Text(subtitle)
                            .font(.footnote.weight(.medium))
                    }
                }
                .lineLimit(1)
                .truncationMode(.tail)
                .imArtText()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(tokens.titleBarInsets)
        // The bar sits on the art, or on the strip in the art's tone.
        .imContentBackground(.art(tone))
        .background {
            IMArtBarStrip(tone: tone)
                .opacity(isScrolled ? 1 : 0)
                .animation(tokens.motion.resolvedOrNil(tokens.motion.overlayFade, reduceMotion: reduceMotion), value: isScrolled)
        }
    }
}

/// The frosted strip behind a scrolled art bar, in the art's tone: white at
/// 0.7 on light art, black at 0.7 on dark, over a pure blur of the content
/// beneath, with a hairline in the other tone along its bottom edge. It
/// reaches up through the status bar, never takes touches, and is hidden
/// from VoiceOver.
private struct IMArtBarStrip: View {
    let tone: IMArtTone

    var body: some View {
        ZStack {
            IMBackdropBlur(radius: artStripBlurRadius)
            (tone == .dark ? Color.black : Color.white).opacity(artStripWashOpacity)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(tone == .dark
                    ? Color.white.opacity(artStripDarkHairlineOpacity)
                    : Color.black.opacity(artStripLightHairlineOpacity))
                .frame(height: IMTheme.hairlineWidth)
        }
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Styles a navigation destination as an art panel. Applied by
/// `.imArtPanelChrome(...)`; reads the destination's `\.dismiss` so the back
/// chip pops the stack exactly like the system back button.
private struct IMArtPanelChromeModifier: ViewModifier {
    let title: String?
    let subtitle: String?
    let isScrolled: Bool

    /// The tone the destination's art reports, or `nil` before it has.
    @State private var artTone: IMArtTone?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            // The art under the bar decides its tone: the mode's, or the
            // tone the app gave it.
            .onPreferenceChange(IMArtTonePreferenceKey.self) { artTone = $0 }
            // The strip replaces the system's top scroll edge: content runs
            // crisp under a transparent bar at rest, and under the strip once
            // scrolled.
            .scrollEdgeEffectHidden(true, for: .top)
            .imPanelBar {
                IMArtPanelTitleBar(
                    title: title,
                    subtitle: subtitle,
                    isScrolled: isScrolled,
                    tone: artTone ?? IMArtTone(colorScheme),
                    onBack: { dismiss() }
                )
            }
    }
}

extension View {
    /// Styles this navigation destination as an iOSMtrls panel over **art**:
    /// a screen on `imArtBackdrop` or `imArtRows`. Hides the native
    /// navigation bar and floats a bar in the top safe area: the panel back
    /// chip, then — leading, beside it — the title over the subtitle in
    /// `imArtText()`, one line each, truncating at the tail. The bar follows
    /// the art's tone, which the art reports up: the mode's, or the `tone`
    /// the app gave the art.
    ///
    /// At rest the bar is transparent over the art. While `isScrolled` is
    /// `true` a frosted strip in the art's tone (white on light art, black on
    /// dark) fades in behind the bar and the status bar, so the text stays
    /// legible over whatever scrolls beneath; the strip replaces the system's
    /// top scroll edge, which this chrome hides.
    /// Derive `isScrolled` from your scroll view (for example with
    /// `onScrollGeometryChange`). The fade follows Reduce Motion: the strip
    /// appears and disappears instantly under
    /// `\.accessibilityReduceMotion`.
    ///
    /// Like `.imPanelChrome(title:)`, this is a styled native navigation push:
    /// attach it to a destination inside an enclosing `NavigationStack`. The
    /// back chip (read as "Back") runs the destination's `\.dismiss`, and the
    /// system owns the push, pop, and swipe back, which the chrome keeps
    /// working under its hidden bar. VoiceOver reads the title as a heading.
    ///
    /// ```swift
    /// AlbumPage(album)
    ///     .imArtPanelChrome(
    ///         title: album.title,
    ///         subtitle: "American Food · 3 songs · 11 min",
    ///         isScrolled: isScrolled
    ///     )
    /// ```
    ///
    /// - Parameters:
    ///   - title: The bar's title, or `nil` for a bar with the back chip only.
    ///   - subtitle: A line under the title, or `nil` for none.
    ///   - isScrolled: Whether the destination's content has scrolled under
    ///     the bar; shows the strip.
    public func imArtPanelChrome(
        title: String? = nil,
        subtitle: String? = nil,
        isScrolled: Bool
    ) -> some View {
        modifier(IMArtPanelChromeModifier(title: title, subtitle: subtitle, isScrolled: isScrolled))
    }
}

// MARK: - Presentation sugar

extension View {
    /// Pushes an iOSMtrls panel destination when `isPresented` becomes `true`,
    /// styled with `.imPanelChrome(title:)`. Sugar over
    /// `navigationDestination(isPresented:)` — **requires an enclosing
    /// `NavigationStack`.** The back chip and the system swipe-back set
    /// `isPresented` back to `false`.
    ///
    /// Push/pop motion, the interactive back-swipe, and Reduce Motion come from
    /// the system — the package adds no transition or animation code here. The
    /// title bar is the only iOSMtrls chrome.
    ///
    /// Prefer the `item:` overload when the panel's content is derived from a
    /// value: it captures that value at presentation, so the content cannot
    /// blank out while the pop animation runs.
    public func imPanel<C: View>(
        isPresented: Binding<Bool>,
        title: String,
        @ViewBuilder content: @escaping () -> C
    ) -> some View {
        navigationDestination(isPresented: isPresented) {
            content().imPanelChrome(title: title)
        }
    }

    /// `isPresented` panel with a trailing accessory in the title bar. The main
    /// `content` builder stays the trailing closure; the accessory precedes it.
    public func imPanel<T: View, C: View>(
        isPresented: Binding<Bool>,
        title: String,
        @ViewBuilder trailing: @escaping () -> T,
        @ViewBuilder content: @escaping () -> C
    ) -> some View {
        navigationDestination(isPresented: isPresented) {
            content().imPanelChrome(title: title, trailing: trailing)
        }
    }

    /// Preferred form: pushes an iOSMtrls panel for a non-nil `item`, styled
    /// with `.imPanelChrome`. Sugar over `navigationDestination(item:)` —
    /// **requires an enclosing `NavigationStack`.** Setting the binding back to
    /// `nil` (which the back chip and system swipe-back do) pops the panel.
    ///
    /// This is the preferred presentation form because
    /// `navigationDestination(item:)` **captures the item's value at
    /// presentation**: `title` and `content` are built from that captured value,
    /// so they cannot blank out while the pop animation runs the way an
    /// `isPresented` destination reading external state can.
    ///
    /// Push/pop motion, the interactive back-swipe, and Reduce Motion come from
    /// the system — the package adds no transition or animation code here.
    public func imPanel<Item: Hashable, C: View>(
        item: Binding<Item?>,
        title: @escaping (Item) -> String,
        @ViewBuilder content: @escaping (Item) -> C
    ) -> some View {
        navigationDestination(item: item) { value in
            content(value).imPanelChrome(title: title(value))
        }
    }

    /// `item:` panel with a trailing accessory in the title bar, both built from
    /// the captured item value. The main `content` builder stays the trailing
    /// closure; the accessory precedes it.
    public func imPanel<Item: Hashable, T: View, C: View>(
        item: Binding<Item?>,
        title: @escaping (Item) -> String,
        @ViewBuilder trailing: @escaping (Item) -> T,
        @ViewBuilder content: @escaping (Item) -> C
    ) -> some View {
        navigationDestination(item: item) { value in
            content(value).imPanelChrome(title: title(value), trailing: { trailing(value) })
        }
    }
}

// MARK: - Previews

struct PanelPreviewContent: View {
    @State private var showingPanel = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: IMTheme.Spacing.lg) {
                    Text("Root screen")
                        .font(.title2)
                        .foregroundStyle(IMTheme.Text.primary)

                    Button("Open Settings") { showingPanel = true }
                        .buttonStyle(.imPrimary)
                }
                .frame(maxWidth: .infinity)
                .padding(IMTheme.Spacing.lg)
            }
            .background(IMTheme.Surface.page)
            .imPanel(isPresented: $showingPanel, title: "Settings") {
                IMToolbarButton(systemImage: "ellipsis", accessibilityLabel: "More") {}
            } content: {
                ScrollView {
                    VStack(spacing: IMTheme.Spacing.lg) {
                        Text("Panel body content goes here. The title bar floats above, the back chip lives on the leading side, and an optional trailing accessory occupies the right chip slot.")
                            .font(.body)
                            .foregroundStyle(IMTheme.Text.secondary)
                            .padding(IMTheme.Spacing.lg)

                        Text("Additional content")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .imCard(padding: .imBlock)
                            .padding(.horizontal, IMTheme.Spacing.lg)
                    }
                    .padding(.top, IMTheme.Spacing.md)
                }
                // The chrome paints nothing — the destination brings its fill.
                .background(IMTheme.Surface.page)
            }
        }
    }
}

#Preview("Panel") {
    PanelPreviewContent()
}

#Preview("Panel · Dark") {
    PanelPreviewContent()
        .preferredColorScheme(.dark)
}

/// An album page under the art chrome. `isScrolled` also offsets the content
/// to where scrolling puts it: the cover under the bar and its strip.
struct ArtPanelChromePreviewContent: View {
    let isScrolled: Bool

    private let gradient = LinearGradient(
        stops: [
            .init(color: .indigo, location: 0.0),
            .init(color: .purple, location: 0.35),
            .init(color: .pink,   location: 0.7),
            .init(color: .orange, location: 1.0),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    private let tracks = ["Cant Sleep Crew", "Sigh Lens", "Fade To Wack"]

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                            .fill(gradient)
                            .aspectRatio(1, contentMode: .fit)
                            .imElevation(.low)

                        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                            ForEach(tracks, id: \.self) { track in
                                Text(track)
                                    .font(IMTheme.Typography.rowTitle)
                            }
                        }
                        .imArtText()
                    }
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .padding(.top, IMTheme.Spacing.md)
                    .offset(y: isScrolled ? -240 : 0)
                }
            }
            .imArtBackdrop { gradient }
            .imArtPanelChrome(
                title: "Street Fight",
                subtitle: "American Food · 3 songs · 11 min",
                isScrolled: isScrolled
            )
        }
    }
}

#Preview("Art Panel") {
    ArtPanelChromePreviewContent(isScrolled: false)
}

#Preview("Art Panel · Scrolled") {
    ArtPanelChromePreviewContent(isScrolled: true)
}

#Preview("Art Panel · Dark") {
    ArtPanelChromePreviewContent(isScrolled: true)
        .preferredColorScheme(.dark)
}
