import SwiftUI
import iOSMtrls

struct CardStackPage: View {
    static let entry = ComponentEntry(
        id: "cardStack",
        category: .dataDisplay,
        title: "Card Stack",
        summary: "Swipeable deck with peeking cards",
        systemImage: "square.stack",
        keywords: ["IMCardStack", "IMCardStackSwipeDirection", "swipe", "deck", "tinder", "onSwipe", "currentIndex", "wraps", "visibleDepth", "accessibilityLeftAction", "accessibilityRightAction", "photo"]
    ) { CardStackPage() }

    var body: some View {
        ComponentPage(Self.entry, loaded: { StepDeck() })
    }

}

private struct Album: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let seed: String
}

private let albums = [
    Album(id: 1, title: "Morning Walk", detail: "12 photos", seed: "ramen"),
    Album(id: 2, title: "Long Weekend", detail: "48 photos", seed: "tart"),
    Album(id: 3, title: "Field Trip", detail: "23 photos", seed: "curry"),
    Album(id: 4, title: "Low Tide", detail: "9 photos", seed: "focaccia"),
    Album(id: 5, title: "Night Out", detail: "31 photos", seed: "gazpacho"),
]

/// An album as a photo card: the picture fills the card, and the title sits
/// in white art text on a dark fade at the bottom.
private struct AlbumCard: View {
    let album: Album

    var body: some View {
        IMRemoteImage(url: catalogPhoto(album.seed, 600, 800), cornerRadius: 0)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(album.title)
                        .font(.title3.weight(.semibold))
                    Text(album.detail)
                        .font(.subheadline)
                }
                .imArtText()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(IMTheme.Spacing.lg)
                .background(
                    LinearGradient(colors: [.black.opacity(0), .black.opacity(0.55)], startPoint: .top, endPoint: .bottom)
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
            .imCard()
            .accessibilityElement(children: .combine)
    }
}

private struct StepDeck: View {
    @State private var index = 1

    var body: some View {
        // A little room between the deck and its controls.
        VStack(spacing: IMTheme.Spacing.xl) {
            IMCardStack(albums, currentIndex: $index, visibleDepth: 4) { album in
                AlbumCard(album: album)
            }
            .frame(height: 280)

            HStack(spacing: IMTheme.Spacing.md) {
                Button("Previous") { index -= 1 }
                    .buttonStyle(.imSecondary(elevation: .none))
                    .disabled(index == 0)
                IMPageIndicator(count: albums.count, currentIndex: index)
                    .frame(maxWidth: .infinity)
                Button("Next") { index += 1 }
                    .buttonStyle(.imSecondary(elevation: .none))
                    .disabled(index == albums.count - 1)
            }
            // No card, and flat buttons: nothing pulls focus from the swipe.
        }
    }
}
