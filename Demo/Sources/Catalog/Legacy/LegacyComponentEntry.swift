import SwiftUI
import iOSMtrls

// LEGACY — the pre-overhaul catalog pages, kept compiling but unregistered so
// category pages can port their content. Nothing outside `Catalog/Legacy/`
// references these types; delete a legacy page once its content is ported.
// Every symbol here carries a `Legacy`/`legacy` prefix so it never collides
// with the new catalog under `Catalog/Pages/`.

/// One legacy catalog entry: label, section, intro, and a page builder.
struct LegacyComponentEntry: Identifiable, Hashable {
    /// Stable identity used for navigation and hashing.
    let id: String

    /// Parent section in the root navigation.
    let section: LegacyComponentSection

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
    /// wraps itself in `LegacyComponentPage`). Type-erased so heterogeneous pages
    /// can live in one list.
    let makeView: @MainActor () -> AnyView

    init(
        id: String,
        section: LegacyComponentSection,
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

    static func == (lhs: LegacyComponentEntry, rhs: LegacyComponentEntry) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

/// Flat, ordered list of every catalog entry. Per-section ordering lives in
/// the page files themselves (each contributes a local `entries` array);
/// section ordering on the root screen comes from `LegacyComponentSection.allCases`.
enum LegacyCatalogRegistry {
    @MainActor static let all: [LegacyComponentEntry] =
        LegacyScreensPages.entries
        + LegacyFoundationsPages.entries
        + LegacyFramesPages.entries
        + LegacyListsPages.entries
        + LegacyButtonsPages.entries
        + LegacyTextInputsPages.entries
        + LegacyPickersPages.entries
        + LegacyOverlaysPages.entries
        + LegacyContentPages.entries
        + LegacyCollectionsPages.entries

    @MainActor
    static func entries(in section: LegacyComponentSection) -> [LegacyComponentEntry] {
        all.filter { $0.section == section }
    }
}
