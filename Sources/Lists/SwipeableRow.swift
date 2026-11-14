import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// One trailing-swipe action: a titled, SF-Symbol'd button that reveals when a
/// row is dragged left. `role` sets the semantic treatment — `.destructive`
/// fills red so Delete reads as the dangerous anchor — while `tint` overrides
/// the fill for anything else (Archive, Flag, …). Order the array in visual
/// order: the first action sits closest to the row, the last against the
/// trailing edge — the reverse of `.swipeActions(edge: .trailing)`, whose
/// first button takes the edge.
public struct IMSwipeAction: Sendable {
    /// The intent behind an action, which drives its default fill and reads
    /// through to assistive tech.
    public enum Role: Sendable, Hashable {
        /// A normal action — fills with `tint`, or a neutral gray when none is
        /// given.
        case normal
        /// A destructive action (delete, remove) — fills with the theme's
        /// destructive tint by default so it reads as dangerous.
        case destructive
    }

    /// Short verb shown under the glyph ("Delete", "Archive").
    public let title: String
    /// SF Symbol rendered above the title.
    public let systemImage: String
    /// Semantic role — see `Role`.
    public let role: Role
    /// Explicit fill color. Overrides the role's default when non-nil.
    public let tint: Color?
    /// Fired when the button is tapped; the row closes itself around the call.
    /// Main-actor isolated — it only ever runs from the row's action button, so
    /// callers can touch their view state directly (matching `IMAlert.Action`).
    public let action: @MainActor () -> Void

    /// `title` leads (the primary label), then the glyph, then configuration —
    /// `role` before the optional `tint` — with the action closure last.
    public init(
        _ title: String,
        systemImage: String,
        role: Role = .normal,
        tint: Color? = nil,
        action: @MainActor @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.tint = tint
        self.action = action
    }
}

extension IMSwipeAction {
    /// The action's fill — `tint` when set, otherwise the theme's destructive
    /// tint for a destructive action and a neutral gray for the rest.
    /// `IMSwipeableRow`'s tray (which `IMReorderableRowList` uses too) is the
    /// one place actions draw.
    func fill(in tokens: IMTokens) -> Color {
        if let tint { return tint }
        switch role {
        case .destructive: return tokens.semantic.destructive
        case .normal:
            #if canImport(UIKit)
            return Color(uiColor: .systemGray2)
            #else
            return Color.gray
            #endif
        }
    }
}

/// Wraps arbitrary row content with iOS-style trailing swipe actions. Drag the
/// row left to reveal a tray of `IMSwipeAction` buttons behind the trailing
/// edge; release past the halfway point (or flick) to snap it open, otherwise
/// it springs shut. Tapping an action fires its closure and closes the row; a
/// tap anywhere on an open row, or a swipe back to the right, closes it too.
///
/// This is the swipe affordance the flat list primitives lack on their own:
/// `IMListRow` and friends stack in a plain `VStack(spacing: 0)` rather than a
/// SwiftUI `List`, so the system's `.swipeActions` never reaches them. Wrap
/// each row to get the same gesture without a `List`:
///
/// ```swift
/// VStack(spacing: 0) {
///     ForEach(items) { item in
///         IMSwipeableRow(actions: [
///             IMSwipeAction("Archive", systemImage: "archivebox", tint: .indigo) {
///                 archive(item)
///             },
///             IMSwipeAction("Delete", systemImage: "trash", role: .destructive) {
///                 delete(item)
///             },
///         ]) {
///             IMListRow(title: item.title, subtitle: item.subtitle)
///         }
///     }
/// }
/// ```
///
/// VoiceOver can't swipe, so the row offers its actions as custom actions,
/// in array order. A row held with `.imHoldable(_:)` offers them after the
/// hold's tiles, as one list.
///
/// The primitive owns the drag, the rubber-band overdrag, and the snap
/// animation because choreographing them is its whole job — it hands back only
/// the per-action closures and lets the caller decide what a swipe means.
public struct IMSwipeableRow<Content: View>: View {
    // MARK: - Tuning
    //
    // Bespoke gesture geometry, deliberately not tokenized (see `IMCardStack`):
    // the tray width, commit threshold, and overdrag resistance are tuned as
    // one piece and shouldn't drift under theme overrides.

