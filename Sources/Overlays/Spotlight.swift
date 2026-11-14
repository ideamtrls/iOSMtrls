import SwiftUI

// The spotlight: one element brought up close over the blurred screen — a
// held item over the things to do with it, or a date field's name over its
// picker. The trigger varies (a long press through `.imHoldable`, a tap on a
// date pill); the presentation is one layout, `IMSpotlightLayout`, so every
// element in focus looks and behaves the same: solid, low on the screen, and
// gone again on a tap outside, a drag down, or the escape gesture.
//
// Presentation surfaces are modifier-only: `.imSpotlight` and
// `.imPickerSpotlight` are the public entries, and the layout stays internal.

extension View {
    /// Brings one item into the spotlight over the receiver: the screen
    /// blurs (the modal backdrop every iOSMtrls overlay shares), and the item
    /// sits up close on a solid card, low on the screen where the remote's
    /// tiles sit, with an optional section-header title above it and an
    /// optional row of tiles below it.
    ///
    /// Setting `item` non-nil presents; a tap outside, a drag down, or the
    /// VoiceOver escape gesture sets it back to `nil`, and so should each
    /// tile's action. Attach to your scene-root view so the blur covers the
    /// full screen. Open it from a press and hold with `.imHoldable(_:)` on
    /// each item inside the receiver: the hold sets `item`, and VoiceOver
    /// gets the item's tiles as its custom actions, so the two can't drift.
    ///
    /// The screen behind is blurred and washed toward the mode — white in
    /// light mode, black in dark — so the title reads over anything,
    /// including sharp art. The card is always solid, whatever the scene's
    /// surfaces are: a
    /// frosted card or a translucent row comes up opaque, so the thing in
    /// focus is the clearest thing on the screen. Give `content` its own
    /// padding; a card it brings is nested in the spotlight's and draws
    /// nothing. The card hugs the content's width and centers. When large
    /// text makes it taller than the room above the tiles, it scrolls.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the way.
    ///
    /// - Parameters:
    ///   - item: The item in focus. Non-nil presents.
    ///   - title: A section header above the card — a field's name, a
    ///     day — or `nil` (the default) for none. A held item usually needs
    ///     none: it is the thing you were just touching.
    ///   - content: The item up close.
    ///   - actions: What to do with it: one `IMActionGridRow` of two to four
    ///     tiles, at the `IMActionGrid` insets. The same tiles are a held
    ///     item's VoiceOver actions, named by their accessibility labels.
    public func imSpotlight<Item, Content: View, Actions: View>(
        item: Binding<Item?>,
        title: @escaping (Item) -> String? = { _ in nil },
        @ViewBuilder content: @escaping (Item) -> Content,
        @ViewBuilder actions: @escaping (Item) -> Actions
    ) -> some View {
        modifier(IMSpotlightModifier(item: item, title: title, spotlightContent: content, actions: actions))
    }

    /// The spotlight with no tiles: the item up close, under an optional
    /// title, until a tap outside.
    public func imSpotlight<Item, Content: View>(
        item: Binding<Item?>,
        title: @escaping (Item) -> String? = { _ in nil },
        @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        imSpotlight(item: item, title: title, content: content) { _ in EmptyView() }
    }

    /// Press and hold: calls `onHold` once the receiver has been held for
    /// half a second, with a light impact as the hold registers — the
    /// trigger for an item's `.imSpotlight`.
    ///
    /// The hold runs ahead of the receiver's own tap, so a hold cancels the
    /// tap and a tap (which ends before the hold) still does the item's main
    /// thing. A vertical drag that starts on the item still scrolls: the
    /// hold fails once the touch moves. Pass `isEnabled: false` to leave the
    /// receiver tap-only.
    ///
    /// The hold is a touch gesture: give VoiceOver the same actions on the
    /// item directly with `.accessibilityActions`. To open an item's
    /// `.imSpotlight`, hold it with `.imHoldable(_:)`, which does that for
    /// you.
    public func imHoldable(isEnabled: Bool = true, onHold: @escaping () -> Void) -> some View {
        modifier(IMHoldableModifier(isEnabled: isEnabled, onHold: onHold))
    }

