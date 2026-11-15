import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Circular button floating above content, filled like every other surface
/// in the system in the look the app's surface setting
/// (`IMTokens.surfaceFill`) gives it: in a solid app the opaque
/// `Surface.primary` (white in light, black in dark) plus the selection-ring
/// hairline border; in a frosted app frost — backdrop blur under
/// `IMTheme.Frosted.fill` — with the `IMTheme.Frosted.edge` hairline; solid
/// under Reduce Transparency. Either way it casts its own lift shadow. Rests
/// horizontally centered by default (alignment is configurable) and flush
/// against its container's bottom edge — no built-in bottom inset; caller
/// supplies the action.
///
/// **Glyph is always `plus`.** The FAB opens the remote, the app's main
/// navigation, so it looks the same on every screen. For other glyphs use
/// `IMIconButton`.
///
/// **Always moveable.** A quick tap fires the action; a long-press (300ms)
/// lifts the button with a haptic and lets the user drag it to reposition.
/// There is no static mode.
///
/// The persisted drag offset is owned by the caller via a `Binding<CGSize>`
/// — the FAB itself is short-lived (it's often removed from the view tree
/// when an overlay opens or a tab switches), so internal `@State` would
/// snap the position back to zero every time the button re-mounted.
/// Declare the `offset` state (`@State private var fabOffset: CGSize = .zero`)
/// in the scene root or an ancestor that outlives overlay transitions — owning
/// it in the same view that conditionally mounts the FAB resets the position.
///
/// **Visual-only; present it through `.imFloatingActions`.** The button draws
/// and drags — coordination lives in the hub modifier, which renders it above
/// the scene's content and pushed panels and fades it out of the way while
/// any overlay — sheet, banner, toast, alert, actions menu, loading overlay —
/// is up. Placing the raw button by hand forfeits that guarantee.
///
/// Honors `.disabled(_:)` like any control: a disabled environment stops the
/// button taking taps and drags (its look is unchanged).
public struct IMFloatingActionButton: View {
    /// FAB icon is fixed at `plus` system-wide. The button represents "the
    /// primary affordance for adding something" — different icons would
    /// dilute that meaning. Use a different primitive for non-add actions.
    private static let iconSystemName = "plus"

    /// 56pt circle — comfortably above the 44pt HIG minimum, sized to read
    /// as *the* primary action rather than just another icon button. Public so
    /// callers positioning around the FAB reference the real diameter instead
    /// of copying the literal; a scrolling screen's end clears it with
    /// `imFloatingActionsClearance()`.
    public static let diameter: CGFloat = 56

    /// Glyph size — matches `IMIconButton`'s medium glyph scale.
    private static let iconSize: CGFloat = 22

    // Lift choreography. The FAB casts its own single-layer shadow rather
    // than `.imElevation` because the shadow is animated: it deepens and
    // widens on lift so the button visibly leaves the surface.

    /// Resting / lifted shadow opacities — resting sits near the system
    /// two-layer recipe; lifted darkens to sell the added altitude.
    private static let restingShadowOpacity: Double = 0.15
    private static let liftedShadowOpacity: Double = 0.35

    /// Resting / lifted shadow blur radii — wider cast reads as higher up.
    private static let restingShadowRadius: CGFloat = 8
    private static let liftedShadowRadius: CGFloat = 20

    /// Resting / lifted shadow y-offsets — light stays overhead, so a
    /// higher button throws its shadow further down.
    private static let restingShadowY: CGFloat = 2
    private static let liftedShadowY: CGFloat = 10

    /// Grow slightly on lift so the button feels picked up, not just recolored.
    private static let liftScale: CGFloat = 1.15

    /// Lift/settle spring — a touch quicker than `Motion.snapSpring` so the
    /// pick-up and drop track the finger without lag.
    private static let liftSpring: Animation = .spring(response: 0.28, dampingFraction: 0.82)

    /// How the lift's scale and shadow change: the spring, or instantly under
    /// Reduce Motion. The drag itself still tracks the finger 1:1.
    static func liftAnimation(_ motion: IMTokens.Motion, reduceMotion: Bool) -> Animation? {
        motion.resolvedOrNil(liftSpring, reduceMotion: reduceMotion)
    }

    /// Touch hold that promotes a press into a lift — long enough to keep
    /// quick taps cheap, short enough that dragging doesn't feel gated.
    private static let liftHoldMilliseconds: Int = 300

    /// Releases that traveled less than this are taps, not aborted drags.
    private static let tapSlop: CGFloat = 10

