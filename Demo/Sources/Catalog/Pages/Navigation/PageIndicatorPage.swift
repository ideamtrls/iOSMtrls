import SwiftUI
import iOSMtrls

struct PageIndicatorPage: View {
    static let entry = ComponentEntry(
        id: "pageIndicator",
        category: .navigation,
        title: "Page Indicator",
        summary: "Read-only dot strip for paged content",
        systemImage: "ellipsis",
        keywords: ["IMPageIndicator", "dots", "pager", "pagination", "carousel", "onboarding"],
        related: ["carousel", "tabs", "cardStack", "galleryScene"]
    ) { PageIndicatorPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMPageIndicator(count: 5, currentIndex: 2)
        } playground: {
            PageIndicatorPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Three pages") {
                    // example: Three pages
                    IMPageIndicator(count: 3, currentIndex: 0)
                    // end example
                }
                Example("Many pages") {
                    // example: Many pages
                    IMPageIndicator(count: 9, currentIndex: 4)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Under a pager") { OnboardingPager() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("count", type: "Int", "Number of pages, one dot each."),
        .init(
            "currentIndex", type: "Int",
            "Zero-based active page. Clamped into `0..<count` at render time, so a briefly out-of-range index never draws an empty strip. The indicator has no binding and no gesture."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Sets the gap between dots (`spacing.sm`) and the motion curve for the active dot's width change."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads one element, “Page 2 of 5”, and updates as the index changes. It isn't adjustable; paging itself belongs to the pager."),
        .dynamicType("Dots are fixed 6 pt capsules and don't scale with text size."),
        .reduceMotion("The active dot's growth uses the carousel's paging spring normally and a gentle fade with Reduce Motion on, so it still settles with the content."),
        .contrast("The active dot is `IMTheme.Text.primary`; inactive dots are `IMTheme.Text.secondary` at 35 percent. The active dot ignores `.tint()`."),
    ]
}

// example: Under a pager
private struct OnboardingPager: View {
    @State private var page = 0
    private let titles = ["Welcome", "Plan your week", "Stay on track"]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            TabView(selection: $page) {
                ForEach(titles.indices, id: \.self) { index in
                    Text(titles[index])
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.primary)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 80)

            IMPageIndicator(count: titles.count, currentIndex: page)
        }
    }
}
// end example

/// Count and current index, live.
private struct PageIndicatorPlayground: View {
    @State private var count = 5
    @State private var currentIndex = 2

    var body: some View {
        Playground {
            IMPageIndicator(count: count, currentIndex: currentIndex)
        } controls: {
            IMStepper("Pages", value: $count, in: 1...12)
            IMStepper("Current page", value: $currentIndex, in: 0...(count - 1))
        } code: {
            "IMPageIndicator(count: \(count), currentIndex: \(currentIndex))"
        }
        .onChange(of: count) {
            currentIndex = min(currentIndex, count - 1)
        }
    }
}
