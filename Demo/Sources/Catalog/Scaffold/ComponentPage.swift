import SwiftUI
import iOSMtrls

/// The scaffold every component page uses, top to bottom:
///
/// 1. navigation title (the component name) and the one-line summary
/// 2. **Preview** — the default setup, live, on a stage
/// 3. **Playground** — optional live configurator (`Playground`)
/// 4. **Examples** — `ExampleGroup`s ("Variants", "Sizes", "States", …) of
///    `Example`s and `ExamplePair`s, each with its exact code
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
/// `previewLayout` sets where the Preview sits (`StageLayout`); most pages
/// keep the floating default. A component that lives either flat or in a
/// card previews both: pass a second `card:` closure and the Preview becomes
/// a `StagePair` — the first closure edge to edge as "Flat", the `card:` one
/// floating within the gutters as "Card".
struct ComponentPage<Preview: View, PlaygroundContent: View, Examples: View>: View {
    let entry: ComponentEntry
    let parameters: [ComponentParameter]
    let accessibility: [AccessibilityNote]
    /// The Preview section's content: a `Stage`, or a `StagePair`.
    let preview: Preview
    let playground: PlaygroundContent?
    let examples: Examples
    let related: RelatedLinks

    init<Content: View>(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        previewLayout: StageLayout = .floating,
        @ViewBuilder preview: () -> Content,
        @ViewBuilder playground: () -> PlaygroundContent,
        @ViewBuilder examples: () -> Examples
    ) where Preview == Stage<Content> {
        self.init(
            entry,
            parameters: parameters,
            accessibility: accessibility,
            preview: Stage(previewLayout, content: preview),
            playground: playground(),
            examples: examples()
        )
    }

    /// A page whose Preview shows the flat + card pair.
    init<Flat: View, Card: View>(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        @ViewBuilder preview flat: () -> Flat,
        @ViewBuilder card: () -> Card,
        @ViewBuilder playground: () -> PlaygroundContent,
        @ViewBuilder examples: () -> Examples
    ) where Preview == StagePair<Flat, Card> {
        self.init(
            entry,
            parameters: parameters,
            accessibility: accessibility,
            preview: StagePair(flat: flat(), card: card()),
            playground: playground(),
            examples: examples()
        )
    }

    fileprivate init(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        preview: Preview,
        playground: PlaygroundContent?,
        examples: Examples
    ) {
        self.entry = entry
        self.parameters = parameters
        self.accessibility = accessibility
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

                    PageSection("Preview") { preview }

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
    init<Content: View>(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        previewLayout: StageLayout = .floating,
        @ViewBuilder preview: () -> Content,
        @ViewBuilder examples: () -> Examples
    ) where Preview == Stage<Content> {
        self.init(
            entry,
            parameters: parameters,
            accessibility: accessibility,
            preview: Stage(previewLayout, content: preview),
            playground: nil,
            examples: examples()
        )
    }

    /// A page without a Playground whose Preview shows the flat + card pair.
    init<Flat: View, Card: View>(
        _ entry: ComponentEntry,
        parameters: [ComponentParameter],
        accessibility: [AccessibilityNote],
        @ViewBuilder preview flat: () -> Flat,
        @ViewBuilder card: () -> Card,
        @ViewBuilder examples: () -> Examples
    ) where Preview == StagePair<Flat, Card> {
        self.init(
            entry,
            parameters: parameters,
            accessibility: accessibility,
            preview: StagePair(flat: flat(), card: card()),
            playground: nil,
            examples: examples()
        )
    }
}
