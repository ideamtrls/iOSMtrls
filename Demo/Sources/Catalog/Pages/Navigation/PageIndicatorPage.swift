import SwiftUI
import iOSMtrls

struct PageIndicatorPage: View {
    static let entry = ComponentEntry(
        id: "pageIndicator",
        category: .navigation,
        title: "Page Indicator",
        summary: "Read-only dot strip for paged content",
        systemImage: "ellipsis",
        keywords: ["IMPageIndicator", "dots", "pager", "pagination", "carousel", "onboarding"]
    ) { PageIndicatorPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            IMPageIndicator(count: 5, currentIndex: 2)
                .frame(maxWidth: .infinity)
                .padding(.vertical, IMTheme.Spacing.lg)
                .background(IMTheme.Surface.primary)
        } loaded: {
            OnboardingPager()
        }
    }

}

private struct OnboardingPage {
    let symbol: String
    let title: String
    let detail: String
}

private let onboardingPages = [
    OnboardingPage(symbol: "hand.wave", title: "Welcome", detail: "Everything for the week, in one place."),
    OnboardingPage(symbol: "calendar", title: "Plan your week", detail: "Drop tasks onto the days they belong to."),
    OnboardingPage(symbol: "bell", title: "Stay on track", detail: "A nudge the morning something is due."),
    OnboardingPage(symbol: "person.2", title: "Share the load", detail: "Invite others to a project and split it up."),
]

private struct OnboardingPager: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            TabView(selection: $page) {
                ForEach(onboardingPages.indices, id: \.self) { index in
                    let item = onboardingPages[index]
                    VStack(spacing: IMTheme.Spacing.sm) {
                        Image(systemName: item.symbol)
                            .font(.largeTitle)
                            .foregroundStyle(.tint)
                            .padding(.bottom, IMTheme.Spacing.sm)
                        Text(item.title)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(IMTheme.Text.primary)
                        Text(item.detail)
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 160)

            IMPageIndicator(count: onboardingPages.count, currentIndex: page)

            Button(page == onboardingPages.count - 1 ? "Get Started" : "Next", action: advance)
                .buttonStyle(.imPrimary)
        }
        .frame(maxWidth: .infinity)
        .imCard(padding: .imBlock)
    }

    private func advance() {
        page = min(page + 1, onboardingPages.count - 1)
    }
}
