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
    let seed: String
}

private let stories = [
    Story(id: 1, title: "Harbor at Dawn", kicker: "Photo essay", seed: "harbor"),
    Story(id: 2, title: "A Week of Ferns", kicker: "Field notes", seed: "ferns"),
    Story(id: 3, title: "Night Market", kicker: "Street food", seed: "market"),
    Story(id: 4, title: "Salt Flats", kicker: "Travel", seed: "salt"),
]

private struct StoryCard: View {
    let story: Story

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMRemoteImage(
                url: URL(string: "https://picsum.photos/seed/\(story.seed)/600/400"),
                cornerRadius: IMTheme.Radius.md
            )
            .frame(height: 120)
            Text(story.kicker)
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
            Text(story.title)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(IMTheme.Spacing.md)
        .imCard()
    }
}

private struct PagedStories: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCarousel(stories, currentIndex: $page) { story in
                StoryCard(story: story)
            }
            .frame(height: 240)

            IMPageIndicator(count: stories.count, currentIndex: page)
                .frame(maxWidth: .infinity)
                .imCard(padding: .imBlock)
        }
    }
}

private struct SteppedCarousel: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCarousel(
                stories,
                currentIndex: $page,
                sideInset: IMTheme.Spacing.xl,
                spacing: IMTheme.Spacing.lg
            ) { story in
                StoryCard(story: story)
            }
            .frame(height: 240)

            VStack(spacing: IMTheme.Spacing.md) {
                IMPageIndicator(count: stories.count, currentIndex: page)

                Button(page == stories.count - 1 ? "Back to Start" : "Next Story") {
                    page = (page + 1) % stories.count
                }
                .buttonStyle(.imSecondary)
            }
            .frame(maxWidth: .infinity)
            .imCard(padding: .imBlock)
        }
    }
}
