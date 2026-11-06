import SwiftUI
import iOSMtrls

struct SpotlightPage: View {
    static let entry = ComponentEntry(
        id: "spotlight",
        category: .overlays,
        title: "Spotlight",
        summary: "One element up close, solid, over the blur",
        systemImage: "rectangle.center.inset.filled",
        keywords: ["imSpotlight", "imHoldable", "press and hold", "long press", "hold", "peek", "preview", "focus", "context menu", "haptic"]
    ) { SpotlightPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            OverlayDemoLauncher("Open Spotlight Demo") { ReadingListScreen() }
        } loaded: {
            OverlayDemoLauncher("Open Week Demo") { DaysScreen() }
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

private struct ReadingListScreen: View {
    @State private var held: Article?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("Reading List")
                    .padding(.horizontal, IMTheme.Spacing.lg)
                VStack(spacing: 0) {
                    ForEach(Article.all) { article in
                        IMListRow(title: article.title, subtitle: article.source)
                            .imHoldable { held = article }
                            .accessibilityActions {
                                Button("Delete", action: delete)
                                Button("Share", action: share)
                            }
                        if article.id != Article.all.last?.id {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                    }
                }
                .imCard(fill: .frosted)
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
        // The demo screen starts below the launcher's Close Demo button.
        .safeAreaPadding(.top, 44)
        .imSpotlight(item: $held) { article in
            IMListRow(title: article.title, subtitle: article.source)
        } actions: { _ in
            IMActionGridRow(
                IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share") { held = nil },
                IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive) { held = nil }
            )
        }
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

private struct DaysScreen: View {
    @State private var held: Day?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader("This Week")
                    .padding(.horizontal, IMTheme.Spacing.lg)
                VStack(spacing: 0) {
                    ForEach(Day.week) { day in
                        IMListRow(title: day.name, subtitle: "\(day.plans.count) planned")
                            .imHoldable { held = day }
                        if day.id != Day.week.last?.id {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                    }
                }
                .imCard()
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
        .safeAreaPadding(.top, 44)
        .imSpotlight(item: $held, title: { $0.name }) { day in
            VStack(spacing: 0) {
                ForEach(day.plans, id: \.self) { plan in
                    IMListRow(title: plan)
                }
            }
        } actions: { _ in
            IMActionGridRow(
                IMActionGridButton(systemImage: "plus", title: "Add Plan") { held = nil },
                IMActionGridButton(systemImage: "calendar", title: "Open Day") { held = nil }
            )
        }
    }
}

private func share() {}
private func delete() {}
