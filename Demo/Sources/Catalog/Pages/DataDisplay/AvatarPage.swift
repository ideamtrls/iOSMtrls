import SwiftUI
import iOSMtrls

struct AvatarPage: View {
    static let entry = ComponentEntry(
        id: "avatar",
        category: .dataDisplay,
        title: "Avatar",
        summary: "Profile image with an initials fallback",
        systemImage: "person.crop.circle",
        keywords: ["IMAvatar", "profile", "initials", "user", "photo", "circle", "square"]
    ) { AvatarPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewAvatars()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            WorkspaceMembers()
        }
    }

}

private func photoURL(seed: String) -> URL? {
    URL(string: "https://picsum.photos/seed/\(seed)/200")
}

private struct PreviewAvatars: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMAvatar(url: photoURL(seed: "ada"), name: "Ada Lovelace", size: .lg)
            IMAvatar(url: nil, name: "Grace Hopper", size: .lg)
            IMAvatar(url: nil, name: "Alan Turing", size: .lg)
        }
    }
}

private struct WorkspaceMembers: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Apollo Guidance", subtitle: "Workspace · 4 members", leading: {
                IMAvatar(url: nil, name: "Apollo Guidance", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.md))
            })
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Ada Lovelace", subtitle: "Owner", leading: {
                IMAvatar(url: photoURL(seed: "ada"), name: "Ada Lovelace")
            })
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Katherine Johnson", subtitle: "Flight dynamics", leading: {
                IMAvatar(url: nil, name: "Katherine Johnson")
                    .imBadge(count: 2)
            })
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Margaret Heafield Hamilton", subtitle: "Software lead", leading: {
                IMAvatar(url: nil, name: "Margaret Heafield Hamilton")
            })
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Invite pending", subtitle: "Sent yesterday", leading: {
                IMAvatar(url: nil)
                    .accessibilityHidden(true)
            })
        }
        .imCard()
    }
}
