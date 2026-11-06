import SwiftUI
import iOSMtrls

struct PanelPage: View {
    static let entry = ComponentEntry(
        id: "panel",
        category: .navigation,
        title: "Panel",
        summary: "Styled native push with an iOSMtrls title bar",
        systemImage: "rectangle.portrait.and.arrow.right",
        keywords: ["imPanel", "imPanelChrome", "imArtPanelChrome", "navigationDestination", "push", "NavigationStack", "detail", "back", "art", "album"]
    ) { PanelPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            // Each row pushes its project's panel on the catalog's own stack.
            ProjectList()
        } loaded: {
            // Pushes on the catalog's own stack too: over art, the panel
            // reads as its own screen.
            AlbumLink()
        }
    }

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

/// Projects as rows; a row pushes its project's panel, titled by the item,
/// with a Share accessory.
private struct ProjectList: View {
    @State private var selected: Project?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Project.all) { project in
                Button {
                    selected = project
                } label: {
                    IMListRow(title: project.name, subtitle: project.summary, showsChevron: true)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if project.id != Project.all.last?.id {
                    IMDivider(inset: IMTheme.Spacing.lg)
                }
            }
        }
        .imCard()
        .imPanel(item: $selected) { project in
            project.name
        } trailing: { _ in
            IMToolbarButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
        } content: { project in
            ProjectDetail(project: project)
        }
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

private let albumCover = catalogPhoto("cobalt", 600)

private let albumTracks: [(title: String, length: String)] = [
    ("Low Tide", "4:12"), ("Cobalt", "3:48"), ("Salt Roads", "5:01"),
    ("Paper Moon", "3:26"), ("Northbound", "4:40"), ("Glasswork", "3:55"),
    ("Small Hours", "4:18"), ("Undertow", "5:22"), ("Field Notes", "3:59"),
]

/// The album as a row that pushes its art-backed page.
private struct AlbumLink: View {
    @State private var showsAlbum = false

    var body: some View {
        Button {
            showsAlbum = true
        } label: {
            IMListRow(title: "Cobalt", subtitle: "Field Notes · 9 songs", showsChevron: true, leading: {
                IMRemoteImage(url: albumCover, size: 44, cornerRadius: IMTheme.Radius.sm)
            })
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .imCard()
        .navigationDestination(isPresented: $showsAlbum) {
            AlbumScreen()
        }
    }
}

private struct AlbumScreen: View {
    @State private var isScrolled = false

    var body: some View {
        ZStack {
            IMRemoteImage(url: albumCover, cornerRadius: 0)
                .imArtBackdrop()

            ScrollView {
                VStack(spacing: IMTheme.Spacing.md) {
                    IMRemoteImage(url: albumCover, cornerRadius: IMTheme.Radius.lg)
                        .aspectRatio(1, contentMode: .fit)
                        .imElevation(.low)
                    VStack(spacing: 0) {
                        ForEach(albumTracks.indices, id: \.self) { index in
                            if index > 0 {
                                IMDivider(inset: IMTheme.Spacing.lg)
                            }
                            LabeledContent(albumTracks[index].title, value: albumTracks[index].length)
                                .labeledContentStyle(.imRow)
                        }
                    }
                    .imCard()
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.md)
            }
            // The strip comes in once the cover reaches the bar.
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > IMTheme.Spacing.md
            } action: { _, scrolled in
                isScrolled = scrolled
            }
        }
        .imArtPanelChrome(
            title: "Cobalt",
            subtitle: "Field Notes · 9 songs · 38 min",
            isScrolled: isScrolled
        )
        // The clock reads over the saturated art in light mode too.
        .background { LightStatusBar() }
    }
}

private func share() {}
