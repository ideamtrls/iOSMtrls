import SwiftUI

/// One catalog entry: what the sidebar lists, what search matches, and how to
/// build the entry's page. Declared as `static let entry` on the page struct
/// it builds and listed in its category's `<Category>Pages.entries`.
///
/// Identity is `id` alone, so entries work as selection tags and navigation
/// values. Ids are the lowerCamelCase of the title (`"Button Styles"` →
/// `"buttonStyles"`), which lets a page name a related entry before that
/// entry's page exists.
struct ComponentEntry: Identifiable, Hashable {
    /// Stable id: lowerCamelCase of `title` (Showcase scenes add a `Scene`
    /// suffix so they never collide with a component). Used by `related` links.
    let id: String
    /// The category whose `<Category>Pages.entries` lists this entry.
    let category: CatalogCategory
    /// Full component name, no abbreviations ("Floating Action Button").
    /// Also the page's navigation title.
    let title: String
    /// One line: what the component is for. Shown under the title in the
    /// sidebar and at the top of the page.
    let summary: String
    /// SF Symbol shown on the sidebar row.
    let systemImage: String
    /// Extra search terms — API spellings (`imPrimary`), synonyms ("CTA").
    let keywords: [String]
    /// Ids of related entries, shown as links at the bottom of the page.
    /// Ids that aren't registered yet are skipped.
    let related: [String]

    private let makePage: @MainActor () -> AnyView

    init(
        id: String,
        category: CatalogCategory,
        title: String,
        summary: String,
        systemImage: String,
        keywords: [String] = [],
        related: [String] = [],
        @ViewBuilder page: @escaping @MainActor () -> some View
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.summary = summary
        self.systemImage = systemImage
        self.keywords = keywords
        self.related = related
        self.makePage = { AnyView(page()) }
    }

    /// Builds the entry's page (a `ComponentPage`, or a scene for Showcase).
    @MainActor
    func page() -> AnyView {
        makePage()
    }

    /// Case- and diacritic-insensitive match over title, summary, keywords,
    /// and category name.
    func matches(_ query: String) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return true }
        return ([title, summary, category.title] + keywords)
            .contains { $0.localizedStandardContains(query) }
    }

    static func == (lhs: ComponentEntry, rhs: ComponentEntry) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

/// Every registered entry, in sidebar order: each category's own
/// `<Category>Pages.entries`, concatenated in `CatalogCategory` order.
/// Nothing here changes when a page is added — the category file owns it.
@MainActor
enum CatalogRegistry {
    static let all: [ComponentEntry] = {
        let all = CatalogCategory.allCases.flatMap { category in
            category.entries.map { entry in
                assert(
                    entry.category == category,
                    "\(entry.id) declares category .\(entry.category) but is listed in \(category.title)'s entries"
                )
                return entry
            }
        }
        return all
    }()

    private static let byID: [String: ComponentEntry] = Dictionary(
        all.map { ($0.id, $0) },
        uniquingKeysWith: { first, duplicate in
            assertionFailure("Duplicate catalog entry id '\(first.id)'")
            return first
        }
    )

    /// The registered entry with this id, if any.
    static func entry(id: String) -> ComponentEntry? {
        byID[id]
    }
}
