import SwiftUI
import iOSMtrls

/// Where a demo — the Preview, the loaded composition — sits on the page. There is never a box around it: a demo
/// either floats on the page background within the page gutters, or runs
/// edge to edge as a flat region.
enum StageLayout: Sendable {
    /// Directly on the page background, within the page gutters, leading-
    /// aligned, with nothing around it. Surfaces (cards, filled buttons, chips) float
    /// the way an app places them; flat content brings its own `.imCard()`.
    case floating
    /// Out past the page gutters, edge to edge of the screen: a flat strip
    /// whose content carries `Surface.primary` (a bare field row).
    case fullBleed
    /// Out past the page gutters like `.fullBleed`, for a component that
    /// carries its own side insets and floats its own surfaces (an action
    /// grid, whose tiles land on the gutters).
    case wide
    /// Edge to edge on a `Surface.primary` band, clipped to it: content that
    /// is itself a small screen (a floating action hub's scene), so the
    /// band is the screen.
    case fill

    /// The page's side inset — `PageSection` insets its header and content
    /// by it, and full-bleed demos reach back out past it.
    static let pageGutter = IMTheme.Spacing.lg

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

/// One of the page's two demo sections, inset by the page gutter. Shows no
/// header: its title only ids it, so `-catalogScrollTo` can find it
/// (`preview`, `loaded`), and names it as the `-catalogPresent` target of
/// the demos inside it.
struct PageSection<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        content
            .environment(\.catalogTarget, title.lowercased())
            .padding(.horizontal, StageLayout.pageGutter)
            .id(title.lowercased())
    }
}

extension View {
    /// Places demo content per `layout`: full width within the gutters,
    /// leading-aligned (`.floating`), widened past them by the page gutter on each side
    /// (`.fullBleed`, `.wide`), or widened, backed by `Surface.primary`, and
    /// clipped (`.fill`). Nothing else is clipped, so shadows fall onto the
    /// page.
    @ViewBuilder
    fileprivate func staged(_ layout: StageLayout) -> some View {
        switch layout {
        case .floating:
            frame(maxWidth: .infinity, alignment: .leading)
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
    /// enclosing section's lowercased title (`preview`, `loaded`).
    @Entry var catalogTarget = ""
}