    /// Press and hold that brings `item` into the enclosing
    /// `.imSpotlight` for its type: the hold sets that spotlight's `item`,
    /// with the same half-second press, light impact and tap and scroll
    /// behavior as `.imHoldable(isEnabled:onHold:)`.
    ///
    /// VoiceOver can't hold, so the receiver offers the spotlight's tiles
    /// for `item` as its custom actions, in tile order, each named by the
    /// tile's accessibility label and running the tile's action. The tiles
    /// are defined once, in the spotlight's `actions`, so what a hold shows
    /// and what VoiceOver offers never drift apart. On a row that swipes or
    /// reorders, the tiles come first, then the moves, then the swipe
    /// actions. On a container, every element in it offers them.
    ///
    /// Outside a spotlight for `Item`, or with `isEnabled: false`, the
    /// receiver is left tap-only and offers nothing.
    ///
    /// - Parameters:
    ///   - item: The item the receiver shows, as the spotlight takes it.
    ///   - isEnabled: Whether the hold, and its actions, are on.
    public func imHoldable<Item>(_ item: Item, isEnabled: Bool = true) -> some View {
        modifier(IMHeldItemModifier(item: item, isEnabled: isEnabled))
    }
}

/// What `.imSpotlight` hands the holds inside it, keyed by its item's type:
/// how to bring an item up, and the item's tiles.
struct IMHeldSpotlight<Item> {
    let present: (Item) -> Void
    let tiles: (Item) -> AnyView
}

extension EnvironmentValues {
    /// The enclosing spotlights, an `IMHeldSpotlight<Item>` for each item
    /// type, keyed by `ObjectIdentifier(Item.self)`.
    @Entry var imHeldSpotlights: [ObjectIdentifier: Any] = [:]

    /// Whether the tiles are being read as VoiceOver actions rather than
    /// drawn: `IMActionGridButton` is then a plain button named by its
    /// accessibility label, and `IMActionGridRow` is just its tiles.
    @Entry var imTilesAsActions = false
}

/// `.imHoldable(_:)`: the hold, opening the enclosing spotlight, and the
/// item's tiles (after the row's moves and swipes, when it has any) as its
/// VoiceOver actions.
private struct IMHeldItemModifier<Item>: ViewModifier {
    let item: Item
    let isEnabled: Bool

    @Environment(\.imHeldSpotlights) private var spotlights
    @Environment(\.imRowActions) private var rowActions

    func body(content: Content) -> some View {
        let spotlight = isEnabled ? spotlights[ObjectIdentifier(Item.self)] as? IMHeldSpotlight<Item> : nil
        // The row's moves and swipes are declared here, inside the tiles, so
        // VoiceOver offers them after the tiles; the row is told it needn't.
        let row = spotlight == nil ? [] : rowActions

        content
            .modifier(IMHoldableModifier(isEnabled: spotlight != nil) { spotlight?.present(item) })
            .imOfferedActions(row)
            .accessibilityActions {
                if let spotlight {
                    // Declared last-first, so VoiceOver offers them in tile
                    // order.
                    Group(subviews: spotlight.tiles(item)) { tiles in
                        ForEach(tiles.reversed()) { $0 }
                    }
                    .environment(\.imTilesAsActions, true)
                }
            }
            .transformPreference(IMRowActionsTakenKey.self) { $0 = $0 || !row.isEmpty }
    }
}

/// `.imHoldable`'s gesture and haptic.
private struct IMHoldableModifier: ViewModifier {
    let isEnabled: Bool
    let onHold: () -> Void

    /// Bumped on every hold, to play the impact.
    @State private var holds = 0

    func body(content: Content) -> some View {
        content
            // Ahead of the receiver's tap: a hold cancels it, and a tap ends
            // the hold early.
            .highPriorityGesture(
                LongPressGesture().onEnded { _ in
                    holds += 1
                    onHold()
                },
                isEnabled: isEnabled
            )
            .sensoryFeedback(.impact(weight: .light), trigger: holds)
    }
}

/// The spotlight's backdrop washes the blurred screen toward the mode, so its
/// title, set directly on the blur as on art in the mode's tone, holds its
/// contrast over anything behind it, sharp or blurred: white 0.6 holds the
/// light art secondary (`#2C2C2E`) at 4.89:1 over black, and black 0.66
/// holds the dark one (`#D1D1D6`) at 4.77:1 over white.
let spotlightModeWash = IMModalModeWash(light: 0.6, dark: 0.66)

