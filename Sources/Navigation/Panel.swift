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
                IMToolbarButton(
                    systemImage: "chevron.left",
                    accessibilityLabel: "Back",
                    action: onBack
                )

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
            // Hide the native bar; the title bar below is the only chrome.
            .toolbar(.hidden, for: .navigationBar)
            // The chrome paints NO background of its own — the title bar is
            // transparent, so the app's backdrop (a scene gradient, a pastel
            // substrate, the plain page surface) runs uninterrupted behind the
            // title and up behind the status bar. The destination supplies
            // whatever fill it wants.
            //
            // The bar is hosted in a top `safeAreaBar` with a soft top scroll
            // edge (the technique `.imSheet(title:)` uses): the destination's
            // scroll view still starts below the bar, and its content blurs and
            // fades under the bar and the status bar together.
            .scrollEdgeEffectStyle(.soft, for: .top)
            .safeAreaBar(edge: .top, spacing: 0) {
                IMPanelTitleBar(title: title, onBack: { dismiss() }) { trailing }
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
    /// **no** transition or animation code. The title bar is the only iOSMtrls
    /// chrome the panel supplies.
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
    /// `isPresented` destination reading external state can (the old bug class).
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