    public let alignment: HorizontalAlignment
    public let accessibilityLabel: String
    public let action: () -> Void

    @Binding private var dragOffset: CGSize
    @State private var liveDrag: CGSize = .zero
    @State private var isLifted: Bool = false
    @State private var liftTask: Task<Void, Never>? = nil
    /// True for the life of a touch. SwiftUI resets it when the gesture ends
    /// *or is cancelled* — `onEnded` only covers the former.
    @GestureState private var isTouching: Bool = false
    #if canImport(UIKit)
    // Created and prepped on the first touch-down (not per init — the FAB
    // re-inits on every scene-root render) so the Taptic Engine is warm by
    // the time the lift timer fires — eliminates first-haptic latency.
    @State private var liftHaptics: UIImpactFeedbackGenerator? = nil
    #endif
    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a floating action button. `offset` is the caller-owned
    /// persisted drag position (see the type docs for why it isn't internal
    /// `@State`); `alignment` picks which edge the FAB rests against before
    /// any drag offset applies.
    public init(
        offset: Binding<CGSize>,
        alignment: HorizontalAlignment = .center,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.alignment = alignment
        self._dragOffset = offset
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        fabRow
    }

    private var fabRow: some View {
        HStack {
            if alignment == .trailing || alignment == .center { Spacer() }
            button
                .offset(
                    x: dragOffset.width + liveDrag.width,
                    y: dragOffset.height + liveDrag.height
                )
                .transaction { txn in
                    // Never let the persisted offset inherit an ambient
                    // animation: not a parent's (a scene transition animating
                    // this FAB into place would make it "glide in" from zero on
                    // remount) and not an implicit on-appear one. The lift's
                    // scale/shadow choreography is untouched — it rides its own
                    // inner `.animation(_:value: isLifted)`, and a live drag
                    // wants no animation anyway so the button tracks the finger.
                    txn.animation = nil
                }
            if alignment == .leading || alignment == .center { Spacer() }
        }
        .padding(.horizontal, tokens.spacing.xl)
    }

