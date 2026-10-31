import SwiftUI

/// The catalog's top-level grouping. Case order is sidebar order: the ten
/// component categories as a UI expert expects to find them, then the
/// full-screen Showcase scenes last.
enum CatalogCategory: String, CaseIterable, Identifiable, Hashable, Sendable {
    case foundations
    case actions
    case inputs
    case selection
    case navigation
    case layout
    case lists
    case feedback
    case overlays
    case dataDisplay
    case showcase

    var id: Self { self }

    /// Display name used in the sidebar header and the page eyebrow.
    var title: String {
        switch self {
        case .foundations: "Foundations"
        case .actions:     "Actions"
        case .inputs:      "Inputs"
        case .selection:   "Selection"
        case .navigation:  "Navigation"
        case .layout:      "Layout"
        case .lists:       "Lists"
        case .feedback:    "Feedback"
        case .overlays:    "Overlays"
        case .dataDisplay: "Data display"
        case .showcase:    "Showcase"
        }
    }

    /// SF Symbol for the category.
    var systemImage: String {
        switch self {
        case .foundations: "paintpalette"
        case .actions:     "hand.tap"
        case .inputs:      "keyboard"
        case .selection:   "checklist"
        case .navigation:  "sidebar.left"
        case .layout:      "rectangle.3.group"
        case .lists:       "list.bullet"
        case .feedback:    "bell.badge"
        case .overlays:    "square.on.square"
        case .dataDisplay: "tag"
        case .showcase:    "sparkles"
        }
    }

    /// This category's entries in display order — each category's own
    /// `<Category>Pages.entries` array, owned by its folder under
    /// `Catalog/Pages/<Category>/`.
    @MainActor
    var entries: [ComponentEntry] {
        switch self {
        case .foundations: FoundationsPages.entries
        case .actions:     ActionsPages.entries
        case .inputs:      InputsPages.entries
        case .selection:   SelectionPages.entries
        case .navigation:  NavigationPages.entries
        case .layout:      LayoutPages.entries
        case .lists:       ListsPages.entries
        case .feedback:    FeedbackPages.entries
        case .overlays:    OverlaysPages.entries
        case .dataDisplay: DataDisplayPages.entries
        case .showcase:    ShowcasePages.entries
        }
    }
}