/// `.imSpotlight`'s presenter: the shared dismissable `IMModalBackdrop` over
/// `IMSpotlightLayout`, fading in and out as one on `overlayFade`.
///
/// The card fades out **in the tree**, not as a removed view under a
/// transition. A pick usually changes what the card shows (a checked row
/// moves), and SwiftUI lays a removed view out again on its async render
/// thread while the fade runs, which calls the content's main-actor closures
/// (a `ForEach`'s rows) off the main thread and traps under Swift 6. A card
/// still in the tree is laid out on the main thread like any view, so any
/// content is safe; it leaves the tree once the fade has finished.
private struct IMSpotlightModifier<Item, SpotlightContent: View, Actions: View>: ViewModifier {
    @Binding var item: Item?
    let title: (Item) -> String?
    let spotlightContent: (Item) -> SpotlightContent
    let actions: (Item) -> Actions

    /// The item the card last drew, which outlives `item` while the card
    /// fades out, so it fades with its content intact.
    @State private var drawn = IMSpotlightDrawnItem<Item>()
    /// Whether the card is faded in; the fade animates on it.
    @State private var isLit = false
    /// Whether a fade-out is running, so its end can take the card out.
    @State private var isFadingOut = false

    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            // The holds inside open it and offer its tiles to VoiceOver.
            .transformEnvironment(\.imHeldSpotlights) { [$item, actions] spotlights in
                spotlights[ObjectIdentifier(Item.self)] = IMHeldSpotlight<Item>(
                    present: { $item.wrappedValue = $0 },
                    tiles: { AnyView(actions($0)) }
                )
            }
            // Up the tree, ORed in, like every overlay's report.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || item != nil }
            .overlay {
                if let shown = item ?? drawn.item {
                    let _ = drawn.note(shown)
                    IMModalBackdrop(modeWash: spotlightModeWash, dismiss: .dismiss(onDismiss: { self.item = nil })) {
                        IMSpotlightLayout(title: title(shown)) {
                            spotlightContent(shown)
                        } actions: {
                            actions(shown)
                        }
                    }
                    .opacity(isLit ? 1 : 0)
                    // Fading out, it takes no touches and leaves VoiceOver.
                    .allowsHitTesting(item != nil)
                    .accessibilityHidden(item == nil)
                    // In and out by its own opacity, never as a removed view.
                    .transition(.identity)
                }
            }
            .onChange(of: item != nil, initial: true) { _, isPresented in
                // A gentle ease already, so it reads the same under Reduce
                // Motion.
                if isPresented {
                    isFadingOut = false
                    withAnimation(tokens.motion.overlayFade) { isLit = true }
                } else if isLit {
                    isFadingOut = true
                    withAnimation(tokens.motion.overlayFade) {
                        isLit = false
                    } completion: {
                        // Unless it came back while fading.
                        guard isFadingOut, item == nil else { return }
                        drawn.item = nil
                        isFadingOut = false
                    }
                }
            }
    }
}

/// The item the spotlight's card last drew. A reference, so the presenter
/// can note it while it draws without invalidating itself.
@MainActor
private final class IMSpotlightDrawnItem<Item> {
    var item: Item?

    func note(_ item: Item) {
        self.item = item
    }
}

/// The spotlight's layout, over the shared `IMModalBackdrop` blur: an
/// optional section-header title, the element on a solid card, and an
/// optional row of tiles, low on the screen where the remote's tiles sit.
///
/// **Internal.** `.imSpotlight` and `imFieldSpotlight` (behind
/// `.imPickerSpotlight` and the date, color and menu pickers, which present
/// from inside sheets through a full-screen cover) both lay out through it,
/// so every element in focus looks the same.
///
/// - The card and the tiles are always solid: the card draws `fill: .solid`,
///   and the whole layout sits under an explicit `.elevated` surface style,
///   whatever the scene set around it (a date pill inside a card hands its
///   cover the card's `.flat`). A card the content
///   brings is nested in it and draws nothing (`Layout.md`).
/// - The content brings its own padding; the card adds none. The card hugs
///   the content's width and centers.
/// - The tiles sit at the `IMActionGrid` insets, `spacing.xxl` above the
///   bottom, the card `spacing.md` above them. When large text makes the
///   card taller than the room above the tiles, it scrolls.
/// - The strip above stays empty, so a tap or a drag down there reaches the
///   backdrop's dismissal catcher.
struct IMSpotlightLayout<Focus: View, Actions: View>: View {
    let title: String?
    let focus: Focus
    let actions: Actions