    private var button: some View {
        Image(systemName: Self.iconSystemName)
            .font(.system(size: Self.iconSize, weight: .semibold))
            .foregroundStyle(IMTheme.Text.primary)
            .frame(width: Self.diameter, height: Self.diameter)
            .modifier(LiftSurface(isLifted: isLifted))
            .scaleEffect(isLifted ? Self.liftScale : 1.0)
            .animation(Self.liftAnimation(tokens.motion, reduceMotion: reduceMotion), value: isLifted)
            .contentShape(Circle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityAddTraits(.isButton)
            .gesture(dragGesture)
            // `onEnded` never runs for a cancelled touch (system interruption,
            // competing gesture), so the gesture-state reset is the catch-all:
            // it kills the pending lift so a stale task can't lift the button,
            // fire the haptic, or turn the next tap into a drag commit. On a
            // normal release it lands after `onEnded` and is a no-op; either
            // order leaves a tap intact, since a tap never lifts.
            .onChange(of: isTouching) { _, touching in
                if !touching { resetTouch() }
            }
            .onDisappear(perform: resetTouch)
    }

    /// One gesture handles tap, long-press lift, and drag. A hold timer
    /// promotes the touch into a lift; thereafter the button's offset tracks
    /// the finger's translation in screen-space. Quick releases fire `action`.
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($isTouching) { _, touching, _ in touching = true }
            .onChanged { value in
                if liftTask == nil {
                    #if canImport(UIKit)
                    let haptics = liftHaptics ?? UIImpactFeedbackGenerator(style: .medium)
                    if liftHaptics == nil { liftHaptics = haptics }
                    haptics.prepare()
                    #endif
                    liftTask = Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(Self.liftHoldMilliseconds))
                        guard !Task.isCancelled else { return }
                        isLifted = true
                        #if canImport(UIKit)
                        haptics.impactOccurred()
                        #endif
                    }
                }
                if isLifted {
                    liveDrag = value.translation
                }
            }
            .onEnded { value in
                if isLifted {
                    dragOffset.width += value.translation.width
                    dragOffset.height += value.translation.height
                } else if hypot(value.translation.width, value.translation.height) < Self.tapSlop {
                    action()
                }
                resetTouch()
            }
    }

    /// Ends a touch: cancels any pending lift and drops the button to rest.
    private func resetTouch() {
        liftTask?.cancel()
        liftTask = nil
        liveDrag = .zero
        isLifted = false
    }

    /// The circle under the glyph, in the look the app's surface setting
    /// gives it. Solid: the opaque `Surface.primary` circle casting the lift
    /// shadow, with the selection-ring hairline. Otherwise frosted, since the
    /// button only ever stands on the backdrop layer: the frosted recipe,
    /// drawn here rather than by `imElevatedSurface` (whose shadow is a fixed
    /// elevation) so the lift shadow keeps animating. The look changes only
    /// what the one background and the hairline draw, so the glyph keeps its
    /// identity when the look changes (Reduce Transparency turned on, a new
    /// setting).
    private struct LiftSurface: ViewModifier {
        let isLifted: Bool
        @Environment(\.imSurfaceLook) private var look

        func body(content: Content) -> some View {
            let isSolid = look == .solid
            content
                // On frost the glyph sits on frost; on the solid circle it
                // keeps what it sits on.
                .transformEnvironment(\.imContentBackground) { if !isSolid { $0 = .frosted } }
                .background {
                    if isSolid {
                        // The opaque circle casts the lift shadow, not the
                        // glyph on top, so the shadow's blur covers one static
                        // shape while it animates.
                        liftShadow(Circle().fill(IMTheme.Surface.primary))
                    } else {
                        ZStack {
                            // A translucent fill can't cast the shadow (a
                            // shadow follows its caster's alpha), so an opaque
                            // circle casts it and everything inside the button
                            // is masked away, leaving the frost unshadowed. The
                            // caster is inset half a point so its anti-aliased
                            // edge falls inside the cut-out.
                            liftShadow(Circle().inset(by: 0.5).fill(Color.black))
                                .mask {
                                    OutsideOf(shape: Circle())
                                        .fill(style: FillStyle(eoFill: true))
                                }
                                .allowsHitTesting(false)
                            IMBackdropBlur(radius: IMTheme.Frosted.blurRadius)
                                .clipShape(Circle())
                                .allowsHitTesting(false)
                            Circle().fill(IMTheme.Frosted.fill)
                        }
                    }
                }
                .imHairline(Circle(), color: isSolid ? IMTheme.selectionRing : IMTheme.Frosted.edge)
        }

        /// The lift's single-layer shadow on `caster`: resting, or deeper and
        /// wider while lifted.
        private func liftShadow(_ caster: some View) -> some View {
            caster.shadow(
                color: .black.opacity(isLifted ? IMFloatingActionButton.liftedShadowOpacity : IMFloatingActionButton.restingShadowOpacity),
                radius: isLifted ? IMFloatingActionButton.liftedShadowRadius : IMFloatingActionButton.restingShadowRadius,
                y: isLifted ? IMFloatingActionButton.liftedShadowY : IMFloatingActionButton.restingShadowY
            )
        }
    }
}

// MARK: - Floating actions hub

extension View {
    /// The scene's floating action hub: renders an `IMFloatingActionButton`
    /// above the wrapped subtree — including pushed panels, which are
    /// navigation, not overlays — and presents its actions menu above the
    /// button. Attach it to the scene root, after your other presentation
    /// modifiers, so the whole scene sits inside it.
    ///
    /// The floating-hub rule is enforced structurally: overlays always beat
    /// the FAB. Every overlay — the hub's own menu (via `isPresented`) plus
    /// any `.imSheet`, `.imBanner`, `.imToast`, `.imAlert`,
    /// `.imActionsOverlay`, or `.imLoadingOverlay` presented anywhere inside
    /// the wrapped subtree — reports up through
    /// `IMOverlayActivePreferenceKey` and fades the button out of its way, so
    /// attach order can't break it: overlays take the user's attention, and a
    /// floating button never sits on top of one. The fade uses
    /// `motion.overlayFade`, instant under Reduce Motion.
    ///
    /// `offset` is the caller-owned drag position (see
    /// `IMFloatingActionButton`); `bottomInset` lifts the resting button —
    /// e.g. above a batch-selection toolbar. Keep the end of a scrolling
    /// screen clear of the resting button with
    /// `imFloatingActionsClearance()`.
    ///
    /// The button honors `.disabled(_:)` from the hub's environment. Disable it
    /// — e.g. while the scene's content loads — by applying `.disabled(_:)`
    /// *after* this modifier, which disables the wrapped scene along with it; a
    /// `.disabled(_:)` inside the wrapped subtree doesn't reach the button.
    public func imFloatingActions<Menu: View>(
        isPresented: Binding<Bool>,
        offset: Binding<CGSize>,
        alignment: HorizontalAlignment = .center,
        bottomInset: CGFloat = 0,
        accessibilityLabel: String = "Show actions",
        @ViewBuilder menu: @escaping () -> Menu
    ) -> some View {
        modifier(
            IMFloatingActionsModifier(
                isPresented: isPresented,
                offset: offset,
                alignment: alignment,
                bottomInset: bottomInset,
                accessibilityLabel: accessibilityLabel,
                menu: menu
            )
        )
    }
}

