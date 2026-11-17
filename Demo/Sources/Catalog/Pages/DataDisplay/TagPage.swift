import SwiftUI
import iOSMtrls

struct TagPage: View {
    static let entry = ComponentEntry(
        id: "tag",
        category: .dataDisplay,
        title: "Tag",
        summary: "Capsule pill for status and category",
        systemImage: "tag",
        keywords: ["IMTag", "IMTagTint", "IMFlowLayout", "pill", "status", "label", "chip", "semantic", "wrap", "flow layout", "frosted", "frost", "IMSurfaceFill"]
    ) { TagPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewTags()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(spacing: IMTheme.Spacing.xl) {
                FrostedReleaseStatus()

                ReleaseStatus()
            }
        }
    }

}

private struct PreviewTags: View {
    var body: some View {
        let tags = Group {
            IMTag("Draft")
            IMTag("Active", systemImage: "checkmark.circle.fill", tint: .success)
            IMTag("Blocked", systemImage: "xmark.octagon.fill", tint: .destructive)
        }
        // Tags never wrap, so the row does: a column at large text sizes.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: IMTheme.Spacing.sm) { tags }
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) { tags }
        }
    }
}

private let topics = ["Payments", "Search", "Onboarding", "Mobile", "Settings", "Web"]

private struct ReleaseStatus: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Spring Launch", subtitle: "Ships Friday") {
                IMTag("Live", systemImage: "checkmark.circle.fill", tint: .success)
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Build") {
                IMTag {
                    Text("v2.4.1")
                        .monospaced()
                }
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Checkout flow", subtitle: "Payments") {
                IMTag("Delayed", systemImage: "clock", tint: .warning)
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Search index", subtitle: "Search") {
                IMTag("Failed", systemImage: "xmark", tint: .destructive)
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Welcome screens", subtitle: "Onboarding") {
                IMTag("In Review", systemImage: "eye", tint: .info)
            }
            IMDivider(inset: IMTheme.Spacing.lg)
            IMFlowLayout {
                ForEach(topics, id: \.self) { topic in
                    IMTag(topic)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imRowPadding()
        }
        .imCard()
    }
}

/// The status tags over a photo: their washes over frost, in rows of a frosted card.
private struct FrostedReleaseStatus: View {
    var body: some View {
        FrostedOverArt {
            VStack(spacing: 0) {
                IMListRow(title: "Spring Launch", subtitle: "Ships Friday") {
                    IMTag("Live", systemImage: "checkmark.circle.fill", tint: .success)
                }
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "Checkout flow", subtitle: "Payments") {
                    IMTag("Delayed", systemImage: "clock", tint: .warning)
                }
                IMDivider(inset: IMTheme.Spacing.lg)
                IMListRow(title: "Search index", subtitle: "Search") {
                    IMTag("Failed", systemImage: "xmark", tint: .destructive)
                }
                IMDivider(inset: IMTheme.Spacing.lg)
                IMFlowLayout {
                    ForEach(topics.prefix(4), id: \.self) { topic in
                        IMTag(topic)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .imRowPadding()
            }
            .imCard()
        }
    }
}
