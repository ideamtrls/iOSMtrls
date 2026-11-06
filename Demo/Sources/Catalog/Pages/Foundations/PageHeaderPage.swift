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
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            IMPageHeader("Library")
                .foundationsStrip()
        } loaded: {
            // The demo screen starts below the launcher's Close Demo button.
            OverlayDemoLauncher("Open Page Header Demo") {
                ReadingListScreen()
                    .safeAreaPadding(.top, 44)
            }
        }
    }

}

private struct ReadingListScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMPageHeader {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Reading list")
                        Spacer(minLength: IMTheme.Spacing.sm)
                        Text("12")
                            .font(.title3)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
                VStack(spacing: 0) {
                    ForEach(1...12, id: \.self) { number in
                        IMListRow(title: "Article \(number)", subtitle: "\(number + 3) min")
                    }
                }
                .imCard()
            }
            .padding(IMTheme.Spacing.lg)
        }
        // The header scrolls away with the rows, so there is no bar above
        // them: soften what scrolls under the status bar.
        .imStatusBarEdge()
    }
}
