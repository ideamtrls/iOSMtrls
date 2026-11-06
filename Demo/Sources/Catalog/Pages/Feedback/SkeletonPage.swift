import SwiftUI
import iOSMtrls

struct SkeletonPage: View {
    static let entry = ComponentEntry(
        id: "skeleton",
        category: .feedback,
        title: "Skeleton",
        summary: "Shimmering placeholders while content loads",
        systemImage: "text.alignleft",
        keywords: ["IMSkeleton", "imShimmer", "redacted", "placeholder", "shimmer", "loading", "skeleton screen"]
    ) { SkeletonPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewSkeleton()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                ContactRow(contact: .sample)
                    .redacted(reason: .placeholder)
                    .imShimmer()
                IMSkeleton.rect(height: 160, cornerRadius: IMTheme.Radius.md)
                IMSkeleton.text(lines: 3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: .imBlock)
        }
    }

}

private struct Contact {
    let name: String
    let role: String

    static let sample = Contact(name: "Ada Lovelace", role: "Mathematician and writer")
}

private struct ContactRow: View {
    let contact: Contact

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMAvatar(url: nil, name: contact.name)
            VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                Text(contact.name)
                    .font(.headline)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(contact.role)
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}

private struct PreviewSkeleton: View {
    var body: some View {
        ContactRow(contact: .sample)
            .redacted(reason: .placeholder)
            .imShimmer()
    }
}
