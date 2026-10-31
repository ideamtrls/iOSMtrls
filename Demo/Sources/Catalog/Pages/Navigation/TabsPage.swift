import SwiftUI
import iOSMtrls

struct TabsPage: View {
    static let entry = ComponentEntry(
        id: "tabs",
        category: .navigation,
        title: "Tabs",
        summary: "In-page tab strip with cross-fading content",
        systemImage: "rectangle.split.3x1",
        keywords: ["IMTabs", "IMTab", "IMTabsBuilder", "segmented", "underline", "switcher", "pages", "conditional", "for"],
        related: ["segmentedControl", "pageIndicator", "section", "carousel"]
    ) { TabsPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewTabs()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewTabs()
                .imCard()
        } playground: {
            TabsPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair {
                    FlatTabs()
                } card: {
                    CardTabs()
                }
            }

            ExampleGroup("Variants") {
                Example("Custom labels") { IconTabs() }
            }

            ExampleGroup("Content") {
                Example("Conditional tabs") { ConditionalTabs() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "selection", type: "Binding<Selection>",
            "The selected tab's `id`. Selection can change from a tap or from code; the underline and content respond identically. `Selection` is any `Hashable`."
        ),
        .init(
            "tabs", type: "@IMTabsBuilder [IMTab<Selection>]",
            "The tabs, in order, declared like SwiftUI views in a result builder. `if`, `if`/`else`, `switch`, and `for` work inside it, so a tab set can be conditional or built from data."
        ),
        .init("IMTab(id:)", type: "Selection", "The value matched against `selection`."),
        .init(
            "IMTab(label:)", type: "String",
            "Strip label in subheadline semibold; the strip tints it primary when selected and secondary otherwise. Omit it to use the `label:` builder."
        ),
        .init(
            "IMTab(content:)", type: "() -> some View",
            "The tab's pane. Built lazily, only while the tab is selected. With a custom label, `content:` comes first and `label:` last, like `NavigationLink`."
        ),
        .init(
            "IMTab(label:) builder", type: "() -> some View",
            "A custom strip label (a `Label`, an icon). You own its font; the strip applies the selected tint."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Supplies the surface's corner radius, the strip padding, and the motion curves."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The strip is built from buttons. VoiceOver reads each label as a button, and the active tab also carries the selected trait, so it's announced as selected."),
        .dynamicType("Labels scale with text size inside equal-width cells, so long labels wrap. Give the content a flexible height."),
        .reduceMotion("The underline repositions instantly and the content still cross-fades. No sliding."),
        .touchTarget("Each cell spans an equal share of the strip's width with `spacing.md` of vertical padding."),
    ]
}

private struct PreviewTabs: View {
    @State private var selection = "overview"

    var body: some View {
        IMTabs(selection: $selection) {
            IMTab(id: "overview", label: "Overview") {
                Text("12 tasks open, 3 due this week.")
                    .padding(IMTheme.Spacing.lg)
            }
            IMTab(id: "activity", label: "Activity") {
                Text("Ada Lovelace closed 4 tasks today.")
                    .padding(IMTheme.Spacing.lg)
            }
            IMTab(id: "files", label: "Files") {
                Text("8 files, 24 MB.")
                    .padding(IMTheme.Spacing.lg)
            }
        }
        .frame(height: 140)
    }
}

// example: Flat
private struct FlatTabs: View {
    @State private var selection = "overview"