    /// Width of a single action button. Wide enough for a short verb under a
    /// glyph, narrow enough that two or three fit without dominating the row.
    private static var actionWidth: CGFloat { 74 }

    /// Fraction of the fully-open width the (velocity-predicted) release must
    /// pass to commit open; short of it, the row springs shut.
    private static var commitFraction: CGFloat { 0.5 }

    /// How much of an overdrag past the open/closed rest points carries
    /// through — the rest is absorbed, so pulling further meets rising
    /// resistance instead of sliding 1:1.
    private static var overdragResistance: CGFloat { 0.3 }

    private let actions: [IMSwipeAction]
    /// The reorderable list's Move Up and Move Down, which VoiceOver offers
    /// ahead of the swipe actions.
    private let moves: [IMRowAction]
    private let externalIsOpen: Binding<Bool>?
    private let content: Content

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Radius of the enclosing `.imCard()`, `nil` outside one.
    @Environment(\.imCardCornerRadius) private var cardCornerRadius
    @Environment(\.layoutDirection) private var layoutDirection

    /// Live drag delta while a finger is down; folded into `displayedOffset`
    /// on top of the committed rest position. Tracks 1:1 (Reduce Motion exempt,
    /// per Apple's direct-manipulation guidance).
    @State private var dragTranslation: CGFloat = 0
    /// Fallback open-state when no external `isOpen` binding is supplied.
    @State private var internalIsOpen = false
    /// Set on the first drag or open and never reset — a row that is never
    /// swiped never builds its tray, and one that has been keeps it mounted
    /// so the close animation never races an unmount.
    @State private var hasRevealedTray = false
    /// The tray's clip corners, measured against the enclosing card — see
    /// `swipeTrayCorners(of:cardRadius:layoutDirection:)`.
    @State private var trayCorners = RectangleCornerRadii()

    /// Whether the tray is snapped open. Reads/writes the caller's `isOpen`
    /// binding when one was supplied, otherwise the internal `@State` — so a
    /// parent can observe or force-close the row (e.g. on navigation) without
    /// changing any existing call site.
    private var isOpen: Bool {
        get { (externalIsOpen ?? $internalIsOpen).wrappedValue }
        nonmutating set { (externalIsOpen ?? $internalIsOpen).wrappedValue = newValue }
    }

    /// `actions` are laid trailing-to-leading in array order (first closest to
    /// the row); the optional `isOpen` binding lets a parent coordinate the
    /// tray (mirrors `IMReorderableRowList`'s optional `editMode:`); `content`
    /// is the row itself, the trailing `@ViewBuilder` slot.
    public init(
        actions: [IMSwipeAction],
        isOpen: Binding<Bool>? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.init(moves: [], actions: actions, isOpen: isOpen, content: content)
    }

    /// A row that also reorders: `moves` are its VoiceOver moves, offered
    /// between a hold's tiles and the swipe actions.
    init(
        moves: [IMRowAction],
        actions: [IMSwipeAction],
        isOpen: Binding<Bool>? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.actions = actions
        self.moves = moves
        self.externalIsOpen = isOpen
        self.content = content()
    }

