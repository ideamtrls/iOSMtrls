import SwiftUI
import iOSMtrls

struct LegacyIMCardStackPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imCardStack",
        section: .collections,
        title: "Card Stack",
        tileTitle: "Stack",
        subtitle: "Swipeable card deck",
        intro: "Tinder-style swipeable stack of cards. Drag horizontally; release past the threshold to fling the top card off and reveal the next.",
        systemImage: "square.stack.fill"
    ) { LegacyIMCardStackPage() }

    @State private var deck: [Episode] = Episode.deck

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                VStack(spacing: IMTheme.Spacing.md) {
                    ZStack {
                        if deck.isEmpty {
                            VStack(spacing: IMTheme.Spacing.md) {
                                Image(systemName: "tray")
                                    .font(.largeTitle)
                                    .foregroundStyle(IMTheme.Text.secondary)
                                Text("Stack empty")
                                    .font(.headline)
                                Button("Refill") { deck = Episode.deck }
                                    .buttonStyle(.imPrimary)
                            }
                        } else {
                            IMCardStack(deck, onSwipe: { item, _ in
                                deck.removeAll { $0.id == item.id }
                            }) { card in
                                EpisodeCard(episode: card)
                            }
                        }
                    }
                    .frame(height: 340)

                    Text("Drag a card horizontally; release past the threshold to fling.")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }

    private struct EpisodeCard: View {
        let episode: Episode

        var body: some View {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("#\(episode.id)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Text(episode.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                Text(episode.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(IMTheme.Spacing.xl)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                LinearGradient(
                    colors: [episode.tint, episode.tint.opacity(0.55)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
            .imElevation(.low)
        }
    }

    fileprivate struct Episode: Identifiable {
        let id: Int
        let title: String
        let subtitle: String
        let tint: Color

        static let deck: [Episode] = [
            .init(id: 1, title: "Episode 314", subtitle: "Reasoning about reasoning",      tint: .indigo),
            .init(id: 2, title: "Episode 313", subtitle: "Cache-warm policies in practice", tint: .pink),
            .init(id: 3, title: "Episode 312", subtitle: "What \"agentic\" actually means", tint: .teal),
            .init(id: 4, title: "Episode 311", subtitle: "Long context vs. retrieval",      tint: .orange),
            .init(id: 5, title: "Episode 310", subtitle: "Speculative decoding, plain",     tint: .purple),
        ]
    }
}

struct LegacyIMCarouselPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imCarousel",
        section: .collections,
        title: "Carousel",
        subtitle: "Index-driven horizontal pager",
        intro: "Horizontal pager driven by a current-index binding. Swipe between pages; the current index updates as the user pages through.",
        systemImage: "arrow.left.arrow.right"
    ) { LegacyIMCarouselPage() }

    @State private var index: Int = 0

    private let stories: [Story] = [
        .init(id: 1, headline: "Spring shipment", body: "Twelve new colorways landed this morning.", tint: .pink),
        .init(id: 2, headline: "Studio diary", body: "Behind the prototypes we didn't keep.", tint: .indigo),
        .init(id: 3, headline: "Field notes", body: "What testers said about the leather grain.", tint: .teal),
        .init(id: 4, headline: "Atelier visit", body: "Bench-side with the pattern team in Porto.", tint: .orange),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    IMCarousel(stories, currentIndex: $index) { story in
                        StoryCard(story: story)
                    }
                    .frame(height: 180)

                    IMPageIndicator(count: stories.count, currentIndex: index)
                        .frame(maxWidth: .infinity)

                    Text("Swipe horizontally; flick or drag past the threshold to page.")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }

    private struct StoryCard: View {
        let story: Story

        var body: some View {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text(story.headline)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(story.body)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                LinearGradient(
                    colors: [story.tint, story.tint.opacity(0.55)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
            .imElevation(.low)
        }
    }

    fileprivate struct Story: Identifiable {
        let id: Int
        let headline: String
        let body: String
        let tint: Color
    }
}

struct LegacyIMPageIndicatorPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imPageIndicator",
        section: .collections,
        title: "Page Indicator",
        tileTitle: "Indicator",
        subtitle: "Dot strip for paging",
        intro: "Dot strip that reads the current page out of a total. Pairs with IMCarousel — the active dot elongates to a capsule in primary text color while inactive dots stay small and muted.",
        systemImage: "ellipsis"
    ) { LegacyIMPageIndicatorPage() }

    @State private var index: Int = 1

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                VStack(spacing: IMTheme.Spacing.lg) {
                    IMPageIndicator(count: 5, currentIndex: index)

                    HStack(spacing: IMTheme.Spacing.md) {
                        Button {
                            index = max(0, index - 1)
                        } label: {
                            Label("Prev", systemImage: "chevron.left")
                        }
                        .buttonStyle(.imSecondary)

                        Button {
                            index = min(4, index + 1)
                        } label: {
                            Label("Next", systemImage: "chevron.right")
                        }
                        .buttonStyle(.imSecondary)
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Counts") {
                VStack(spacing: IMTheme.Spacing.lg) {
                    ForEach([3, 5, 8], id: \.self) { count in
                        HStack(spacing: IMTheme.Spacing.md) {
                            Text("\(count) pages")
                                .font(.caption.monospaced())
                                .foregroundStyle(IMTheme.Text.secondary)
                                .frame(width: 70, alignment: .leading)
                            IMPageIndicator(count: count, currentIndex: count / 2)
                            Spacer()
                        }
                    }
                }
                .padding(IMTheme.Spacing.lg)
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMChipGroupPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imChipGroup",
        section: .collections,
        title: "Chip Group",
        tileTitle: "Chips",
        subtitle: "Multi-select wrapping chips",
        intro: "Multi-select chip row. Caller supplies a list of items and a Set<ID> binding for the selection; the row wraps to fit the available width.",
        systemImage: "capsule.fill"
    ) { LegacyIMChipGroupPage() }

    @State private var picked: Set<Int> = [2, 4]

    private let genres: [Genre] = [
        .init(id: 1, name: "Tech"),
        .init(id: 2, name: "Long-form"),
        .init(id: 3, name: "Interview"),
        .init(id: 4, name: "Daily"),
        .init(id: 5, name: "Science"),
        .init(id: 6, name: "Comedy"),
        .init(id: 7, name: "History"),
        .init(id: 8, name: "Design"),
        .init(id: 9, name: "Engineering"),
    ]

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    legacyCatalogFlatDemo(padding: EdgeInsets(
                        top: IMTheme.Spacing.lg,
                        leading: IMTheme.Input.inset,
                        bottom: IMTheme.Spacing.lg,
                        trailing: IMTheme.Input.inset
                    )) {
                        IMChipGroup(genres, label: \.name, selection: $picked)
                    }

                    Text("Selected: \(picked.sorted().map(String.init).joined(separator: ", "))")
                        .font(.caption.monospaced())
                        .foregroundStyle(IMTheme.Text.secondary)
                        .padding(.horizontal, IMTheme.Input.inset)
                }
            }
        }
    }

    fileprivate struct Genre: Identifiable {
        let id: Int
        let name: String
    }
}

