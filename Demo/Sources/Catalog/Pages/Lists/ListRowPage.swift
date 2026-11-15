import SwiftUI
import iOSMtrls

struct ListRowPage: View {
    static let entry = ComponentEntry(
        id: "listRow",
        category: .lists,
        title: "List Row",
        summary: "Flat full-width row with leading and trailing slots",
        systemImage: "rectangle.grid.1x2",
        keywords: ["IMListRow", "IMListRowStringLabel", "row", "cell", "isSelected", "showsChevron", "title", "subtitle", "frosted", "frost", "IMSurfaceFill"]
    ) { ListRowPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewRows()
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedAccountRows()

                ListRowSettings()
            }
        }
    }

}

private struct PreviewRows: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true, leading: {
                Image(systemName: "bell.fill")
                    .foregroundStyle(IMTheme.Semantic.destructive)
                    .frame(width: 28)
            })
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true, leading: {
                Image(systemName: "internaldrive.fill")
                    .foregroundStyle(IMTheme.Semantic.info)
                    .frame(width: 28)
            })
        }
    }
}

private enum Plan: String, CaseIterable {
    case standard = "Standard"
    case plus = "Plus"
    case team = "Team"

    var detail: String {
        switch self {
        case .standard: "Free for everyone"
        case .plus: "Unlimited projects"
        case .team: "Shared workspaces"
        }
    }
}

private struct ListRowSettings: View {
    @State private var plan = Plan.plus

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            VStack(spacing: 0) {
                IMListRow(title: "Ada Lovelace", subtitle: "ada@example.com", showsChevron: true, leading: {
                    Image(systemName: "person.crop.circle.fill")
                        .foregroundStyle(IMTheme.Semantic.info)
                        .frame(width: 28)
                })
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true, leading: {
                    Image(systemName: "internaldrive.fill")
                        .foregroundStyle(IMTheme.Semantic.warning)
                        .frame(width: 28)
                }, trailing: {
                    IMTag("82% full", tint: .warning)
                })
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "About", showsChevron: true)
            }
            .imCard()

            VStack(spacing: 0) {
                ForEach(Plan.allCases, id: \.self) { option in
                    Button {
                        plan = option
                    } label: {
                        IMListRow(title: option.rawValue, subtitle: option.detail, isSelected: option == plan)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(option == plan ? .isSelected : [])
                    if option != Plan.allCases.last {
                        IMDivider(inset: IMTheme.Spacing.lg)
                    }
                }
            }
            .imCard()
        }
    }
}

/// Account rows over a photo: frosted rows in a frosted card, a tag over the frost.
private struct FrostedAccountRows: View {
    var body: some View {
        FrostedOverArt {
            VStack(spacing: 0) {
                IMListRow(title: "Ada Lovelace", subtitle: "ada@example.com", showsChevron: true, leading: {
                    Image(systemName: "person.crop.circle.fill")
                        .foregroundStyle(IMTheme.Semantic.info)
                        .frame(width: 28)
                })
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true, leading: {
                    Image(systemName: "internaldrive.fill")
                        .foregroundStyle(IMTheme.Semantic.warning)
                        .frame(width: 28)
                }, trailing: {
                    IMTag("82% full", tint: .warning)
                })
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "About", showsChevron: true)
            }
            .imCard()
        }
    }
}
