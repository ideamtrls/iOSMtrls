import SwiftUI
import iOSMtrls

struct PanelPage: View {
    static let entry = ComponentEntry(
        id: "panel",
        category: .navigation,
        title: "Panel",
        summary: "Styled native push with an iOSMtrls title bar",
        systemImage: "rectangle.portrait.and.arrow.right",
        keywords: ["imPanel", "imPanelChrome", "imArtPanelChrome", "navigationDestination", "push", "NavigationStack", "detail", "back", "art", "album"],
        related: ["toolbarButton", "sheet", "artBackdrop", "socialScene", "musicScene"]
    ) { PanelPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            // A small app of its own: a root screen, and the panels it pushes.
            // The catalog page is itself a pushed panel, so a push demoed
            // inline would look like the page it came from.
            OverlayDemoLauncher("Open Panel Demo") { ProjectsScreen() }
        } examples: {
            ExampleGroup("Variants") {
                Example("Over art") { AlbumLink() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "item", type: "Binding<Item?>",
            "`Item: Hashable`. Setting it non-nil pushes the panel; the back chip and the system swipe-back set it back to `nil`. Preferred form: the item is captured at presentation, so the content can't blank out mid-pop."
        ),
        .init(
            "isPresented", type: "Binding<Bool>",
            "Alternative to `item:` for panels with no value to carry. The back chip and swipe-back set it to `false`."
        ),
        .init(
            "title", type: "String or (Item) -> String",
            "Centered headline in the title bar. A plain string for `isPresented:`, a closure over the captured item for `item:`."
        ),
        .init(
            "trailing", type: "() -> some View or (Item) -> some View", default: "EmptyView",
            "Optional accessory in the title bar, sized to the 36 pt back chip so it aligns. Pass an `IMToolbarButton`. Precedes `content:`."
        ),
        .init(
            "content", type: "() -> some View or (Item) -> some View",
            "The pushed screen, built lazily. Escaping."
        ),
        .init(
            ".imPanelChrome(title:)", type: "String",
            "The same chrome without the presentation sugar, for your own `NavigationLink` or `navigationDestination`. Also takes a `trailing:` builder. A scroll view in the destination starts below the bar and scrolls softly under it, blurring and fading under the bar and the status bar together."
        ),
        .init(
            ".imArtPanelChrome(title:subtitle:isScrolled:)", type: "some View",
            "Chrome for a destination over an `imArtBackdrop()`: the back chip, then the title over the subtitle in white art text, leading and one line each. It hides the system's top scroll edge; its strip takes that role."
        ),
        .init(
            "title", type: "String?", default: "nil",
            "Art chrome only: the title, in title 3 bold, read as a heading. `nil` leaves the back chip alone in the bar."
        ),
        .init(
            "subtitle", type: "String?", default: "nil",
            "Art chrome only: a line under the title, in footnote medium."
        ),
        .init(
            "isScrolled", type: "Bool",
            "Art chrome only: while `true`, a dark frosted strip fades in behind the bar and the status bar so the white text stays legible over content scrolling beneath. Derive it from your scroll view."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The back chip reads “Back” as a button and runs the same dismiss the system back button does. The `imPanelChrome` title is plain text rather than a header, so name the screen in your content too. The `imArtPanelChrome` title is a header, and its strip is hidden from VoiceOver."),
        .dynamicType("The titles scale with text size; the 36 pt chips stay fixed. The art chrome's title and subtitle stay one line each and truncate at the tail."),
        .reduceMotion("The push, pop, and interactive edge-swipe back are all native system motion and follow the system Reduce Motion setting. The art chrome's strip fades in and out, and appears instantly under Reduce Motion."),
        .touchTarget("The back chip draws a 36 pt circle and takes taps across 44 × 44 pt. The system edge-swipe back works too."),
    ]
}

private struct Project: Hashable, Identifiable {
    let id: Int
    let name: String
    let summary: String
    let tasks: [String]

    static let all = [
        Project(id: 1, name: "Atlas", summary: "3 tasks open, 1 due this week", tasks: ["Draft the launch plan", "Review the beta cutlist", "Book the venue"]),
        Project(id: 2, name: "Beacon", summary: "2 tasks open, none due", tasks: ["Sketch the onboarding", "Pick a typeface"]),
        Project(id: 3, name: "Cinder", summary: "1 task open, due today", tasks: ["Send the final invoice"]),
    ]
}

private struct ProjectsScreen: View {
    @State private var selected: Project?
    @State private var showsSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    IMPageHeader("Projects")
                        .padding(.horizontal, IMTheme.Spacing.lg)
                    VStack(spacing: 0) {
                        ForEach(Project.all) { project in
                            Button {
                                selected = project
                            } label: {
                                IMListRow(title: project.name, subtitle: project.summary, showsChevron: true)
                            }
                            .buttonStyle(.plain)
                            if project.id != Project.all.last?.id {
                                IMDivider(inset: IMTheme.Spacing.lg)
                            }
                        }
                    }
                    .imCard()
                    .padding(.horizontal, IMTheme.Spacing.lg)
                    Button("Settings") { showsSettings = true }
                        .buttonStyle(.imSecondary)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                }
                .padding(.vertical, IMTheme.Spacing.lg)
            }
            .background(IMTheme.Surface.page)
            .toolbar(.hidden, for: .navigationBar)
            // Pushed by an item: the title and the accessory read the project.
            .imPanel(item: $selected) { project in
                project.name
            } trailing: { _ in
                IMToolbarButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
            } content: { project in
                ProjectDetail(project: project)
            }
            // Pushed by a flag, for a panel with no value to carry.
            .imPanel(isPresented: $showsSettings, title: "Settings") {
                SettingsDetail()
            }
        }
        // The demo screen starts below the launcher's Close Demo button.
        // Padding, not safe-area padding: the stack's bars ignore that.
        .padding(.top, 44)
    }
}

private struct ProjectDetail: View {
    let project: Project

    var body: some View {
        ScrollView {
            IMSection("Open tasks", footer: project.summary, style: .rows) {
                ForEach(project.tasks, id: \.self) { task in
                    IMListRow(title: task)
                }
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
    }
}

private struct SettingsDetail: View {
    var body: some View {
        ScrollView {
            IMSection("Notifications", style: .rows) {
                Toggle("Due dates", isOn: .constant(true))
                    .toggleStyle(.imRow)
                Toggle("Comments", isOn: .constant(false))
                    .toggleStyle(.imRow)
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
    }
}

private struct AlbumLink: View {
    @State private var showsAlbum = false

    var body: some View {
        Button("Open Album") {
            showsAlbum = true
        }
        .buttonStyle(.imSecondary)
        .navigationDestination(isPresented: $showsAlbum) {
            AlbumScreen()
        }
    }
}

private struct AlbumScreen: View {
    @State private var isScrolled = false
    private let cover = URL(string: "https://picsum.photos/seed/cobalt/600")

    var body: some View {
        ZStack {
            IMRemoteImage(url: cover, cornerRadius: 0)
                .imArtBackdrop()

            ScrollView {
                VStack(spacing: IMTheme.Spacing.md) {
                    IMRemoteImage(url: cover, cornerRadius: IMTheme.Radius.lg)
                        .aspectRatio(1, contentMode: .fit)
                        .imElevation(.low)
                    Toggle("Scrolled", isOn: $isScrolled)
                        .toggleStyle(.imRow)
                        .imCard()
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.md)
            }
        }
        .imArtPanelChrome(
            title: "Cobalt",
            subtitle: "Field Notes · 9 songs · 38 min",
            isScrolled: isScrolled
        )
    }
}

private func share() {}
