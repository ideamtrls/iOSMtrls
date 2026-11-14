import SwiftUI

// How an overlay whose surface holds the caller's content leaves: in the tree,
// never as a removed view under a transition. SwiftUI lays a removed view out
// again on its async render thread while the transition runs; a main-actor
// closure in the content (a `ForEach`'s rows) whose state changed as the
// overlay closed then runs off the main thread and traps under Swift 6. A
// surface still in the tree is laid out on the main thread like any view, so
// it leaves with its content intact and live, whatever the content reads.
//
// The presenter holds an `IMPresence` in `@State`, draws its surface while
// `isPresented || presence.isInTree`, animates the surface on
// `presence.isShown` (an opacity, an offset), marks it `.imLeaving(_:)`, and
// hands every change of `isPresented` to `update(isPresented:animation:onGone:)`
// from `onChange(of:initial: true)`. `.imSpotlight`, `.imActionsOverlay` and
// `.imSheet` present this way; overlays whose cards draw only their item's
// values (alert, banner, toast, loading) keep their transitions.

/// Whether an overlay's surface is in the tree and shown. The presenter
/// animates the surface on `isShown` and takes it out of the tree once it has
/// animated out.
@MainActor @Observable
final class IMPresence {
    /// Whether the surface is drawn: from the presentation until it has left.
    private(set) var isInTree = false
    /// Whether the surface is shown; it animates in and out on this.
    private(set) var isShown = false
    /// Whether a leave is running, so its end can take the surface out.
    @ObservationIgnored private var isLeaving = false

    /// Follows the presentation: shows the surface on `animation`, or hides
    /// it on `animation` and, once that ends, takes it out of the tree and
    /// calls `onGone` — unless it was presented again meanwhile.
    func update(isPresented: Bool, animation: Animation, onGone: @escaping () -> Void = {}) {
        if isPresented {
            isInTree = true
            isLeaving = false
            withAnimation(animation) { isShown = true }
        } else if isInTree {
            isLeaving = true
            withAnimation(animation) {
                isShown = false
            } completion: { [self] in
                guard isLeaving else { return }
                isLeaving = false
                isInTree = false
                onGone()
            }
        }
    }
}

/// The item a presenter's surface last drew, which outlives the presenter's
/// `item` binding while the surface leaves, so it leaves with its content
/// intact. A reference, so the presenter can note it while it draws without
/// invalidating itself.
@MainActor
final class IMDrawnItem<Item> {
    var item: Item?

    func note(_ item: Item) {
        self.item = item
    }
}

extension View {
    /// An `IMPresence` surface: while `isLeaving` it takes no touches and is
    /// out of VoiceOver, and it enters and leaves the tree with no transition
    /// of its own, since it animates in and out on `isShown` in the tree.
    func imLeaving(_ isLeaving: Bool) -> some View {
        allowsHitTesting(!isLeaving)
            .accessibilityHidden(isLeaving)
            .transition(.identity)
    }
}
