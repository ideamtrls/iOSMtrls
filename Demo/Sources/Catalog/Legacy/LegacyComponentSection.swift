import SwiftUI
import iOSMtrls

/// Grouping of iOSMtrls primitives for the demo's root navigation. Sections
/// mirror the package's `Sources/` layout one-to-one, so a component's
/// catalog section is the directory it lives in. Each section header labels
/// a band of related primitives; tapping a row pushes the matching
/// `LegacyComponentPage`.
enum LegacyComponentSection: String, CaseIterable, Hashable, Identifiable {
    // `screens` leads: case order is root-screen order, and the Scenes band
    // is the big-picture pitch users should see first. The rest are curated:
    // foundations, then the interactive controls (inputs, buttons) with
    // display content between them and the pickers, then the structural
    // surfaces (frames, overlays), then the list/collection containers.
    case screens
    case foundations
    case textInputs
    case buttons
    case content
    case pickers
    case frames
    case overlays
    case lists
    case collections

    var id: Self { self }

    var title: String {
        switch self {
        case .foundations: return "Foundations"
        case .frames:      return "Frames"
        case .overlays:    return "Overlays"
        case .buttons:     return "Buttons"
        case .textInputs:  return "Text Inputs"
        case .pickers:     return "Pickers"
        case .lists:       return "Lists"
        case .content:     return "Content"
        case .collections: return "Collections"
        case .screens:     return "Screens"
        }
    }

    @MainActor
    var entries: [LegacyComponentEntry] {
        LegacyCatalogRegistry.entries(in: self)
    }
}
