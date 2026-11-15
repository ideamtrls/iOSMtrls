import SwiftUI

// `.imSheet(isPresented:height:title:content:)` /
// `.imSheet(item:height:title:content:)` — modal companion to `.imPanel`. A
// frosted card (opaque under Reduce Transparency) with a drag handle that
// slides up from the bottom, optionally titled under the handle; downward
// drag-to-dismiss shares `.imActionsOverlay`'s dismiss-threshold token. Tap
// outside the card also dismisses. `.imDiscardGuard(_:)` inside the content
// makes those three gestures ask "Discard Changes?" while the content has
// unsaved changes.
//
// Attach `.imSheet(...)` to your scene-root view so the card rides the bottom
// edge of the screen and the tap-catcher covers the full surface — attaching
// to a sub-component clips the card to that component's frame.
//
// Unlike `.imActionsOverlay`, the sheet does *not* blur the screen around it
// — its frosted card just floats on top, the way iOS's stock `.sheet()` does.
// An invisible tappable scrim sits behind the card so taps outside dismiss
// instead of landing on the underlying content.
//
// Implemented as a custom overlay (rather than wrapping SwiftUI's
// `.sheet(isPresented:)`) so that a) the underlying content stays fully
// visible without a modal scrim, b) tap-outside dismisses without going
// through `.presentationBackgroundInteraction`, and c) the surface
// vocabulary (corner radius, frost, edge, elevation) is ours, not the
// system's.

/// How tall an `.imSheet` card grows.
public enum IMSheetHeight: Sendable, Hashable {
    /// Sizes to its content and rides the bottom edge, capped so it can never
    /// exceed the screen height.
    case content
    /// Fills the screen, stopping just below the top safe area so the grabber
    /// clears the status bar / Dynamic Island (default).
    case full
}

extension View {
    /// Present a iOSMtrls sheet over the receiver. The sheet card floats on top
    /// without blurring the screen around it; tap-outside or downward drag
    /// dismisses. `height` controls how tall the card grows — `.full` (default)
    /// fills the screen below the top safe area; `.content` sizes to its
    /// content. Either way the card never exceeds the screen height: taller
    /// content is clipped at the bottom, so host anything that can overflow in
    /// its own `ScrollView` (the grabber strip above it stays a drag-to-dismiss
    /// handle). Attach to your scene-root view so the card spans the full
    /// screen edge-to-edge.
    ///
    /// `title` puts a centered title under the grabber, read by VoiceOver as
    /// a heading. It stays put above the content: a `ScrollView` in the
    /// content starts below it and scrolls under it, softening and fading
    /// out as it reaches the title, so content never reads through it. Pass
    /// the content without a title of its own. `nil` (the default) leaves the
    /// sheet untitled. Keep a presented sheet's title either nil or non-nil
    /// for its whole presentation; switching rebuilds the content and resets
    /// its state.
    ///
    /// The card is frosted whatever the app's surface setting
    /// (``IMTokens/surfaceFill``): it blurs the screen behind it under
    /// ``IMTheme/Frosted/fill``, with the light ``IMTheme/Frosted/edge``, and
    /// the title's backing is the same frost. What the sheet holds sits on
    /// that frost and follows the setting where the sheet is attached: solid
    /// in a solid app (rows in a solid `.imCard()`, solid buttons and
    /// fields), tinted in a frosted one. Under Reduce Transparency the card
    /// and the title's backing are the opaque ``IMTheme/Surface/primary``,
    /// outlined with the ``IMTheme/selectionRing`` hairline, and what the
    /// sheet holds is solid.
    ///
    /// To ask before a drag, a tap outside or the escape gesture throws
    /// away unsaved changes, apply ``SwiftUICore/View/imDiscardGuard(_:)``
    /// inside the content.
    ///
    /// ```swift
    /// .imSheet(isPresented: $showsHelp, height: .content, title: "Help") {
    ///     ScrollView { … }
    /// }
    /// ```
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the sheet's way — overlays take the user's
    /// attention and always render above a floating hub.
    public func imSheet<C: View>(
        isPresented: Binding<Bool>,
        height: IMSheetHeight = .full,
        title: String? = nil,
        @ViewBuilder content: @escaping () -> C
    ) -> some View {
        modifier(IMSheetPresentedModifier(isPresented: isPresented, height: height, title: title, sheetContent: content))
    }