struct LegacyIMTabsPage: View {
    enum Tab: String, Hashable { case posts, replies, media }
    @State private var current: Tab = .posts

    @MainActor static let entry = LegacyComponentEntry(
        id: "imTabs",
        section: .collections,
        title: "Tabs",
        subtitle: "In-page content switcher",
        intro: "In-page content switcher with a horizontal tab strip. Segments content within a screen — not a bottom tab bar (iOSMtrls intentionally has no TabBar primitive).",
        systemImage: "rectangle.split.3x1"
    ) { LegacyIMTabsPage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Default") {
                IMTabs(selection: $current) {
                    IMTab(id: Tab.posts, label: "Posts") {
                        tabBody("Posts feed lives here — long-form, link-outs, quote-replies.")
                    }
                    IMTab(id: Tab.replies, label: "Replies") {
                        tabBody("Replies — your responses to other accounts in chronological order.")
                    }
                    IMTab(id: Tab.media, label: "Media") {
                        tabBody("Media — just the posts that include an image or video attachment.")
                    }
                }
                .frame(height: 140)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }

    @ViewBuilder
    private func tabBody(_ text: String) -> some View {
        VStack {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.primary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 0)
        }
        .padding(IMTheme.Spacing.lg)
    }
}

enum LegacyCollectionsPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyIMCardStackPage.entry,
        LegacyIMCarouselPage.entry,
        LegacyIMChipGroupPage.entry,
        LegacyIMPageIndicatorPage.entry,
        LegacyIMTabsPage.entry,
    ]
}
