import SwiftUI
import iOSMtrls

struct TabsPage: View {
    static let entry = ComponentEntry(
        id: "tabs",
        category: .navigation,
        title: "Tabs",
        summary: "In-page tab strip with cross-fading content",
        systemImage: "rectangle.split.3x1",
        keywords: ["IMTabs", "IMTab", "IMTabsBuilder", "segmented", "underline", "switcher", "pages", "conditional", "for", "frosted", "frost", "IMSurfaceFill"]
    ) { TabsPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewTabs()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedLibraryTabs()
                LibraryTabs()
            }
        }
    }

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

private struct LibraryTabs: View {
    @State private var selection = "albums"

    var body: some View {
        IMTabs(selection: $selection) {
            IMTab(id: "photos") {
                tabRows([("Today", "36 photos"), ("Yesterday", "112 photos"), ("Last week", "100 photos")])
            } label: {
                Label("Photos", systemImage: "photo")
                    .font(.subheadline.weight(.semibold))
            }
            IMTab(id: "albums") {
                tabRows([("Lisbon", "84 photos"), ("Garden", "41 photos"), ("Favorites", "17 photos")])
            } label: {
                Label("Albums", systemImage: "rectangle.stack")
                    .font(.subheadline.weight(.semibold))
            }
            IMTab(id: "shared") {
                tabRows([("Family", "Ada Lovelace and 3 others"), ("Team offsite", "Grace Hopper")])
            } label: {
                Label("Shared", systemImage: "person.2")
                    .font(.subheadline.weight(.semibold))
            }
        }
        .frame(height: 280)
        .imCard()
    }
}

/// A tab's pane: title + detail rows with inset dividers between.
@MainActor private func tabRows(_ items: [(title: String, detail: String)]) -> some View {
    VStack(spacing: 0) {
        ForEach(items.indices, id: \.self) { index in
            if index > 0 {
                IMDivider(inset: IMTheme.Spacing.lg)
            }
            IMListRow(title: items[index].title, subtitle: items[index].detail, showsChevron: true)
        }
        Spacer(minLength: 0)
    }
}

/// The library tabs over a photo: the strip and content on one frosted
/// surface, the chosen tab underlined.
private struct FrostedLibraryTabs: View {
    @State private var selection = "albums"

    var body: some View {
        FrostedOverArt {
            IMTabs(selection: $selection) {
                IMTab(id: "photos") {
                    tabRows([("Today", "36 photos"), ("Yesterday", "112 photos")])
                } label: {
                    Label("Photos", systemImage: "photo")
                        .font(.subheadline.weight(.semibold))
                }
                IMTab(id: "albums") {
                    tabRows([("Lisbon", "84 photos"), ("Garden", "41 photos")])
                } label: {
                    Label("Albums", systemImage: "rectangle.stack")
                        .font(.subheadline.weight(.semibold))
                }
                IMTab(id: "shared") {
                    tabRows([("Family", "Ada Lovelace and 3 others")])
                } label: {
                    Label("Shared", systemImage: "person.2")
                        .font(.subheadline.weight(.semibold))
                }
            }
            .frame(height: 200)
            .imCard()
        }
    }
}
