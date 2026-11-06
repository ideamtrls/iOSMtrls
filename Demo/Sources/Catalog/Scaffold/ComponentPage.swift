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
/// Screen-level overlays (banner, toast, sheet, …) demo through
/// `OverlayDemoLauncher`: the demo is a small screen whose root carries the
/// real modifier, presented full-screen.
///
/// `previewLayout` and `loadedLayout` set where each demo sits
/// (`StageLayout`); most pages keep the floating default. A component that
/// lives either flat or in a card previews flat, edge to edge
/// (`previewLayout: .fullBleed`), and shows the card placement in its Loaded
/// composition.
struct ComponentPage<Preview: View, Loaded: View>: View {
    let entry: ComponentEntry
    let preview: Preview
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

    fileprivate init(
        _ entry: ComponentEntry,
        preview: Preview,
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

                    PageSection("Preview") { preview }

                    PageSection("Loaded") { loaded }
                }
                .padding(.top, IMTheme.Spacing.sm)
                .padding(.bottom, IMTheme.Spacing.xxl)
                // Readable measure on iPad; full width on iPhone.
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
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

    private var header: some View {
        Text(entry.summary)
            .font(.title3)
            .foregroundStyle(IMTheme.Text.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, IMTheme.Spacing.lg)
    }
}