    public var body: some View {
        content
            // While open, a clear catcher over the shifted row swallows its
            // own taps and closes instead — so the gesture never leaks
            // through to whatever the row would otherwise do on tap. Attached
            // before `.offset` so it travels with the row: `.offset` moves
            // drawing, not the layout frame, so a catcher added after it would
            // still cover the revealed tray and swallow every action tap.
            .overlay {
                if isOpen {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { close() }
                }
            }
            .offset(x: displayedOffset)
            // VoiceOver can't perform the swipe, so surface each action as a
            // custom action on the row — routed through the same `trigger`
            // path a tap takes, so the row still closes around the call —
            // after the moves, and after a hold's tiles inside the row.
            .imRowActions(moves + actions.map { swipe in
                IMRowAction(swipe.title) { trigger(swipe) }
            })
            // The tray sits behind the row as a background so it takes
            // exactly the row's height — it never stretches the row in a
            // height-limited container. Mounted from the first reveal
            // (`isOpen` covers an external open in the same transaction);
            // `.identity` keeps an animated open from fading it in.
            .background(alignment: .trailing) {
                if hasRevealedTray || isOpen {
                    actionTray
                        // Follow the enclosing card's corners: a tray at the
                        // top or bottom of a card rounds its outer corners to
                        // match, every other corner stays square, and outside
                        // a card the tray is a plain rectangle.
                        .clipShape(UnevenRoundedRectangle(cornerRadii: trayCorners, style: .continuous))
                        .onGeometryChange(for: RectangleCornerRadii.self) { [cardCornerRadius, layoutDirection] proxy in
                            swipeTrayCorners(of: proxy, cardRadius: cardCornerRadius, layoutDirection: layoutDirection)
                        } action: { corners in
                            trayCorners = corners
                        }
                        // Draw only the strip the shifted row has uncovered.
                        // A row inside a card paints no fill of its own (the
                        // `imSurfaceStyle` nesting contract), so an unmasked
                        // tray would show through it at rest and mid-drag.
                        // The mask width derives from the same offset as the
                        // row, so both move in one transaction.
                        .mask(alignment: .trailing) {
                            Rectangle().frame(width: max(0, -displayedOffset))
                        }
                        // Taps reach the tray only while it is open, never
                        // through a resting row.
                        .allowsHitTesting(isOpen)
                        // Hide the tray from VoiceOver while closed so a
                        // resting row doesn't announce phantom
                        // "Delete"/"Archive" buttons.
                        .accessibilityHidden(!isOpen)
                        .transition(.identity)
                }
            }
            .clipped()
            .onChange(of: isOpen, initial: true) { _, open in
                if open, !hasRevealedTray { hasRevealedTray = true }
            }
            .modifier(SwipeGestureModifier(enabled: !actions.isEmpty, gesture: dragGesture))
    }

    // MARK: - Tray

    private var actionTray: some View {
        HStack(spacing: 0) {
            ForEach(actions.indices, id: \.self) { index in
                actionButton(actions[index])
            }
        }
    }

    private func actionButton(_ action: IMSwipeAction) -> some View {
        Button {
            trigger(action)
        } label: {
            VStack(spacing: tokens.spacing.xs) {
                Image(systemName: action.systemImage)
                    .font(.body)
                Text(action.title)
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.white)
            .frame(width: Self.actionWidth)
            .frame(maxHeight: .infinity)
            .background(action.fill(in: tokens))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(action.title)
    }

    // MARK: - Geometry

    private var openWidth: CGFloat {
        CGFloat(actions.count) * Self.actionWidth
    }

    /// Rest position of the row: shifted left by the full tray width when open,
    /// flush when closed.
    private var committedOffset: CGFloat {
        isOpen ? -openWidth : 0
    }

    /// The row's current x-offset — committed rest plus the live drag, with
    /// overdrag past either rest point rubber-banded.
    private var displayedOffset: CGFloat {
        rubberBanded(committedOffset + dragTranslation)
    }

    /// Clamps travel to `[-openWidth, 0]` with resistance: pulling past a rest
    /// point still moves, but only `overdragResistance` of the excess, so the
    /// row pushes back the harder it's dragged.
    private func rubberBanded(_ x: CGFloat) -> CGFloat {
        if x > 0 {
            return x * Self.overdragResistance
        }
        if x < -openWidth {
            let overshoot = -openWidth - x
            return -openWidth - overshoot * Self.overdragResistance
        }
        return x
    }

    // MARK: - Gesture

    /// Horizontal-only, so a vertical swipe that starts on the row still
    /// scrolls an enclosing `ScrollView`.
    private var dragGesture: IMHorizontalPanGesture {
        IMHorizontalPanGesture { translation in
            if !hasRevealedTray { hasRevealedTray = true }
            dragTranslation = translation.width
        } onEnded: { _, predictedEndTranslation in
            // Velocity-aware: a quick flick commits even on a short drag.
            let predicted = committedOffset + predictedEndTranslation.width
            let shouldOpen = predicted <= -openWidth * Self.commitFraction
            withAnimation(snapAnimation) {
                isOpen = shouldOpen
                dragTranslation = 0
            }
        }
    }

    private var snapAnimation: Animation {
        tokens.motion.resolved(tokens.motion.snapSpring, reduceMotion: reduceMotion)
    }

    private func close() {
        withAnimation(snapAnimation) {
            isOpen = false
            dragTranslation = 0
        }
    }

    private func trigger(_ action: IMSwipeAction) {
        close()
        action.action()
    }
}

// MARK: - Card corners

/// Clip radii that make the tray concentric with the enclosing card: each
/// corner gets the card's radius less that corner's inset from the card's
/// matching corner, so a corner sitting on a card corner matches it and
/// one set into the card (a middle row, the tray's leading edge) is
/// square. Square all round outside a card.
///
/// The measured frames are physical (left/right) while the clip shape's
/// corners are leading/trailing, so right-to-left swaps the sides.
private func swipeTrayCorners(
    of proxy: GeometryProxy,
    cardRadius: CGFloat?,
    layoutDirection: LayoutDirection
) -> RectangleCornerRadii {
    guard let cardRadius, let card = proxy.bounds(of: .imCard) else {
        return RectangleCornerRadii()
    }
    let tray = CGRect(origin: .zero, size: proxy.size)
    func radius(inset dx: CGFloat, _ dy: CGFloat) -> CGFloat {
        max(0, cardRadius - max(dx, dy))
    }
    let left = tray.minX - card.minX
    let right = card.maxX - tray.maxX
    let top = tray.minY - card.minY
    let bottom = card.maxY - tray.maxY
    let (leading, trailing) = layoutDirection == .rightToLeft ? (right, left) : (left, right)
    return RectangleCornerRadii(
        topLeading: radius(inset: leading, top),
        bottomLeading: radius(inset: leading, bottom),
        bottomTrailing: radius(inset: trailing, bottom),
        topTrailing: radius(inset: trailing, top)
    )
}

/// Attaches the swipe drag gesture only when there are actions to reveal, so an
/// empty action set leaves the row inert and lets a parent scroll unimpeded.
private struct SwipeGestureModifier: ViewModifier {
    let enabled: Bool
    let gesture: IMHorizontalPanGesture

