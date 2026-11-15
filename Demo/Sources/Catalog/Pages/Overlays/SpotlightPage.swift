import SwiftUI
import iOSMtrls

struct SpotlightPage: View {
    static let entry = ComponentEntry(
        id: "spotlight",
        category: .overlays,
        title: "Spotlight",
        summary: "One element up close, as a card, over the blur",
        systemImage: "rectangle.center.inset.filled",
        keywords: ["imSpotlight", "imHoldable", "press and hold", "long press", "hold", "peek", "preview", "focus", "context menu", "haptic"]
    ) { SpotlightPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            ReadingList()
        } loaded: {
            ThisWeek()
        }
    }

}

private struct Article: Identifiable {
    let id: Int
    let title: String
    let source: String

    static let all = [
        Article(id: 1, title: "Reasoning about reasoning", source: "Latent Notes"),
        Article(id: 2, title: "Cache-warm policies", source: "Distributed Diaries"),
        Article(id: 3, title: "Long context vs. retrieval", source: "The Inference Hour"),
    ]
}

/// Press and hold an article to bring it up close, over its actions.
private struct ReadingList: View {
    @State private var overlay = CatalogOverlay()
    @State private var held: Article?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Article.all) { article in
                IMListRow(title: article.title, subtitle: article.source)
                    .imHoldable(article)
                if article.id != Article.all.last?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
            }
        }
        .imCard()
        .imSpotlight(item: overlay.routing($held)) { _ in EmptyView() } actions: { tiles($0) }
        .catalogOverlay(overlay, isActive: held != nil) {
            Color.clear.imSpotlight(item: $held) { article in
                IMListRow(title: article.title, subtitle: article.source)
            } actions: { tiles($0) }
        }
    }

    private func tiles(_ article: Article) -> some View {
        IMActionGridRow(
            IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share") { held = nil },
            IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) { held = nil }
        )
    }
}

private struct Day: Identifiable {
    let id: Int
    let name: String
    let plans: [String]

    static let week = [
        Day(id: 1, name: "Monday", plans: ["Stand-up", "Design review"]),
        Day(id: 2, name: "Tuesday", plans: ["Lunch with Priya"]),
        Day(id: 3, name: "Wednesday", plans: ["Team lunch", "Piano recital"]),
    ]
}

/// Press and hold a day to see its plans, titled with the day's name.
private struct ThisWeek: View {
    @State private var overlay = CatalogOverlay()
    @State private var held: Day?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Day.week) { day in
                IMListRow(title: day.name, subtitle: "\(day.plans.count) planned")
                    .imHoldable(day)
                if day.id != Day.week.last?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
            }
        }
        .imCard()
        .imSpotlight(item: overlay.routing($held)) { _ in EmptyView() } actions: { tiles($0) }
        .catalogOverlay(overlay, isActive: held != nil) {
            Color.clear.imSpotlight(item: $held, title: { $0.name }) { day in
                VStack(spacing: 0) {
                    ForEach(day.plans, id: \.self) { plan in
                        IMListRow(title: plan)
                    }
                }
            } actions: { tiles($0) }
        }
    }

    private func tiles(_ day: Day) -> some View {
        IMActionGridRow(
            IMActionGridButton(systemImage: "plus", title: "Add Plan") { held = nil },
            IMActionGridButton(systemImage: "calendar", title: "Open Day") { held = nil }
        )
    }
}