    /// Present a iOSMtrls sheet built from `item` whenever `item.wrappedValue`
    /// is non-nil — the `.sheet(item:)` counterpart of
    /// ``SwiftUICore/View/imSheet(isPresented:height:title:content:)``, with
    /// the same frosted card, `height` behavior, `title`, and dismissal.
    /// Tap-outside or downward drag sets the item back to `nil`. Replacing the item with one of a
    /// different `id` while the sheet is up swaps its content in place with
    /// fresh view state, so per-item `@State` never carries over. Attach to
    /// your scene-root view so the card spans the full screen edge-to-edge.
    /// To ask before a drag, a tap outside or the escape gesture throws
    /// away unsaved changes, apply ``SwiftUICore/View/imDiscardGuard(_:)``
    /// inside the content.
    ///
    /// While presented it reports `true` through
    /// `IMOverlayActivePreferenceKey`, so an enclosing `.imFloatingActions`
    /// hub fades its button out of the sheet's way — overlays take the user's
    /// attention and always render above a floating hub.
    public func imSheet<Item: Identifiable, C: View>(
        item: Binding<Item?>,
        height: IMSheetHeight = .full,
        title: String? = nil,
        @ViewBuilder content: @escaping (Item) -> C
    ) -> some View {
        modifier(IMItemSheetModifier(item: item, height: height, title: title, sheetContent: content))
    }

    /// Apply inside an `.imSheet`'s content. While `hasChanges` is true, a drag
    /// past the dismiss threshold, a tap outside the card, or the VoiceOver
    /// escape gesture leaves the sheet up: the card settles back and an alert
    /// asks "Discard Changes?" (Discard Changes / Keep Editing). Closing the
    /// sheet from code never asks. Outside a sheet it does nothing.
    ///
    /// ```swift
    /// .imSheet(isPresented: $editing, title: "Edit Reminder") {
    ///     ReminderForm(draft: $draft)
    ///         .imDiscardGuard(draft != reminder)
    /// }
    /// ```
    ///
    /// The guard reports to the nearest enclosing sheet only, so a sheet's
    /// changes never make a sheet beneath it ask.
    public func imDiscardGuard(_ hasChanges: Bool) -> some View {
        // ORed into the subtree's value (`transformPreference`), the way
        // `IMOverlayActivePreferenceKey` composes, so several guards in one
        // sheet's content ask while any of them has changes.
        transformPreference(IMDiscardGuardKey.self) { $0 = $0 || hasChanges }
    }
}

/// `true` while any `.imDiscardGuard(_:)` in a sheet's content reports unsaved
/// changes. Read and reset by the sheet presenter on its card's content, so it
/// never reaches an enclosing sheet.
struct IMDiscardGuardKey: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

/// `isPresented:` driver: reads the Bool binding and hands the shared
/// presenter its state and dismissal.
private struct IMSheetPresentedModifier<C: View>: ViewModifier {
    @Binding var isPresented: Bool
    let height: IMSheetHeight
    let title: String?
    let sheetContent: () -> C

    func body(content: Content) -> some View {
        content.modifier(
            IMSheetPresenter(
                isPresented: isPresented,
                height: height,
                title: title,
                onDismiss: { isPresented = false },
                sheetContent: sheetContent
            )
        )
    }
}

/// `item:` driver: presents while the item is non-nil and dismisses by
/// clearing it. The content is re-identified per item `id`, so replacing
/// one item with another starts the new content with fresh view state. The
/// card leaves drawing the item it last drew.
private struct IMItemSheetModifier<Item: Identifiable, C: View>: ViewModifier {
    @Binding var item: Item?
    let height: IMSheetHeight
    let title: String?
    let sheetContent: (Item) -> C

