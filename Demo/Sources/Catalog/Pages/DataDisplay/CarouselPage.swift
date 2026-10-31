import SwiftUI
import iOSMtrls

struct CarouselPage: View {
    static let entry = ComponentEntry(
        id: "carousel",
        category: .dataDisplay,
        title: "Carousel",
        summary: "Paging row with peeking neighbors",
        systemImage: "rectangle.stack",
        keywords: ["IMCarousel", "IMPageIndicator", "pager", "paging", "currentIndex", "sideInset", "swipe"],
        related: ["pageIndicator", "cardStack", "tabs", "remoteImage"]
    ) { CarouselPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PagedStories()
        } examples: {
            ExampleGroup("Variants") {
                Example("With page indicator") { PagedStories() }
                Example("Wider inset and gap") { WideCarousel() }
            }

            ExampleGroup("Composition") {
                Example("Next button on the same index") { SteppedCarousel() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "items", type: "[Item]",
            "The pages, in order."
        ),
        .init(
            "id", type: "KeyPath<Item, ID>",
            "Identity of each item. Omit it when `Item` is `Identifiable`."
        ),
        .init(
            "currentIndex", type: "Binding<Int>",
            "The visible page. Dragging writes it; setting it, from a button or a page indicator, animates the pager there."
        ),
        .init(
            "sideInset", type: "CGFloat?", default: "nil",
            "Space either side of the current page, which is where neighbors peek in. `nil` uses the token set's `spacing.lg`."
        ),
        .init(
            "spacing", type: "CGFloat?", default: "nil",
            "Gap between pages. `nil` uses the token set's `spacing.md`."
        ),
        .init(
            "content", type: "(Item) -> some View",
            "The page content, sized to the page width. The carousel adds no fill, so wrap it in `.imCard()` and give the carousel an outer `.frame(height:)`."
        ),
        .init(
            "count / currentIndex", type: "Int, Int",
            "`IMPageIndicator(count:currentIndex:)`: the dot strip. Read-only, so pass the carousel's index."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The carousel is one adjustable element with the value “Page 2 of 5”. Swipe up or down to change page."),
        .dynamicType("Pages share the carousel's fixed frame and do not resize. Give it enough height for your largest text size."),
        .reduceMotion("Dragging still follows the finger. Snaps and programmatic page changes use a short fade-style spring instead of the full one."),
    ]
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
                size: 120,
                cornerRadius: IMTheme.Radius.md
            )
            .frame(maxWidth: .infinity)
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

// example: With page indicator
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
// end example

// example: Wider inset and gap
private struct WideCarousel: View {
    @State private var page = 0

    var body: some View {
        IMCarousel(
            stories,
            currentIndex: $page,
            sideInset: IMTheme.Spacing.xl,
            spacing: IMTheme.Spacing.lg
        ) { story in
            StoryCard(story: story)
        }
        .frame(height: 240)
    }
}
// end example

// example: Next button on the same index
private struct SteppedCarousel: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMCarousel(stories, currentIndex: $page) { story in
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
// end example
