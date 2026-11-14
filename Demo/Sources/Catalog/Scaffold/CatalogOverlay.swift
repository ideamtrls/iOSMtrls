import SwiftUI
import iOSMtrls

/// How the catalog demos a screen-level overlay (`.imBanner`, `.imToast`,
/// `.imLoadingOverlay`, `.imSheet`, `.imAlert`, `.imActionsOverlay`,
/// `.imSpotlight`) from a demo that sits inline on its page.
///
/// Those overlays cover the screen only on a scene-root view, and a page's
/// demos sit inside a scrolling page under the catalog's navigation bar. So
/// the demo's own button (or hold) asks a `CatalogOverlay` to show; the page
/// is covered with a clear full-screen cover whose root carries the real
/// modifier, and the overlay comes in over the whole screen — the page, its
/// bar and all — the way it would over an app's scene. Once the overlay has
/// gone, the cover goes with it. There is no launcher screen and no Close
/// button: the page is the demo.
///
/// ```swift
/// private struct ShowBanner: View {
///     @State private var overlay = CatalogOverlay()
///     @State private var banner: IMBanner.Item?
///
///     var body: some View {
///         Button("Show Banner") {
///             overlay.show { banner = IMBanner.Item(title: "Changes Saved", style: .success) }
///         }
///         .buttonStyle(.imPrimary)
///         .catalogOverlay(overlay, isActive: banner != nil) {
///             Color.clear.imBanner(item: $banner)
///         }
///     }
/// }
/// ```
///
/// `-catalogPresent preview` (or `loaded`) is no longer how a screenshot
/// opens an overlay: the capture taps the demo's own button.
@MainActor @Observable
final class CatalogOverlay {
    /// The clear cover is up.
    fileprivate(set) var isCovering = false
    /// Whether the overlay's state is set, as the host last saw it.
    fileprivate var isActive = false
    /// The state change that brings the overlay in, run once the cover is up
    /// so the overlay animates in rather than appearing with the cover.
    fileprivate var pending: (() -> Void)?

    /// Covers the screen, then runs `show` — which sets the overlay's state —
    /// once the cover is up.
    func show(_ show: @escaping () -> Void) {
        pending = show
        imInstantSwitch { isCovering = true }
    }

    /// A spotlight's item as the holds in a demo set it: setting it covers
    /// the screen and then sets `item`, and reading it is always `nil`. Bind
    /// it to an `.imSpotlight` around the demo with the same tiles as the
    /// one in the cover: it never draws, and it hands the demo's
    /// `.imHoldable(_:)` items the hold and their VoiceOver tiles.
    func routing<Item>(_ item: Binding<Item?>) -> Binding<Item?> {
        Binding(
            get: { nil },
            set: { held in
                guard let held else { return }
                self.show { item.wrappedValue = held }
            }
        )
    }

    /// Takes the cover down after the overlay's exit has played, unless the
    /// overlay came back in the meantime.
    fileprivate func closeAfterExit() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            guard !isActive, isCovering else { return }
            imInstantSwitch { isCovering = false }
        }
    }

    /// Takes the cover down straight away (a screenshot, a cancelled hold).
    fileprivate func dismissCover() {
        pending = nil
        imInstantSwitch { isCovering = false }
    }

    fileprivate func setCovering(_ covering: Bool) {
        if covering { isCovering = true } else { dismissCover() }
    }
}

extension View {
    /// Hosts `screen` — a clear view whose root carries the real overlay
    /// modifier — over the whole screen while `overlay` covers it.
    /// `isActive` is whether the overlay's state is set; when it turns
    /// false, the cover goes once the overlay's exit has played.
    func catalogOverlay<Screen: View>(
        _ overlay: CatalogOverlay,
        isActive: Bool,
        @ViewBuilder screen: @escaping () -> Screen
    ) -> some View {
        modifier(CatalogOverlayHost(overlay: overlay, isActive: isActive, screen: screen))
    }
}

private struct CatalogOverlayHost<Screen: View>: ViewModifier {
    let overlay: CatalogOverlay
    let isActive: Bool
    let screen: () -> Screen

    func body(content: Content) -> some View {
        content
            .onChange(of: isActive) { _, active in
                overlay.isActive = active
                if !active { overlay.closeAfterExit() }
            }
            .fullScreenCover(isPresented: Binding(
                get: { overlay.isCovering },
                set: { overlay.setCovering($0) }
            )) {
                screen()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .task {
                        // One frame after the cover is up, so the overlay's
                        // state changes on a mounted view and it animates in.
                        try? await Task.sleep(for: .milliseconds(30))
                        guard let pending = overlay.pending else { return }
                        overlay.pending = nil
                        pending()
                    }
                    .presentationBackground(.clear)
                    // A cover is a fresh presentation context; re-apply the
                    // inspection settings, as the Showcase cover does.
                    .catalogInspection()
            }
    }
}

extension View {
    /// Debug hook for screenshots: sets `isPresented` to `true` shortly after
    /// this view appears when `-catalogPresent` names its section (`preview`
    /// or `loaded`). At most one demo per launch.
    ///
    /// For catalog-owned demo views that show something inline (the FAB
    /// page's hub opens its menu).
    func catalogAutoPresent(_ isPresented: Binding<Bool>) -> some View {
        modifier(AutoPresentModifier(isPresented: isPresented))
    }
}

private struct AutoPresentModifier: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(\.catalogTarget) private var target

    func body(content: Content) -> some View {
        content.task {
            guard LaunchOptions.claimPresentation(for: target) else { return }
            // Let the push and any `-catalogScrollTo` jump settle first.
            try? await Task.sleep(for: .milliseconds(800))
            isPresented = true
        }
    }
}
