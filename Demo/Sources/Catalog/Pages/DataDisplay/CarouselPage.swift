import SwiftUI
import iOSMtrls

struct CarouselPage: View {
    static let entry = ComponentEntry(
        id: "carousel",
        category: .dataDisplay,
        title: "Carousel",
        summary: "Paging row with peeking neighbors",
        systemImage: "rectangle.stack",
        keywords: ["IMCarousel", "IMPageIndicator", "pager", "paging", "currentIndex", "sideInset", "swipe"]
    ) { CarouselPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            PagedStories()
        } loaded: {
            SteppedCarousel()
        }
    }

}

private struct Story: Identifiable {
    let id: Int
    let title: String
    let kicker: String
    let photo: String
}

/// Lakes, forests, valleys and sunflowers by day; peaks and vineyards at
/// dusk and New York's jazz clubs by night.
/// The two sets share ids, so the carousel keeps its page across a switch.
private let dayStories = [
    Story(id: 1, title: "Still Water at Braies", kicker: "Photo essay", photo: "Lago di Braies South Tyrol 9.jpg"),
    Story(id: 2, title: "Evening in the Forest", kicker: "Field notes", photo: "Evening sunlight through the trees, Epping Forest - geograph.org.uk - 7865603.jpg"),
    Story(id: 3, title: "Down the Val Venezia", kicker: "Travel", photo: "Bergtocht van parkeerplaats bij centrale Malga Mare naar Lago Lungo. Uitzicht over Val Venezia vanaf Posto di Avvistamento Pian Venezia 04.jpg"),
    Story(id: 4, title: "Sunflower Season", kicker: "Field notes", photo: "Dülmen, Weddern, Sonnenblumen -- 2026 -- 1996.jpg"),
]

private let nightStories = [
    Story(id: 1, title: "Peaks at Dusk", kicker: "Photo essay", photo: "Mount Everest Peak Rising High Above Dusk Clouds.jpg"),
    Story(id: 2, title: "Vineyards After Sunset", kicker: "Travel", photo: "Neckarsulm - Scheuerberg - Blick vom SW-Hang kurz nach Sonnenuntergang.jpg"),
    Story(id: 3, title: "Late Set at the Blue Note", kicker: "Live music", photo: "Vladimir Cetkar prforming at Blue Note Jazz Club, NYC.jpg"),
    Story(id: 4, title: "Coltrane at the Blue Note", kicker: "Live music", photo: "Ravi Coltrane at the Blue Note, March 7, 2023-L1002389.jpg"),
]

/// A story card's height: the 120 pt photo over the kicker and title (2 pt
/// apart) in their `spacing.md` padding, with no empty band under the title.
private let storyHeight: CGFloat = 186

/// The stories for the current appearance.
private func stories(for scheme: ColorScheme) -> [Story] {
    scheme == .dark ? nightStories : dayStories
}

private struct StoryCard: View {
    let story: Story

    var body: some View {
        // The photo fills the card's top edge to edge; the card's corners
        // clip it.
        VStack(alignment: .leading, spacing: 0) {
            IMRemoteImage(url: commonsPhoto(story.photo), cornerRadius: 0)
                .frame(maxWidth: .infinity)
                .frame(height: 120)
                .clipped()
            VStack(alignment: .leading, spacing: 2) {
                Text(story.kicker)
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
                Text(story.title)
                    .font(.headline)
            }
            .padding(IMTheme.Spacing.md)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
        .imCard()
    }
}

private struct PagedStories: View {
    @State private var page = 0
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let stories = stories(for: colorScheme)
        VStack(spacing: IMTheme.Spacing.md) {
            IMCarousel(stories, currentIndex: $page) { story in
                StoryCard(story: story)
            }
            .frame(height: storyHeight)

            // No card: the dots lie on the page.
            IMPageIndicator(count: stories.count, currentIndex: page)
                .frame(maxWidth: .infinity)
        }
    }
}

private struct SteppedCarousel: View {
    @State private var page = 0
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let stories = stories(for: colorScheme)
        VStack(spacing: IMTheme.Spacing.md) {
            IMCarousel(
                stories,
                currentIndex: $page,
                sideInset: IMTheme.Spacing.xl,
                spacing: IMTheme.Spacing.lg
            ) { story in
                StoryCard(story: story)
            }
            .frame(height: storyHeight)

            // No card: the dots lie on the page.
            IMPageIndicator(count: stories.count, currentIndex: page)
                .frame(maxWidth: .infinity)
        }
    }
}
