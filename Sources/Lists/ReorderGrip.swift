import SwiftUI

/// The reorder handle's three lines, which both reorderable lists draw on
/// every row and card: a cue, where the long press that lifts a row or card
/// works anywhere on it, and the drag handle itself in the row list's page
/// form. VoiceOver skips the grip; the rows offer their moves instead.
struct IMReorderGrip: View {
    /// The grip's fixed width, so a card can keep its content clear of it.
    static let width: CGFloat = 22

    var body: some View {
        Image(systemName: "line.3.horizontal")
            .font(.body)
            .foregroundStyle(IMTheme.Text.secondary)
            .frame(width: Self.width)
            .accessibilityHidden(true)
    }
}

extension EnvironmentValues {
    /// Set by `IMReorderableCardList` on each card it hosts: the list draws
    /// the grip at the card's trailing edge, and an `IMListCard` keeps its
    /// content clear of it.
    @Entry var imShowsReorderGrip: Bool = false
}
