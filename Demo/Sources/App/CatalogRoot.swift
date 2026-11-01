import SwiftUI
import iOSMtrls

/// The catalog: a searchable sidebar of every entry grouped by category, and
/// the selected page in the detail column. Collapses to a navigation stack on
/// iPhone.
///
/// Showcase entries never become the selection: picking one presents its
/// scene as a full-screen cover. A scene owns its own `NavigationStack`, and
/// a cover is a fresh presentation context where that nesting is legal; the
/// scene's own Exit tile dismisses it.
struct CatalogRoot: View {
    @State private var selection: ComponentEntry.ID?
    @State private var detailPath: [ComponentEntry] = []
    @State private var presentedScene: ComponentEntry?
    @State private var preferredColumn = NavigationSplitViewColumn.sidebar
    /// The scheme the catalog shows, which a presented scene's System
    /// appearance follows.
    @Environment(\.colorScheme) private var colorScheme

    init() {
        // Debug launch argument `-catalogEntry <id>` opens an entry directly.
        if let id = LaunchOptions.entry, let entry = CatalogRegistry.entry(id: id) {
            if entry.category == .showcase {
                _presentedScene = State(initialValue: entry)
            } else {
                _selection = State(initialValue: id)
                _preferredColumn = State(initialValue: .detail)
            }
        }
    }

    var body: some View {
        NavigationSplitView(preferredCompactColumn: $preferredColumn) {
            CatalogSidebar(selection: $selection)
        } detail: {
            NavigationStack(path: $detailPath) {
                detailRoot
                    .navigationDestination(for: ComponentEntry.self) { entry in
                        entry.page()
                    }
            }
        }
        .environment(\.openEntry, OpenEntryAction(open))
        .onChange(of: selection) {
            detailPath = []
        }
        .fullScreenCover(item: $presentedScene) { entry in
            entry.page()
                .catalogInspection(presenter: colorScheme)
        }
    }

    @ViewBuilder
    private var detailRoot: some View {
        if let selection, let entry = CatalogRegistry.entry(id: selection) {
            entry.page()
                .id(entry.id)
        } else {
            CatalogWelcome()
        }
    }

    /// Opens an entry from a Showcase row or a page's Related links.
    private func open(_ entry: ComponentEntry) {
        if entry.category == .showcase {
            presentedScene = entry
        } else {
            detailPath.append(entry)
        }
    }
}

/// The sidebar: one section per non-empty category, filtered by search.
/// Component rows are value links, so they drive the split view's selection
/// (a highlight on iPad, a push on iPhone); Showcase rows are buttons that
/// present their scene.
private struct CatalogSidebar: View {
    @Binding var selection: ComponentEntry.ID?
    @State private var query = ""
    @Environment(\.openEntry) private var openEntry

    var body: some View {
        let sections = CatalogCategory.allCases.compactMap { category in
            let entries = category.entries.filter { $0.matches(query) }
            return entries.isEmpty ? nil : (category, entries)
        }

        List(selection: $selection) {
            ForEach(sections, id: \.0) { category, entries in
                Section {
                    ForEach(entries) { entry in
                        if category == .showcase {
                            Button {
                                openEntry(entry)
                            } label: {
                                CatalogRow(entry: entry)
                            }
                        } else {
                            NavigationLink(value: entry.id) {
                                CatalogRow(entry: entry)
                            }
                        }
                    }
                } header: {
                    IMSectionHeader(category.title)
                }
            }
        }
        .overlay {
            if sections.isEmpty {
                IMEmptyState(
                    "No Results",
                    systemImage: "magnifyingglass",
                    description: "Nothing matches “\(query)”. Try a component name or an API like imPrimary."
                )
            }
        }
        .searchable(text: $query, placement: .sidebar, prompt: "Components and APIs")
        .navigationTitle("iOSMtrls")
        .toolbar {
            // On iPad every detail page carries this menu; on iPhone the
            // sidebar is a screen of its own, so it gets one too.
            if UIDevice.current.userInterfaceIdiom == .phone {
                ToolbarItem(placement: .topBarTrailing) {
                    InspectionMenu()
                }
            }
        }
    }
}

/// Sidebar row: icon, full component name, one-line summary.
private struct CatalogRow: View {
    let entry: ComponentEntry

    var body: some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title)
                        .font(.body)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text(entry.summary)
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .lineLimit(1)
                }
            } icon: {
                Image(systemName: entry.systemImage)
                    .foregroundStyle(IMTheme.Text.primary)
            }
            if entry.category == .showcase {
                Spacer(minLength: 0)
                ShowcaseGlyph()
            }
        }
        .padding(.vertical, 2)
    }
}

/// Detail placeholder when nothing is selected (iPad).
private struct CatalogWelcome: View {
    var body: some View {
        IMEmptyState(
            "iOSMtrls",
            systemImage: "square.stack.3d.up",
            description: "A SwiftUI design system for iOS. Pick a component to see it live, with its code, parameters, and accessibility notes."
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(IMTheme.Surface.page.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                InspectionMenu()
            }
        }
    }
}
