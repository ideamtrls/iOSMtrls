import SwiftUI
import iOSMtrls

// The sidebar's Showcase mark, and the action that opens an entry.

/// Trailing mark on rows that open a Showcase scene full-screen, in place of
/// a drill-in chevron.
struct ShowcaseGlyph: View {
    var body: some View {
        Image(systemName: "arrow.up.left.and.arrow.down.right")
            .font(.caption.weight(.semibold))
            .foregroundStyle(IMTheme.Icon.muted)
            .accessibilityLabel("Opens full screen")
    }
}

/// Opens a catalog entry from inside a page: pushes a component page onto the
/// detail stack, or presents a Showcase scene full-screen. Provided by
/// `CatalogRoot`.
struct OpenEntryAction {
    private let action: @MainActor (ComponentEntry) -> Void

    init(_ action: @escaping @MainActor (ComponentEntry) -> Void) {
        self.action = action
    }

    @MainActor
    func callAsFunction(_ entry: ComponentEntry) {
        action(entry)
    }
}

extension EnvironmentValues {
    @Entry var openEntry = OpenEntryAction { _ in }
}