    /// The item the card last drew, which outlives `item` while the card
    /// leaves, so it leaves with its content intact.
    @State private var drawn = IMDrawnItem<Item>()

    func body(content: Content) -> some View {
        content.modifier(
            IMSheetPresenter(
                isPresented: item != nil,
                height: height,
                title: title,
                onDismiss: { item = nil },
                onGone: { [drawn] in drawn.item = nil },
                sheetContent: {
                    (item ?? drawn.item).map { shown in
                        drawn.note(shown)
                        return sheetContent(shown).id(shown.id)
                    }
                }
            )
        )
    }
}

/// The sheet presentation both drivers share: preference report, tap-outside
/// catcher, card, drag-dismiss, the discard prompt, and the present/dismiss
/// motion.
///
/// The card slides out **in the tree**, not as a removed view under a
/// transition (`IMPresence`): a sheet's own buttons usually change what it
/// shows as they close it (a picked row, a saved draft), and the card leaves
/// with that change in it, laid out on the main thread like any view. It
/// leaves the tree once the slide has finished.
private struct IMSheetPresenter<C: View>: ViewModifier {
    let isPresented: Bool
    let height: IMSheetHeight
    let title: String?
    /// Closes the sheet. Main-actor isolated so the discard prompt's
    /// Discard Changes action can call it.
    let onDismiss: @MainActor () -> Void
    /// Called once the card has left the tree.
    var onGone: () -> Void = {}
    let sheetContent: () -> C
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// What the content's `.imDiscardGuard(_:)` reports: whether a gesture
    /// asks before it closes the sheet.
    @State private var hasChanges = false
    /// The "Discard Changes?" alert, while it's up.
    @State private var discardPrompt: IMAlert.Item?
    /// Whether the card is in the tree and up.
    @State private var presence = IMPresence()

    // Drag-handle capsule metrics — sized to read as the system sheet
    // grabber so the affordance is instantly familiar.
    private let dragHandleWidth: CGFloat = 36
    private let dragHandleHeight: CGFloat = 5

    /// The grabber strip above the content: the capsule, its top padding and
    /// the card's gap below it — how far the card's top edge lies above a
    /// title bar.
    private var grabberStripHeight: CGFloat {
        tokens.spacing.sm + dragHandleHeight + tokens.spacing.md
    }