    var body: some View {
        IMTabs(selection: $selection) {
            IMTab(id: "overview", label: "Overview") {
                Text("12 tasks open, 3 due this week.")
                    .padding(IMTheme.Spacing.lg)
            }
            IMTab(id: "activity", label: "Activity") {
                Text("Ada Lovelace closed 4 tasks today.")
                    .padding(IMTheme.Spacing.lg)
            }
            IMTab(id: "files", label: "Files") {
                Text("8 files, 24 MB.")
                    .padding(IMTheme.Spacing.lg)
            }
        }
        .frame(height: 140)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Card
private struct CardTabs: View {
    @State private var selection = "overview"

    var body: some View {
        IMTabs(selection: $selection) {
            IMTab(id: "overview", label: "Overview") {
                Text("12 tasks open, 3 due this week.")
                    .padding(IMTheme.Spacing.lg)
            }
            IMTab(id: "activity", label: "Activity") {
                Text("Ada Lovelace closed 4 tasks today.")
                    .padding(IMTheme.Spacing.lg)
            }
            IMTab(id: "files", label: "Files") {
                Text("8 files, 24 MB.")
                    .padding(IMTheme.Spacing.lg)
            }
        }
        .frame(height: 140)
        .imCard()
    }
}
// end example

// example: Custom labels
private struct IconTabs: View {
    @State private var selection = "photos"

    var body: some View {
        IMTabs(selection: $selection) {
            IMTab(id: "photos") {
                Text("248 photos")
                    .padding(IMTheme.Spacing.lg)
            } label: {
                Label("Photos", systemImage: "photo")
                    .font(.subheadline.weight(.semibold))
            }
            IMTab(id: "albums") {
                Text("12 albums")
                    .padding(IMTheme.Spacing.lg)
            } label: {
                Label("Albums", systemImage: "rectangle.stack")
                    .font(.subheadline.weight(.semibold))
            }
        }
        .frame(height: 120)
        .imCard()
    }
}
// end example

// example: Conditional tabs
private struct ConditionalTabs: View {
    @State private var selection = "posts"
    @State private var showsDrafts = true

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Toggle("Show drafts", isOn: $showsDrafts)
                .toggleStyle(.imRow)
                .imCard()

            IMTabs(selection: $selection) {
                IMTab(id: "posts", label: "Posts") {
                    Text("18 published posts.")
                        .padding(IMTheme.Spacing.lg)
                }
                IMTab(id: "replies", label: "Replies") {
                    Text("42 replies.")
                        .padding(IMTheme.Spacing.lg)
                }
                if showsDrafts {
                    IMTab(id: "drafts", label: "Drafts") {
                        Text("3 drafts waiting.")
                            .padding(IMTheme.Spacing.lg)
                    }
                }
            }
            .frame(height: 120)
            .imCard()
        }
        // Removing the selected tab: fall back to one that still exists.
        .onChange(of: showsDrafts) {
            if !showsDrafts && selection == "drafts" {
                selection = "posts"
            }
        }
    }
}
// end example

/// Tab count and label style, live.
private struct TabsPlayground: View {
    @State private var labels = Labels.text
    @State private var tabCount = 3
    @State private var selection = "overview"

    var body: some View {
        Playground {
            IMTabs(selection: $selection) {
                for tab in visibleTabs {
                    switch labels {
                    case .text:
                        IMTab(id: tab.id, label: tab.title) { pane(tab.title) }
                    case .icons:
                        IMTab(id: tab.id) { pane(tab.title) } label: { icon(tab.title, tab.symbol) }
                    }
                }
            }
            .frame(height: 110)
            .imCard()
        } controls: {
            PlaygroundRow("Tabs") {
                IMSegmentedControl(
                    selection: $tabCount,
                    options: [2, 3, 4].map { .init(label: "\($0)", value: $0) }
                )
            }
            PlaygroundRow("Labels") {
                IMSegmentedControl(
                    selection: $labels,
                    options: Labels.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "IMTabs(selection: $selection) {"
            for tab in visibleTabs {
                switch labels {
                case .text:
                    "    IMTab(id: \(tab.id.swiftLiteral), label: \(tab.title.swiftLiteral)) { … }"
                case .icons:
                    "    IMTab(id: \(tab.id.swiftLiteral)) { … } label: {"
                    "        Label(\(tab.title.swiftLiteral), systemImage: \(tab.symbol.swiftLiteral))"
                    "    }"
                }
            }
            "}"
        }
        // Dropping the selected tab: fall back to the first one.
        .onChange(of: tabCount) {
            if !visibleTabs.contains(where: { $0.id == selection }) {
                selection = Self.allTabs[0].id
            }
        }
    }

    private var visibleTabs: ArraySlice<PlaygroundTab> {
        Self.allTabs.prefix(tabCount)
    }

    private static let allTabs = [
        PlaygroundTab(id: "overview", title: "Overview", symbol: "house"),
        PlaygroundTab(id: "activity", title: "Activity", symbol: "bolt"),
        PlaygroundTab(id: "files", title: "Files", symbol: "folder"),
        PlaygroundTab(id: "members", title: "Members", symbol: "person.2"),
    ]

    private func pane(_ title: String) -> some View {
        Text(title)
            .padding(IMTheme.Spacing.lg)
    }

    private func icon(_ title: String, _ symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(.subheadline.weight(.semibold))
    }

    struct PlaygroundTab {
        let id: String
        let title: String
        let symbol: String
    }

    enum Labels: CaseIterable {
        case text, icons

        var title: String {
            switch self {
            case .text: "Text"
            case .icons: "Icons"
            }
        }
    }
}
