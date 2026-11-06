import SwiftUI
import iOSMtrls

/// The scaffold every component page uses, top to bottom:
///
/// 1. navigation title (the component name) and the one-line summary
/// 2. **Preview** — the component in its simplest setup, live
/// 3. **Loaded** — one fuller composition that shows most of what the
///    component does at a glance
///
/// The two demos carry no headers or titles: the widgets speak for
/// themselves. A page conveys the component's main ideas, not its API; the
/// library's DocC documentation is the API reference. Every
/// slot builder runs once, in `init`. The page holds no state; demo views
/// own theirs.
///
/// Every demo sits inline: nothing on a page is a button that opens a demo
/// screen. Screen-level overlays (banner, toast, sheet, …) open from the
/// demo's own button through `CatalogOverlay`, which hosts the real modifier
/// over the whole screen.
///
/// A page whose Preview would only repeat its Loaded demo shows the Loaded
/// demo alone (`init(_:loadedLayout:loaded:)`).
///
/// `previewLayout` and `loadedLayout` set where each demo sits
/// (`StageLayout`); most pages keep the floating default. A component that
/// lives either flat or in a card previews flat, edge to edge
/// (`previewLayout: .fullBleed`), and shows the card placement in its Loaded
/// composition.
struct ComponentPage<Preview: View, Loaded: View>: View {
    let entry: ComponentEntry
    let preview: Preview?
    let loaded: Stage<Loaded>

    init<Content: View>(
        _ entry: ComponentEntry,
        previewLayout: StageLayout = .floating,
        loadedLayout: StageLayout = .floating,
        @ViewBuilder preview: () -> Content,
        @ViewBuilder loaded: () -> Loaded
    ) where Preview == Stage<Content> {
        self.init(
            entry,
            preview: Stage(previewLayout, content: preview),
            loaded: Stage(loadedLayout, content: loaded)
        )
    }

    /// A page with the Loaded demo only.
    init(
        _ entry: ComponentEntry,
        loadedLayout: StageLayout = .floating,
        @ViewBuilder loaded: () -> Loaded
    ) where Preview == EmptyView {
        self.init(entry, preview: nil, loaded: Stage(loadedLayout, content: loaded))
    }

    fileprivate init(
        _ entry: ComponentEntry,
        preview: Preview?,
        loaded: Stage<Loaded>
    ) {
        self.entry = entry
        self.preview = preview
        self.loaded = loaded
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xxl) {
                    header

                    if let preview {
                        PageSection("Preview") { preview }
                    }

                    PageSection("Loaded") { loaded }
                }
                .padding(.top, IMTheme.Spacing.sm)
                .padding(.bottom, IMTheme.Spacing.xxl)
                // Readable measure on iPad; full width on iPhone.
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            // Whether the page scrolls: content taller than the container,
            // which already excludes the bars and large title (they're its
            // insets), read once the container has a height. The first yes
            // is final, height included: the room it adds feeds back into
            // the geometry (the container reports a different height under
            // it), and re-measuring from that would flip the room on and off
            // forever.
            .onScrollGeometryChange(for: ScrollFit.self) { geometry in
                ScrollFit(
                    overflows: geometry.contentSize.height > geometry.containerSize.height + 0.5,
                    height: geometry.containerSize.height
                )
            } action: { _, fit in
                if !scrollFit.overflows, fit.height > 0 { scrollFit = fit }
            }
            .contentMargins(.bottom, scrollRoom, for: .scrollContent)
            .task {
                guard let target = LaunchOptions.scrollTarget else { return }
                try? await Task.sleep(for: .milliseconds(400))
                proxy.scrollTo(target, anchor: .top)
            }
        }
        .background(IMTheme.Surface.page.ignoresSafeArea())
        .navigationTitle(entry.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                InspectionMenu()
            }
        }
    }

    @State private var scrollFit = ScrollFit(overflows: false, height: 0)

    /// Room under a page that scrolls, while `-catalogScrollTo` drives it, so
    /// the target section can reach the top instead of stopping wherever the
    /// page ends, with the section above cut under the bar. A page that
    /// doesn't scroll at launch gets none, so it still doesn't.
    private var scrollRoom: CGFloat {
        LaunchOptions.scrollTarget != nil && scrollFit.overflows ? scrollFit.height : 0
    }

    private var header: some View {
        Text(entry.summary)
            .font(.title3)
            .foregroundStyle(IMTheme.Text.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

/// Whether a component page's content scrolls, and the scroll view's height.
private struct ScrollFit: Equatable {
    let overflows: Bool
    let height: CGFloat
}