extension View {
    /// Keeps the end of this screen's content clear of the floating action
    /// button at rest: adds the button's diameter and `spacing.xl` (plus the
    /// hub's `bottomInset`) into the view's bottom safe area. Apply it to the
    /// scroll view — the content then scrolls under the button and ends
    /// above it, over the bottom safe area, which the scroll view adds as
    /// well — or to a screen that doesn't scroll.
    ///
    /// ```swift
    /// ScrollView {
    ///     feed
    /// }
    /// .imFloatingActionsClearance()
    /// ```
    public func imFloatingActionsClearance() -> some View {
        modifier(IMFloatingActionsClearanceModifier())
    }
}

extension EnvironmentValues {
    /// The enclosing hub's `bottomInset`, so the clearance follows a lifted
    /// button.
    @Entry var imFloatingActionsBottomInset: CGFloat = 0
}

private struct IMFloatingActionsClearanceModifier: ViewModifier {
    @Environment(\.imTokens) private var tokens
    @Environment(\.imFloatingActionsBottomInset) private var bottomInset

    func body(content: Content) -> some View {
        content.safeAreaPadding(.bottom, IMFloatingActionButton.diameter + tokens.spacing.xl + bottomInset)
    }
}

private struct IMFloatingActionsModifier<Menu: View>: ViewModifier {
    @Binding var isPresented: Bool
    @Binding var offset: CGSize
    let alignment: HorizontalAlignment
    let bottomInset: CGFloat
    let accessibilityLabel: String
    let menu: () -> Menu

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        isPresented: Binding<Bool>,
        offset: Binding<CGSize>,
        alignment: HorizontalAlignment,
        bottomInset: CGFloat,
        accessibilityLabel: String,
        @ViewBuilder menu: @escaping () -> Menu
    ) {
        self._isPresented = isPresented
        self._offset = offset
        self.alignment = alignment
        self.bottomInset = bottomInset
        self.accessibilityLabel = accessibilityLabel
        self.menu = menu
    }

    func body(content: Content) -> some View {
        content
            .environment(\.imFloatingActionsBottomInset, bottomInset)
            // `overlayPreferenceValue` reads the overlay-presentation
            // preference reported from anywhere inside `content` and rebuilds
            // just this layer — no state hop, no attach-order dependence.
            .overlayPreferenceValue(IMOverlayActivePreferenceKey.self, alignment: .bottom) { overlayElsewhere in
                fabLayer(hidden: isPresented || overlayElsewhere)
            }
            // The hub's own menu sits above the button; presenting it flips
            // `isPresented`, which hides the button through `fabLayer`.
            .imActionsOverlay(isPresented: $isPresented) { menu() }
    }

    @ViewBuilder private func fabLayer(hidden: Bool) -> some View {
        ZStack {
            if !hidden {
                IMFloatingActionButton(
                    offset: $offset,
                    alignment: alignment,
                    accessibilityLabel: accessibilityLabel
                ) {
                    isPresented = true
                }
                .padding(.bottom, bottomInset)
                .transition(.opacity)
            }
        }
        // Fade out while an overlay is up — instant under Reduce Motion.
        .animation(tokens.motion.resolvedOrNil(tokens.motion.overlayFade, reduceMotion: reduceMotion), value: hidden)
    }
}

// MARK: - Previews

struct FloatingActionButtonPreviewContent: View {
    @Binding var offset: CGSize

    var body: some View {
        ZStack(alignment: .bottom) {
            IMTheme.Surface.page
                .ignoresSafeArea()

            VStack(spacing: IMTheme.Spacing.lg) {
                Text("Page content")
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            IMFloatingActionButton(
                offset: $offset,
                accessibilityLabel: "Add item"
            ) {}
        }
    }
}

#Preview("FloatingActionButton") {
    @Previewable @State var offset: CGSize = .zero
    FloatingActionButtonPreviewContent(offset: $offset)
}

#Preview("FloatingActionButton · Dark") {
    @Previewable @State var offset: CGSize = .zero
    FloatingActionButtonPreviewContent(offset: $offset)
        .preferredColorScheme(.dark)
}
