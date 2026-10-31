import SwiftUI
import iOSMtrls

/// A titled group of examples ("Variants", "Sizes", "States", …) — one
/// `IMSectionHeader` over its examples.
struct ExampleGroup<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        PageSection(title) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xl) {
                content
            }
        }
    }
}

/// One live example and the exact code that renders it.
///
/// The `title` is also the id of the example's code region in the same page
/// file — the lines between `// example: <title>` and `// end example`.
/// Usually the region sits inside the content closure itself:
///
/// ```swift
/// Example("Primary") {
///     // example: Primary
///     Button("Save", action: save)
///         .buttonStyle(.imPrimary)
///     // end example
/// }
/// ```
///
/// Stateful examples render a small example view instead, and the region
/// wraps that view's declaration. The code sits behind a "Code" disclosure
/// under the live content, collapsed by default.
///
/// `layout` decides where the live content sits (`StageLayout`): floating
/// on the page by default, `.fullBleed` for flat strips that run edge to
/// edge, `.wide` for an edge-to-edge component that floats its own
/// surfaces, `.fill` for content that is itself a small screen. The Code
/// disclosure follows the same presentation: a card under floating and
/// wide demos, a flat region attached under flat ones.
struct Example<Content: View>: View {
    let title: String
    let layout: StageLayout
    let code: String
    let content: Content

    init(
        _ title: String,
        layout: StageLayout = .floating,
        file: String = #filePath,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.layout = layout
        self.code = SourceRegions.code(title, in: file)
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(IMTheme.Text.primary)

            ExampleBody(layout: layout, code: code, target: title) { content }
        }
        .id(title.lowercased())
    }
}

/// One setup shown both ways an app places it, each half with its own code:
/// **Flat** — a strip on `Surface.primary` running edge to edge of the
/// screen (`.fullBleed`) — and **Card** — the same setup in a bare
/// `.imCard()`, floating within the page gutters.
///
/// Each half is an ordinary example region, and the content brings its own
/// container (`.background(IMTheme.Surface.primary)` or `.imCard()`), so the
/// shown code is exactly what runs. Region ids are `<title> / Flat` and
/// `<title> / Card`; an untitled pair (a page's one plain setup) uses `Flat`
/// and `Card`:
///
/// ```swift
/// ExamplePair("Labeled") {
///     FlatLabeledSlider()
/// } card: {
///     CardLabeledSlider()
/// }
/// …
/// // example: Labeled / Flat
/// private struct FlatLabeledSlider: View { … }
/// // end example
/// ```
struct ExamplePair<Flat: View, Card: View>: View {
    let title: String?
    let flatCode: String
    let cardCode: String
    let flat: Flat
    let card: Card

    init(
        _ title: String? = nil,
        file: String = #filePath,
        @ViewBuilder flat: () -> Flat,
        @ViewBuilder card: () -> Card
    ) {
        self.title = title
        self.flatCode = SourceRegions.code(PairSide.flat.regionID(title), in: file)
        self.cardCode = SourceRegions.code(PairSide.card.regionID(title), in: file)
        self.flat = flat()
        self.card = card()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            if let title {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
            }

            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                half(.flat, code: flatCode) { flat }
                half(.card, code: cardCode) { card }
            }
        }
        .id(title?.lowercased())
    }

    private func half(_ side: PairSide, code: String, @ViewBuilder content: () -> some View) -> some View {
        let id = side.regionID(title)
        return PairHalf(side) {
            ExampleBody(layout: side.layout, code: code, target: id, content: content)
        }
        .id(id.lowercased())
    }
}

/// The Preview's flat + card pair: the same two labelled placements as an
/// `ExamplePair`, without code. Pages get it from
/// `ComponentPage(…) { flat } card: { card } …`.
struct StagePair<Flat: View, Card: View>: View {
    let flat: Flat
    let card: Card

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            PairHalf(.flat) { Stage(PairSide.flat.layout) { flat } }
            PairHalf(.card) { Stage(PairSide.card.layout) { card } }
        }
    }
}

/// The two placements a pair shows, in order.
private enum PairSide: String {
    case flat = "Flat"
    case card = "Card"

    /// Flat strips run edge to edge; cards float within the gutters.
    var layout: StageLayout { self == .flat ? .fullBleed : .floating }

    /// `Labeled / Flat` for a titled pair, `Flat` for an untitled one.
    func regionID(_ title: String?) -> String {
        title.map { "\($0) / \(rawValue)" } ?? rawValue
    }
}

/// A pair half: its placement's name over its demo.
private struct PairHalf<Content: View>: View {
    let side: PairSide
    let content: Content

    init(_ side: PairSide, @ViewBuilder content: () -> Content) {
        self.side = side
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            Text(side.rawValue)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(IMTheme.Text.secondary)
            content
        }
    }
}