    func body(content: Content) -> some View {
        content
            // Report presentation UP the tree so an enclosing
            // `.imFloatingActions` hub moves its button out of the sheet's
            // way. ORed into the subtree's value (`transformPreference`) so
            // stacked overlay modifiers' reports compose.
            .transformPreference(IMOverlayActivePreferenceKey.self) { $0 = $0 || isPresented }
            .overlay {
                // The GeometryReader itself respects the safe area, so its
                // reported insets are real: `top` is what `.full` uses to stop
                // the card just below the status bar / Dynamic Island, and
                // `bottom` is the keyboard height when it's up (the home
                // indicator when it's not). The inner ZStack ignores the safe
                // area entirely so the card fill spans the whole screen — under
                // the home indicator AND under the keyboard, so the keyboard's
                // rounded corners sit on the sheet. The card's *content* is then
                // padded up by `bottom` to stay above the keyboard.
                GeometryReader { proxy in
                    ZStack(alignment: .bottom) {
                        if isPresented {
                            // Tap-outside catcher. Transition explicitly with
                            // .opacity so it fades in/out alongside the sheet
                            // rather than popping. The escape action wires the
                            // VoiceOver two-finger scrub / hardware Esc to the
                            // same dismissal, since the tap target is invisible
                            // to assistive tech.
                            Color.clear
                                .imTapCatcher { requestDismiss() }
                                .accessibilityAction(.escape) { requestDismiss() }
                                .transition(.opacity)
                        }
                        // In the tree from the presentation until it has
                        // slid out, so it leaves with its content live.
                        if isPresented || presence.isInTree {
                            sheetCard(
                                topInset: proxy.safeAreaInsets.top,
                                bottomInset: proxy.safeAreaInsets.bottom,
                                // `.content`'s ceiling — the safe-area height keeps
                                // a content-sized sheet within the screen.
                                contentMaxHeight: proxy.size.height
                            )
                            // With changes, a drag past the threshold asks
                            // instead of closing, so the card springs home
                            // under the prompt rather than staying where the
                            // finger let go.
                            .imDragDismiss(
                                direction: .down,
                                threshold: tokens.motion.dismissThreshold,
                                springsBack: hasChanges,
                                isPresented: isPresented,
                                onDismiss: { requestDismiss() }
                            )
                            .modifier(IMSheetCardPosition(isUp: presence.isShown, reduceMotion: reduceMotion))
                            .imLeaving(!isPresented)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .ignoresSafeArea()
                    // The catcher fades on the card's motion.
                    .animation(presentation, value: isPresented)
                }
            }
            // The prompt never outlives the sheet, and however the sheet
            // closes, it opens clean next time: its card's guard reports
            // afresh.
            .onChange(of: isPresented, initial: true) { _, presented in
                if !presented { discardPrompt = nil }
                presence.update(isPresented: presented, animation: presentation) { [onGone] in
                    hasChanges = false
                    onGone()
                }
            }
            // After the sheet's overlay, so the prompt covers the card. The
            // alert blocks input, so neither the catcher nor the drag can act
            // under it.
            .imAlert(item: $discardPrompt)
    }

    /// Present/dismiss with `modalSpring`; softened to the gentle
    /// `overlayFade` ease under Reduce Motion.
    private var presentation: Animation {
        tokens.motion.resolved(tokens.motion.modalSpring, reduceMotion: reduceMotion)
    }

    /// The one dismissal the catcher, the escape action and the drag share:
    /// closes the sheet, or, while the content reports changes, asks first.
    private func requestDismiss() {
        guard hasChanges else {
            onDismiss()
            return
        }
        let dismiss = onDismiss
        discardPrompt = IMAlert.Item(
            title: "Discard Changes?",
            message: "Your changes won't be saved.",
            confirm: .init(label: "Discard Changes", role: .destructive) { dismiss() },
            cancel: .init(label: "Keep Editing")
        )
    }

    /// The caller's content, with its `.imDiscardGuard(_:)` read here and
    /// reset, so it never reaches an enclosing sheet.
    private var guardedContent: some View {
        sheetContent()
            .onPreferenceChange(IMDiscardGuardKey.self) { hasChanges = $0 }
            .transformPreference(IMDiscardGuardKey.self) { $0 = false }
    }

    private func sheetCard(topInset: CGFloat, bottomInset: CGFloat, contentMaxHeight: CGFloat) -> some View {
        // Top-only rounded corners — the bottom is anchored to the screen edge,
        // so square bottom corners look correct.
        let shape = UnevenRoundedRectangle(
            cornerRadii: RectangleCornerRadii(
                topLeading: tokens.radius.lg,
                bottomLeading: 0,
                bottomTrailing: 0,
                topTrailing: tokens.radius.lg
            ),
            style: .continuous
        )

        let card = VStack(spacing: tokens.spacing.md) {
            Capsule()
                .fill(IMTheme.Icon.muted)
                .frame(width: dragHandleWidth, height: dragHandleHeight)
                .padding(.top, tokens.spacing.sm)
                // Over the title's backing, which reaches up under it.
                .zIndex(1)

            if let title {
                guardedContent
                    .modifier(IMSheetTitleBar(title: title, reach: grabberStripHeight))
            } else {
                guardedContent
            }
        }
        // Content clears the keyboard when it's up (bottomInset == keyboard
        // height), the home indicator when it's not — while the card fill below
        // extends to the screen's bottom edge under both, so nothing shows
        // through behind the keyboard's rounded corners.
        .padding(.bottom, max(tokens.spacing.xxl, bottomInset))
        // `.full` fills the height (the trailing `.padding(.top, topInset)` keeps
        // the grabber below the status bar); `.content` is capped at
        // `contentMaxHeight` (the safe-area height) so it can never exceed the
        // screen. Content is top-aligned and the card is clipped to its shape,
        // so anything taller is cut off at the bottom rather than spilling over
        // — host content that can overflow in its own ScrollView to scroll it,
        // with the grabber strip above as a drag-to-dismiss handle.
        .frame(
            maxWidth: .infinity,
            maxHeight: height == .full ? .infinity : contentMaxHeight,
            alignment: .top
        )

        // A flexible `maxHeight` frame grows to its cap whenever the proposal
        // allows, so `.content` proposes the card its ideal height instead —
        // the frame above clamps that to the cap, giving `min(ideal, cap)`.
        return IMSheetHeightLayout(height: height) { card }
            .clipShape(shape)
            .modifier(IMSheetCardSurface(shape: shape))
            .padding(.top, height == .full ? topInset : 0)
            // The card reaches the screen's bottom edge, keyboard or not: the
            // bottom padding above, measured from that edge, is what clears
            // the home indicator or the keyboard. Respecting either safe area
            // here as well would clear it twice and stop the content short.
            .ignoresSafeArea(edges: .bottom)
    }

}

/// Where the sheet card sits as it comes and goes, in the tree: up, or its
/// own height below, off the screen's bottom edge, so it slides up from the
/// bottom and back down; under Reduce Motion it stays put and cross-dissolves.
private struct IMSheetCardPosition: ViewModifier {
    let isUp: Bool
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        let isBelow = !isUp && !reduceMotion
        content
            .opacity(isUp || !reduceMotion ? 1 : 0)
            .visualEffect { content, geometry in
                content.offset(y: isBelow ? geometry.size.height : 0)
            }
    }
}

/// The sheet card's fill, shadow and edge. Frosted in either setting: the
/// frosted recipe (`ElevatedSurfaceBackground` and `ElevatedSurfaceEdge` in
/// the frosted look), the backdrop blur under the frosted fill, the light
/// edge, and the `.medium` shadow outside the shape only; the content is
/// told it sits on frost, so it takes the next look from the app's setting:
/// solid in a solid app, tinted in a frosted one. Under Reduce Transparency
/// the card is opaque instead: `Surface.primary` casting the `.medium`
/// shadow, the selection-ring hairline around it in both modes, and its
/// content on that opaque surface. Either way the shadow is cast by a
/// background shape, not the clipped content above it, so scrolling or
/// pressing inside the sheet never re-renders its blur passes. Reduce
/// Transparency changes only what the one background and the one overlay
/// draw, so the content keeps its identity, and its state (a form's draft,
/// its scroll position), when it is turned on or off.
private struct IMSheetCardSurface<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        content
            .imContentBackground(reduceTransparency ? .surface : .frosted)
            .background {
                // Solid: `Surface.primary` casting the `.medium` shadow.
                ElevatedSurfaceBackground(shape: shape, elevation: .medium, look: reduceTransparency ? .solid : .frosted)
            }
            .overlay {
                if reduceTransparency {
                    // The `.imHairline` ring, in both modes.
                    Color.clear.imHairline(shape)
                } else {
                    ElevatedSurfaceEdge(shape: shape, look: .frosted)
                }
            }
    }
}

