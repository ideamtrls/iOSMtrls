import SwiftUI
import iOSMtrls

struct PageHeaderPage: View {
    static let entry = ComponentEntry(
        id: "pageHeader",
        category: .foundations,
        title: "Page Header",
        summary: "Large screen title with a legibility shadow",
        systemImage: "textformat.size.larger",
        keywords: ["IMPageHeader", "title", "heading", "screen title", "imElevation", "imStatusBarEdge", "status bar", "scroll edge"]
    ) { PageHeaderPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed, loadedLayout: .fill) {
            IMPageHeader("Library")
                .foundationsStrip()
        } loaded: {
            ReadingList()
        }
    }

}

/// The top of a reading list screen: the header, with the list's count
/// trailing, over the first of its rows.
private struct ReadingList: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMPageHeader {
                HStack(alignment: .firstTextBaseline) {
                    Text("Reading list")
                    Spacer(minLength: IMTheme.Spacing.sm)
                    Text("12")
                        .font(.title3)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            VStack(spacing: 0) {
                ForEach(1...4, id: \.self) { number in
                    if number > 1 {
                        IMDivider(inset: IMTheme.Spacing.lg)
                    }
                    IMListRow(title: "Article \(number)", subtitle: "\(number + 3) min")
                }
            }
        }
        .padding(.top, IMTheme.Spacing.lg)
    }
}
