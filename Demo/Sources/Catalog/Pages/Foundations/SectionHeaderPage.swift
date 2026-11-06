import SwiftUI
import iOSMtrls

struct SectionHeaderPage: View {
    static let entry = ComponentEntry(
        id: "sectionHeader",
        category: .foundations,
        title: "Section Header",
        summary: "Sentence-case label for a group",
        systemImage: "textformat.abc",
        keywords: ["IMSectionHeader", "IMSectionHeaderStringLabel", "label", "group title", "callout", "typography", "imElevation"]
    ) { SectionHeaderPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed, loadedLayout: .fullBleed) {
            IMSectionHeader("Recents")
                .foundationsStrip()
        } loaded: {
            LibrarySettings()
        }
    }

}

/// A flat settings strip: a custom-content header with a trailing count
/// over two rows, then a string header over a toggle row.
private struct LibrarySettings: View {
    @State private var allowsAlerts = true

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMSectionHeader {
                HStack {
                    Label("Playlists", systemImage: "music.note.list")
                    Spacer()
                    Text("12")
                }
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            VStack(spacing: 0) {
                IMListRow(title: "Morning Light", subtitle: "18 songs", showsChevron: true)
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "Harbor Walk", subtitle: "9 songs", showsChevron: true)
            }

            IMSectionHeader("Notifications")
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.top, IMTheme.Spacing.lg)
            Toggle("Allow Alerts", isOn: $allowsAlerts)
                .toggleStyle(.imRow)
        }
        .padding(.vertical, IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IMTheme.Surface.primary)
    }
}