/// The sheet's title bar: the title centered under the grabber, hosted in a
/// top `safeAreaBar` over the sheet content. A scroll view in the content
/// starts below the title and scrolls under it, softened by the system's soft
/// top scroll edge. That edge alone is a light blur that fades out toward the
/// bar's bottom, so content scrolled under a title in the middle of the bar
/// stays legible through it. The bar therefore backs the title with the
/// card's own frost, fading out over the bar's bottom padding: content blurs
/// away as it reaches the title, never reads through it, and isn't cut at a
/// hard line. The backing reaches up under the grabber to the card's top
/// edge, so it has no edge of its own inside the card: at rest it re-blurs
/// the card's frost, already smooth, and matches the card with no seam.
/// Under Reduce Transparency, where the card is opaque, the backing is the
/// card's opaque `Surface.primary`, fading the same way, so content fades
/// out as it reaches the title. It ends at the bar's bottom, so content laid
/// out below the bar (a sheet that doesn't scroll) is never covered.
private struct IMSheetTitleBar: ViewModifier {
    let title: String
    /// How far the card's top edge lies above the bar: the grabber strip.
    let reach: CGFloat
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        content
            .scrollEdgeEffectStyle(.soft, for: .top)
            .safeAreaBar(edge: .top, spacing: 0) {
                Text(title)
                    .font(tokens.typography.rowTitle)
                    .foregroundStyle(IMTheme.Text.primary)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, tokens.spacing.lg)
                    .padding(.top, tokens.spacing.sm)
                    .padding(.bottom, tokens.spacing.md)
                    .background { backing.padding(.top, -reach) }
            }
    }

    /// The card's surface behind the title, from the card's top edge,
    /// opaque down to the title's bottom and fading out over the bar's
    /// bottom padding. On frost it is the frosted blur alone: it samples the
    /// card's frost, fill included, so it takes no fill of its own. It blurs
    /// the scrolled content away, and over the card at rest it blurs frost
    /// that's already blurred, so it matches the card. Under Reduce
    /// Transparency it is the card's opaque `Surface.primary`. It takes no
    /// touches in either look, so the bar handles them the same either way.
    @ViewBuilder
    private var backing: some View {
        if reduceTransparency {
            fading(IMTheme.Surface.primary)
                .allowsHitTesting(false)
        } else {
            IMBackdropBlur(radius: IMTheme.Frosted.blurRadius)
                .allowsHitTesting(false)
                .mask { fading(Color.black) }
        }
    }

    /// `color` down to the title's bottom, then fading to clear over the
    /// bar's bottom padding.
    private func fading(_ color: Color) -> some View {
        VStack(spacing: 0) {
            color
            LinearGradient(
                colors: [color, color.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: tokens.spacing.md)
        }
    }
}

