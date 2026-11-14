import SwiftUI

// A row's VoiceOver actions, in one list: a held item's tiles, then the
// reorderable list's moves, then the swipe tray. VoiceOver offers custom
// actions in the reverse of the order the view tree declares them, inner
// modifiers before outer ones, so the swipe tray (on the wrapper, outside the
// row) would otherwise come first. `IMSwipeableRow` hands its moves and swipes
// down to the row through the environment; a hold inside the row declares
// them ahead of its tiles and reports that it has, and the wrapper then
// declares nothing of its own. A row with no hold gets them from the wrapper.

/// One VoiceOver custom action on a row: a move or a swipe.
struct IMRowAction {
    let name: String
    let action: @MainActor () -> Void

    init(_ name: String, action: @escaping @MainActor () -> Void) {
        self.name = name
        self.action = action
    }
}

extension EnvironmentValues {
    /// The enclosing row's moves and swipes, in the order VoiceOver offers
    /// them; empty outside a row that has any.
    @Entry var imRowActions: [IMRowAction] = []
}

/// Whether a hold inside a row has declared the row's actions. ORed up from
/// the hold, and read and reset by the row.
struct IMRowActionsTakenKey: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    /// Gives a row its moves and swipes as VoiceOver custom actions, offered
    /// in `actions` order: after a hold's tiles when the row holds one,
    /// otherwise on their own.
    func imRowActions(_ actions: [IMRowAction]) -> some View {
        modifier(IMRowActionsModifier(actions: actions))
    }

    /// Declares `actions` for VoiceOver to offer in their order, after any
    /// declared further out.
    func imOfferedActions(_ actions: [IMRowAction]) -> some View {
        accessibilityActions {
            // Declared last-first, so VoiceOver offers them first-first.
            ForEach(actions.indices.reversed(), id: \.self) { index in
                Button(actions[index].name, action: actions[index].action)
            }
        }
    }
}

private struct IMRowActionsModifier: ViewModifier {
    let actions: [IMRowAction]

    /// A hold inside the row has declared `actions`.
    @State private var isTaken = false

    func body(content: Content) -> some View {
        content
            .environment(\.imRowActions, actions)
            .onPreferenceChange(IMRowActionsTakenKey.self) { isTaken = $0 }
            // The report stops at its row.
            .transformPreference(IMRowActionsTakenKey.self) { $0 = false }
            .imOfferedActions(isTaken ? [] : actions)
    }
}
