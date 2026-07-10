import SwiftUI
import iOSMtrls

/// One row in the demo's catalog: the user-facing label, the parent section,
/// the intro paragraph shown above the stories, and a closure that builds the
/// page rendering the primitive's stories.
///
/// Entries are declared NEXT TO the page that renders them (as a
/// `static let entry` on the page struct) and assembled into per-section
/// arrays at the bottom of each page file. `CatalogRegistry` concatenates
/// those arrays. Adding a component touches exactly one file: write the page
/// struct, declare its `entry`, and append it to that file's local list.
struct ComponentEntry: Identifiable, Hashable {
    /// Stable identity used for navigation and hashing.
    let id: String

    /// Parent section in the root navigation.
    let section: ComponentSection

    /// User-facing label shown in the navigation row and as the page heading.
    /// Plain English — the IM/im type names show up at the call site, not in
    /// the catalog browser.
    let title: String

    /// Compact, ideally one-word label shown on the home-screen launcher tile.
    /// Falls back to `title` when nil — set it only when the full title is too
    /// long to read cleanly on a tile (e.g. "Floating Action Button" → "FAB").
    let tileTitle: String?

    /// Short secondary label shown next to the title in the navigation row.
    let subtitle: String?

    /// One- or two-sentence intro shown above the stories. Sourced from the
    /// primitive's docstring, edited for length.
    let intro: String

    /// SF Symbol shown on the entry's card in the root screen's bands.
    let systemImage: String?

    /// Builds the full page for this entry (typically a `*Page` struct that
    /// wraps itself in `ComponentPage`). Type-erased so heterogeneous pages
    /// can live in one list.
    let makeView: @MainActor () -> AnyView

    init(
        id: String,
        section: ComponentSection,
        title: String,
        tileTitle: String? = nil,
        subtitle: String? = nil,
        intro: String,
        systemImage: String? = nil,
        @ViewBuilder makeView: @escaping @MainActor () -> some View
    ) {
        self.id = id
        self.section = section
        self.title = title
        self.tileTitle = tileTitle
        self.subtitle = subtitle
        self.intro = intro
        self.systemImage = systemImage
        let build = makeView
        self.makeView = { AnyView(build()) }
    }

    static func == (lhs: ComponentEntry, rhs: ComponentEntry) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

/// Flat, ordered list of every catalog entry. Per-section ordering lives in
/// the page files themselves (each contributes a local `entries` array);
/// section ordering on the root screen comes from `ComponentSection.allCases`.
enum CatalogRegistry {
    @MainActor static let all: [ComponentEntry] =
        ScreensPages.entries
        + FoundationsPages.entries
        + FramesPages.entries
        + ListsPages.entries
        + ButtonsPages.entries
        + TextInputsPages.entries
        + PickersPages.entries
        + OverlaysPages.entries
        + ContentPages.entries
        + CollectionsPages.entries

    @MainActor
    static func entries(in section: ComponentSection) -> [ComponentEntry] {
        all.filter { $0.section == section }
    }
}
