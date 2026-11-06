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

/// Snowy mountains and forests by day; New York and its jazz clubs, in
/// cool blues, by night.
/// The two sets share ids, so the carousel keeps its page across a switch.
private let dayStories = [
    Story(id: 1, title: "Above the Treeline", kicker: "Photo essay", photo: "Cheops Mountain seen the Sir Donald Trail.jpg"),
    Story(id: 2, title: "Evening in the Forest", kicker: "Field notes", photo: "Evening sunlight through the trees, Epping Forest - geograph.org.uk - 7865603.jpg"),
    Story(id: 3, title: "Snow Over the Valley", kicker: "Travel", photo: "Snowy Landscape - Ftan, Scuol.jpg"),
    Story(id: 4, title: "First Snow", kicker: "Field notes", photo: "Sunlight in the snowy forest 1.jpg"),
]

private let nightStories = [
    Story(id: 1, title: "Midtown After Dark", kicker: "Photo essay", photo: "New-York-City-night-skyline-September-2014.jpg"),
    Story(id: 2, title: "Across the Hudson", kicker: "City walks", photo: "Manhattan from Weehawken, NJ.jpg"),
    Story(id: 3, title: "Late Set at the Blue Note", kicker: "Live music", photo: "Vladimir Cetkar prforming at Blue Note Jazz Club, NYC.jpg"),
    Story(id: 4, title: "Coltrane at the Blue Note", kicker: "Live music", photo: "Ravi Coltrane at the Blue Note, March 7, 2023-L1002389.jpg"),
]

/// A story card's height: the 120 pt photo over the kicker and title in
/// their `spacing.md` padding, with no empty band under the title.
private let storyHeight: CGFloat = 192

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
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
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
