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