    @Environment(\.imTokens) private var tokens
    @Environment(\.colorScheme) private var colorScheme

    init(
        title: String? = nil,
        @ViewBuilder focus: () -> Focus,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = title
        self.focus = focus()
        self.actions = actions()
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: tokens.spacing.xxl)
            VStack(spacing: tokens.spacing.md) {
                VStack(alignment: .leading, spacing: tokens.spacing.md) {
                    if let title {
                        IMSectionHeader(title)
                            .accessibilityAddTraits(.isHeader)
                            // On the washed blur, as on art in the mode's tone.
                            .imContentBackground(.art(IMArtTone(colorScheme)))
                            .environment(\.imArtSecondaryHolds, true)
                    }
                    ViewThatFits(in: .vertical) {
                        card
                        ScrollView {
                            card
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                }
                .padding(.horizontal, tokens.spacing.lg)
                if Actions.self != EmptyView.self {
                    actions
                        .padding(.horizontal, tokens.spacing.lg)
                }
            }
            .padding(.bottom, tokens.spacing.xxl)
            // Ahead of the spacer, so the card gets the whole height above
            // the tiles before the spacer takes what's left.
            .layoutPriority(1)
        }
        // Card and tiles solid whatever surface style reached here: a date
        // pill inside a card hands its cover the card's `.flat`, which would
        // leave the tiles with no fill.
        .imSurfaceStyle(.elevated)
    }

    private var card: some View {
        focus
            .imCard(padding: EdgeInsets(), fill: .solid)
            // Its own height, not the room offered.
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }
}

extension IMSpotlightLayout where Actions == EmptyView {
    /// An element in focus with no tiles under it.
    init(title: String? = nil, @ViewBuilder focus: () -> Focus) {
        self.init(title: title, focus: focus) { EmptyView() }
    }
}

// MARK: - A picker in the spotlight

extension View {
    /// Brings a set of options into the spotlight from the receiver — any
    /// control, a text button showing the playback speed or a sleep-timer
    /// glyph: the screen blurs, and `title` sits over the options on the
    /// solid card, low on the screen, with no tiles under it.
    ///
    /// Setting `isPresented` to `true` opens it; a tap outside, a drag down,
    /// or the VoiceOver escape gesture closes it, and so does a pick in
    /// `IMPickerOptions`, the option rows `IMMenuPicker` opens: the current
    /// option checked, a tap that writes the selection and closes. Content of
    /// your own closes it by setting `isPresented` to `false`. Either way it
    /// opens and closes with no motion but its own fade.
    ///
    /// Attach it to the control that opens it, not the scene root: it
    /// presents above everything — a sheet, the remote and its menu — so it
    /// works from inside any of them. The control has to stay on screen while
    /// it is open.
    ///
    /// The screen behind is blurred and washed toward the mode, so the title
    /// reads over anything, and the card is always solid. Give `content` its
    /// own padding; the card hugs its width and centers, and scrolls when
    /// large text makes it taller than the screen.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the way.
    ///
    /// ```swift
    /// IMIconButton(label: speed.title, accessibilityLabel: "Playback speed") {
    ///     choosingSpeed = true
    /// }
    /// .imPickerSpotlight(isPresented: $choosingSpeed, title: "Playback speed") {
    ///     IMPickerOptions(selection: $speed, options: Speed.allCases, display: \.title)
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - isPresented: Whether the options are up.
    ///   - title: What is being picked, as a section header over the card —
    ///     the control opening it may be a glyph that doesn't say.
    ///   - content: The options, usually `IMPickerOptions`.
    public func imPickerSpotlight<Content: View>(
        isPresented: Binding<Bool>,
        title: String,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        imFieldSpotlight(isPresented: isPresented, title: title, content: content)
    }