/// An example's live content, placed per `layout`, over its collapsed Code
/// disclosure. The disclosure follows the demo's presentation: under a
/// floating or wide demo it is a card of its own (`.imCard` disclosure
/// style) within the page gutters, `.md` below; under a flat region
/// (`.fullBleed`, `.fill`) it is a flat, full-bleed `Surface.primary`
/// region attached directly below the demo, a hairline between them — the
/// same disclosure style demoted with `.imSurfaceStyle(.flat)`, so it keeps
/// the package's reveal. `target` names the content for `-catalogPresent`.
private struct ExampleBody<Content: View>: View {
    let layout: StageLayout
    let code: String
    let target: String
    let content: Content

    @State private var showsCode = LaunchOptions.showsCode

    init(layout: StageLayout, code: String, target: String, @ViewBuilder content: () -> Content) {
        self.layout = layout
        self.code = code
        self.target = target
        self.content = content()
    }

    var body: some View {
        if layout.isFlatRegion {
            VStack(spacing: 0) {
                demo
                VStack(spacing: 0) {
                    IMDivider()
                    codeDisclosure
                        .imSurfaceStyle(.flat)
                }
                .background(IMTheme.Surface.primary)
                .staged(.fullBleed)
            }
        } else {
            VStack(spacing: IMTheme.Spacing.md) {
                demo
                codeDisclosure
            }
        }
    }

    private var demo: some View {
        content
            .staged(layout)
            .environment(\.catalogTarget, target)
    }

    private var codeDisclosure: some View {
        DisclosureGroup(isExpanded: $showsCode) {
            CodeBlock(code)
        } label: {
            Label("Code", systemImage: "chevron.left.forwardslash.chevron.right")
                .font(.subheadline.weight(.medium))
        }
        .disclosureGroupStyle(.imCard)
    }
}

/// Where a demo — the Preview, the Playground's preview, an example's live
/// content — sits on the page. There is never a box around it: a demo
/// either floats on the page background within the page gutters, or runs
/// edge to edge as a flat region.
enum StageLayout: Sendable {
    /// Directly on the page background, within the page gutters, centered,
    /// with nothing around it. Surfaces (cards, filled buttons, chips) float
    /// the way an app places them; flat content brings its own `.imCard()`.
    case floating
    /// Out past the page gutters, edge to edge of the screen: a flat strip
    /// whose content carries `Surface.primary` (a bare field row). An
    /// example's Code attaches below it as a flat region of its own.
    case fullBleed
    /// Out past the page gutters like `.fullBleed`, for a component that
    /// carries its own side insets and floats its own surfaces (an action
    /// grid, whose tiles land on the gutters). An example's Code stays a
    /// card, like a floating demo's.
    case wide
    /// Edge to edge on a `Surface.primary` band, clipped to it: content that
    /// is itself a small screen (a floating action hub's scene), so the
    /// band is the screen.
    case fill

    /// The page's side inset — `PageSection` insets its header and content
    /// by it, and full-bleed demos reach back out past it.
    static let pageGutter = IMTheme.Spacing.lg

    /// The demo is a flat, edge-to-edge `Surface.primary` region, so an
    /// example's Code attaches below it flat instead of floating as a card.
    var isFlatRegion: Bool {
        switch self {
        case .fullBleed, .fill: true
        case .floating, .wide: false
        }
    }
}

/// The canvas a component renders on: the page itself. Components sit
/// exactly where an app would put them — surfaces float on the page,
/// widgets inside the container they bring — placed per `layout`.
struct Stage<Content: View>: View {
    let layout: StageLayout
    let content: Content

    init(_ layout: StageLayout = .floating, @ViewBuilder content: () -> Content) {
        self.layout = layout
        self.content = content()
    }

    var body: some View {
        content.staged(layout)
    }
}

/// A page section: inset `IMSectionHeader` over inset content, the same
/// header placement `IMSection` uses. Ids itself with its lowercased title
/// so `-catalogScrollTo` can find it, and names itself as the
/// `-catalogPresent` target of the demos inside it (examples override that
/// with their own titles).
struct PageSection<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMSectionHeader(title)
            content
                .environment(\.catalogTarget, title.lowercased())
        }
        .padding(.horizontal, StageLayout.pageGutter)
        .id(title.lowercased())
    }
}

extension View {
    /// Places demo content per `layout`: full width within the gutters
    /// (`.floating`), widened past them by the page gutter on each side
    /// (`.fullBleed`, `.wide`), or widened, backed by `Surface.primary`, and
    /// clipped (`.fill`). Nothing else is clipped, so shadows fall onto the
    /// page.
    @ViewBuilder
    fileprivate func staged(_ layout: StageLayout) -> some View {
        switch layout {
        case .floating:
            frame(maxWidth: .infinity)
        case .fullBleed, .wide:
            frame(maxWidth: .infinity)
                .padding(.horizontal, -StageLayout.pageGutter)
        case .fill:
            frame(maxWidth: .infinity)
                .background(IMTheme.Surface.primary)
                .clipped()
                .padding(.horizontal, -StageLayout.pageGutter)
        }
    }
}

extension EnvironmentValues {
    /// What `-catalogPresent` matches for the demos in this subtree: the
    /// enclosing example's title, else the enclosing section's lowercased
    /// title (`preview`, `playground`, a group).
    @Entry var catalogTarget = ""
}