/// Sizes the sheet card for its `IMSheetHeight`: `.full` passes the proposal
/// through untouched; `.content` proposes the card's ideal height (at the
/// proposed width) so it hugs its content rather than filling to its cap.
private struct IMSheetHeightLayout: Layout {
    let height: IMSheetHeight

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let card = subviews.first else { return .zero }
        switch height {
        case .full: return card.sizeThatFits(proposal)
        case .content: return card.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        }
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}

// MARK: - Previews

struct SheetPreviewContent: View {
    @State private var presented = true

    var body: some View {
        ScrollView {
            VStack(spacing: IMTheme.Spacing.lg) {
                ForEach(0..<20, id: \.self) { i in
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(height: 64)
                        .overlay(
                            Text("Placeholder row \(i + 1)")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                        )
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
        .imSheet(isPresented: $presented) {
            VStack(spacing: IMTheme.Spacing.md) {
                Text("Sheet title")
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text("Drag down or tap outside to dismiss.")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                Button("Close") { presented = false }
                    .buttonStyle(.imPrimary)
            }
            .padding(IMTheme.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview("IMSheet") {
    SheetPreviewContent()
}

#Preview("IMSheet · Dark") {
    SheetPreviewContent()
        .preferredColorScheme(.dark)
}

/// A titled sheet over a scrolling list. `listOffset` shifts the list up
/// under the title, where scrolling that far puts it.
struct TitledSheetPreviewContent: View {
    var listOffset: CGFloat = 0
    var flatCards = false
    @State private var presented = true

    var body: some View {
        Color.clear
            .background(IMTheme.Surface.page)
            .imSheet(isPresented: $presented, title: "Reading List") {
                ScrollView {
                    VStack(spacing: IMTheme.Spacing.md) {
                        ForEach(0..<12, id: \.self) { i in
                            Text("Saved article \(i + 1)")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(IMTheme.Spacing.lg)
                                .imCard(elevation: flatCards ? .none : .low)
                        }
                    }
                    .padding(IMTheme.Spacing.lg)
                    .offset(y: -listOffset)
                }
            }
    }
}

#Preview("IMSheet · Title") {
    TitledSheetPreviewContent()
}

#Preview("IMSheet · Title · Dark") {
    TitledSheetPreviewContent()
        .preferredColorScheme(.dark)
}