    /// A field's picker in the spotlight, `.imPickerSpotlight` with an
    /// optional title: the picker rows (`.imRow` dates, `IMColorPicker`,
    /// `IMMenuPicker`) present through it, and a menu picker with a custom
    /// label has no title.
    func imFieldSpotlight<Content: View>(
        isPresented: Binding<Bool>,
        title: String?,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(IMFieldSpotlightModifier(isPresented: isPresented, title: title, spotlightContent: content))
    }
}

extension EnvironmentValues {
    /// The picker spotlight the view sits in; `nil` outside one.
    /// `IMPickerOptions` closes it after a pick.
    @Entry var imPickerSpotlight: IMPickerSpotlightCover? = nil
}

/// Whether a picker spotlight's cover is up. A reference held in the
/// presenter's state, so the environment hands it to the content without
/// invalidating anything, and the content can close it.
@MainActor @Observable
final class IMPickerSpotlightCover {
    var isUp = false

    /// Takes the cover down with no motion of its own.
    func close() {
        imInstantSwitch { isUp = false }
    }
}

/// `imFieldSpotlight`'s presenter. The controls it opens from sit inside
/// sheets, cards and the remote's menu, where a scene-root overlay can't
/// reach, so it presents through a full-screen cover with a clear background
/// — above everything, a sheet included. The cover follows `isPresented`
/// through `imInstantSwitch`, so it adds no motion of its own whoever flips
/// the binding, and writes it back when it closes; the backdrop fades in
/// itself.
private struct IMFieldSpotlightModifier<SpotlightContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let title: String?
    let spotlightContent: () -> SpotlightContent

    @State private var cover = IMPickerSpotlightCover()

    func body(content: Content) -> some View {
        content
            // Up the tree, ORed in, like every overlay's report: the cover's
            // own content reports to its own presentation, not to the hub.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || isPresented }
            .onChange(of: isPresented, initial: true) { _, isPresented in
                guard cover.isUp != isPresented else { return }
                imInstantSwitch { cover.isUp = isPresented }
            }
            .onChange(of: cover.isUp) { _, isUp in
                guard !isUp, isPresented else { return }
                imInstantSwitch { isPresented = false }
            }
            .fullScreenCover(isPresented: $cover.isUp) {
                IMFieldSpotlight(title: title, content: spotlightContent, onDismiss: cover.close)
                    .environment(\.imPickerSpotlight, cover)
                    .presentationBackground(.clear)
            }
    }
}

/// `imFieldSpotlight`'s cover content: the dismissable `IMModalBackdrop`
/// over `IMSpotlightLayout`, fading in on `overlayFade`.
private struct IMFieldSpotlight<Content: View>: View {
    let title: String?
    let content: () -> Content
    let onDismiss: () -> Void

    @State private var isShowing = false
    @Environment(\.imTokens) private var tokens

    var body: some View {
        IMModalBackdrop(modeWash: spotlightModeWash, dismiss: .dismiss(onDismiss: onDismiss)) {
            IMSpotlightLayout(title: title) {
                content()
            }
        }
        .opacity(isShowing ? 1 : 0)
        .animation(tokens.motion.overlayFade, value: isShowing)
        .onAppear { isShowing = true }
    }
}

// MARK: - Previews

/// A held row in the spotlight over a frosted list: the row comes up solid
/// over two tiles.
struct SpotlightPreviewContent: View {
    var title: String? = nil
    @State private var held: String? = "Reasoning about reasoning"

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(["Reasoning about reasoning", "Cache-warm policies", "Long context vs. retrieval"], id: \.self) { name in
                    IMListRow(title: name, subtitle: "Latent Notes")
                        .imHoldable(name)
                }
            }
            .imCard(fill: .frosted)
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
        .imSpotlight(item: $held, title: { _ in title }) { name in
            IMListRow(title: name, subtitle: "Latent Notes")
        } actions: { _ in
            IMActionGridRow(
                IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share") {},
                IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) {}
            )
        }
    }
}

#Preview("imSpotlight") {
    SpotlightPreviewContent()
}

#Preview("imSpotlight · Dark") {
    SpotlightPreviewContent()
        .preferredColorScheme(.dark)
}

#Preview("imSpotlight · Title") {
    SpotlightPreviewContent(title: "Saved")
}
