import SwiftUI
import iOSMtrls

struct TabsPage: View {
    static let entry = ComponentEntry(
        id: "tabs",
        category: .navigation,
        title: "Tabs",
        summary: "In-page tab strip with cross-fading content",
        systemImage: "rectangle.split.3x1",
        keywords: ["IMTabs", "IMTab", "IMTabsBuilder", "segmented", "underline", "switcher", "pages"],
        related: ["segmentedControl", "pageIndicator", "section", "carousel"]
    ) { TabsPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            ProfileTabs()
        } playground: {
            TabsPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Text labels") { ProfileTabs() }
                Example("Custom labels") { IconTabs() }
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
            "The tabs, in order, declared like SwiftUI views in a result builder."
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
        .voiceOver("The strip is built from buttons. VoiceOver reads each label as a button and doesn't announce which tab is selected, so give labels distinct names."),
        .dynamicType("Labels scale with text size inside equal-width cells, so long labels wrap. Give the content a flexible height."),
        .reduceMotion("The underline repositions instantly and the content still cross-fades. No sliding."),
        .touchTarget("Each cell spans an equal share of the strip's width with `spacing.md` of vertical padding."),
    ]
}

// example: Text labels
private struct ProfileTabs: View {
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
    }
}
// end example

/// Label style, live.
private struct TabsPlayground: View {
    @State private var labels = Labels.text
    @State private var selection = "overview"

    var body: some View {
        Playground {
            switch labels {
            case .text:
                IMTabs(selection: $selection) {
                    IMTab(id: "overview", label: "Overview") { pane("Overview") }
                    IMTab(id: "activity", label: "Activity") { pane("Activity") }
                    IMTab(id: "files", label: "Files") { pane("Files") }
                }
                .frame(height: 110)
            case .icons:
                IMTabs(selection: $selection) {
                    IMTab(id: "overview") { pane("Overview") } label: { icon("Overview", "house") }
                    IMTab(id: "activity") { pane("Activity") } label: { icon("Activity", "bolt") }
                    IMTab(id: "files") { pane("Files") } label: { icon("Files", "folder") }
                }
                .frame(height: 110)
            }
        } controls: {
            PlaygroundRow("Labels") {
                IMSegmentedControl(
                    selection: $labels,
                    options: Labels.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "IMTabs(selection: $selection) {"
            switch labels {
            case .text:
                "    IMTab(id: \"overview\", label: \"Overview\") { … }"
                "    IMTab(id: \"activity\", label: \"Activity\") { … }"
                "    IMTab(id: \"files\", label: \"Files\") { … }"
            case .icons:
                "    IMTab(id: \"overview\") { … } label: {"
                "        Label(\"Overview\", systemImage: \"house\")"
                "    }"
                "    IMTab(id: \"activity\") { … } label: {"
                "        Label(\"Activity\", systemImage: \"bolt\")"
                "    }"
                "    IMTab(id: \"files\") { … } label: {"
                "        Label(\"Files\", systemImage: \"folder\")"
                "    }"
            }
            "}"
        }
    }

    private func pane(_ title: String) -> some View {
        Text(title)
            .padding(IMTheme.Spacing.lg)
    }

    private func icon(_ title: String, _ symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(.subheadline.weight(.semibold))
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
