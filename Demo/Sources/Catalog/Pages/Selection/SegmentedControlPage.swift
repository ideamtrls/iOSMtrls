import SwiftUI
import iOSMtrls

struct SegmentedControlPage: View {
    static let entry = ComponentEntry(
        id: "segmentedControl",
        category: .selection,
        title: "Segmented Control",
        summary: "Pick one of a few short options",
        systemImage: "rectangle.split.3x1",
        keywords: ["IMSegmentedControl", "Picker", "segmented", "filter", "range", "toggle", "frosted", "frost", "IMSurfaceFill"]
    ) { SegmentedControlPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            RangePicker()
                .padding(.horizontal, IMTheme.Spacing.lg)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedDocumentsFilter()

                DocumentsFilter()
            }
        }
    }

}

private struct RangePicker: View {
    @State private var range = "week"

    var body: some View {
        IMSegmentedControl(
            selection: $range,
            options: [
                .init(label: "Day", value: "day"),
                .init(label: "Week", value: "week"),
                .init(label: "Month", value: "month"),
            ]
        )
    }
}

private enum DocumentScope: String, CaseIterable {
    case mine = "Mine"
    case shared = "Shared"
    case archived = "Archived"
}

private struct Document: Identifiable {
    let id: String
    let detail: String
    let scope: DocumentScope
}

private let documents = [
    Document(id: "Trip to Lisbon", detail: "Edited today", scope: .mine),
    Document(id: "Reading list", detail: "Edited yesterday", scope: .mine),
    Document(id: "Garden plan", detail: "Edited Monday", scope: .mine),
    Document(id: "Team offsite", detail: "Shared by Ada Lovelace", scope: .shared),
    Document(id: "Launch checklist", detail: "Shared by Grace Hopper", scope: .shared),
    Document(id: "2025 taxes", detail: "Archived in March", scope: .archived),
]

private struct DocumentsFilter: View {
    @State private var scope = DocumentScope.mine

    private var shown: [Document] { documents.filter { $0.scope == scope } }

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            IMSegmentedControl(
                selection: $scope,
                options: DocumentScope.allCases.map { .init(label: $0.rawValue, value: $0) }
            )
            VStack(spacing: 0) {
                ForEach(shown) { document in
                    if document.id != shown.first?.id {
                        IMDivider(inset: IMTheme.Spacing.lg)
                    }
                    IMListRow(title: document.id, subtitle: document.detail, showsChevron: true)
                }
            }
            .imCard()
        }
    }
}

/// The scope control over a photo: a frosted track, the chosen segment in the accent.
private struct FrostedDocumentsFilter: View {
    @State private var scope = DocumentScope.shared

    var body: some View {
        FrostedOverArt {
            IMSegmentedControl(
                selection: $scope,
                options: DocumentScope.allCases.map { .init(label: $0.rawValue, value: $0) }
            )
            .padding(.vertical, IMTheme.Spacing.xl)
        }
    }
}