    func body(content: Content) -> some View {
        if enabled {
            content.gesture(gesture)
        } else {
            content
        }
    }
}

// MARK: - Previews

struct SwipeableRowPreviewContent: View {
    private struct Item: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
        let systemImage: String
        let tint: Color
    }

    @State private var items: [Item] = [
        .init(id: 1, title: "Weekly digest",   subtitle: "3 new highlights",     systemImage: "envelope.fill",  tint: .accentColor),
        .init(id: 2, title: "Build succeeded",  subtitle: "iOSMtrls · 2m ago",    systemImage: "hammer.fill",    tint: .green),
        .init(id: 3, title: "Grace commented",  subtitle: "On “Cache policies”",  systemImage: "bubble.left.fill", tint: .indigo),
        .init(id: 4, title: "Storage almost full", subtitle: "1.2 GB remaining",  systemImage: "internaldrive.fill", tint: .orange),
    ]
    @State private var lastAction = "Swipe a row left to reveal actions."

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            Text(lastAction)
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
                .padding(.horizontal, IMTheme.Spacing.lg)

            VStack(spacing: 0) {
                ForEach(items) { item in
                    IMSwipeableRow(actions: [
                        IMSwipeAction("Archive", systemImage: "archivebox.fill", tint: .indigo) {
                            lastAction = "Archived “\(item.title)”"
                        },
                        IMSwipeAction("Delete", systemImage: "trash.fill", role: .destructive) {
                            lastAction = "Deleted “\(item.title)”"
                        },
                    ]) {
                        IMListRow(
                            title: item.title,
                            subtitle: item.subtitle,
                            leading: { Image(systemName: item.systemImage).foregroundStyle(item.tint) }
                        )
                    }
                    if item.id != items.last?.id {
                        IMDivider()
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.vertical, IMTheme.Spacing.lg)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMSwipeableRow") {
    SwipeableRowPreviewContent()
}

#Preview("IMSwipeableRow · Dark") {
    SwipeableRowPreviewContent()
        .preferredColorScheme(.dark)
}
