import SwiftUI
import iOSMtrls

/// The scaffold every component page uses, top to bottom:
///
/// 1. navigation title (the component name) and the one-line summary
/// 2. **Preview** — the default setup, live, on a stage
/// 3. **Playground** — optional live configurator (`Playground`)
/// 4. **Examples** — `ExampleGroup`s ("Variants", "Sizes", "States", …) of
///    `Example`s, each with its exact code
/// 5. **Parameters** — `ComponentParameter` rows
/// 6. **Accessibility** — `AccessibilityNote`s
/// 7. **Related** — links built from `entry.related`
///
/// Every slot builder runs once, in `init`. The page holds no state; examples
/// and the playground own theirs.
///
/// Screen-level overlays (banner, toast, sheet, …) demo through
/// `OverlayDemoLauncher`: the example's code region is a small screen whose
/// root carries the real modifier, presented full-screen.
///
/// `previewLayout` sets how the Preview stage lays out its content
/// (`StageLayout`); most pages keep the padded default.
struct ComponentPage<Preview: View, PlaygroundContent: View, Examples: View>: View {
    let entry: ComponentEntry
    let parameters: [ComponentParameter]
    let accessibility: [AccessibilityNote]
    let previewLayout: StageLayout
    let preview: Preview
    let playground: PlaygroundContent?
    let examples: Examples
    let related: RelatedLinks

    init(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        previewLayout: StageLayout = .padded,
        @ViewBuilder preview: () -> Preview,
        @ViewBuilder playground: () -> PlaygroundContent,
        @ViewBuilder examples: () -> Examples
    ) {
        self.init(
            entry,
            parameters: parameters,
            accessibility: accessibility,
            previewLayout: previewLayout,
            preview: preview(),
            playground: playground(),
            examples: examples()
        )
    }

    private init(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        previewLayout: StageLayout,
        preview: Preview,
        playground: PlaygroundContent?,
        examples: Examples
    ) {
        self.entry = entry
        self.parameters = parameters
        self.accessibility = accessibility
        self.previewLayout = previewLayout
        self.preview = preview
        self.playground = playground
        self.examples = examples
        self.related = RelatedLinks(ids: entry.related)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xxl) {
                    header

                    PageSection("Preview") {
                        Stage(previewLayout) { preview }
                    }

                    if let playground {
                        PageSection("Playground") { playground }
                    }

                    // One block so `-catalogScrollTo examples` has a target;
                    // the groups keep the page's section rhythm.
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.xxl) {
                        examples
                    }
                    .id("examples")

                    if !parameters.isEmpty {
                        PageSection("Parameters") {
                            ParameterTable(parameters: parameters)
                        }
                    }

                    if !accessibility.isEmpty {
                        PageSection("Accessibility") {
                            AccessibilityNotes(notes: accessibility)
                        }
                    }

                    if !related.entries.isEmpty {
                        PageSection("Related") { related }
                    }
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
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text(entry.summary)
                .font(.title3)
                .foregroundStyle(IMTheme.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Label(entry.category.title, systemImage: entry.category.systemImage)
                .font(.footnote.weight(.medium))
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }
}

extension ComponentPage where PlaygroundContent == Never {
    /// A page without a Playground — for components with no real options.
    init(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        previewLayout: StageLayout = .padded,
        @ViewBuilder preview: () -> Preview,
        @ViewBuilder examples: () -> Examples
    ) {
        self.init(
            entry,
            parameters: parameters,
            accessibility: accessibility,
            previewLayout: previewLayout,
            preview: preview(),
            playground: nil,
            examples: examples()
        )
    }
}
