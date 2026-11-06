import SwiftUI
import iOSMtrls

struct BadgePage: View {
    static let entry = ComponentEntry(
        id: "badge",
        category: .dataDisplay,
        title: "Badge",
        summary: "Notification dot or count on a corner",
        systemImage: "bell.badge",
        keywords: ["imBadge", "IMBadge", "notification", "unread", "count", "dot", "pip"]
    ) { BadgePage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewBadges()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            BadgedTabBar()
        }
    }

}

private struct PreviewBadges: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.xl) {
            bell.imBadge()
            bell.imBadge(count: 5)
            bell.imBadge(count: 128)
        }
    }

    private var bell: some View {
        Image(systemName: "bell")
            .font(.title)
    }
}

private struct BadgedTabBar: View {
    var body: some View {
        HStack(alignment: .top, spacing: IMTheme.Spacing.sm) {
            tab("Home") {
                Image(systemName: "house")
                    .font(.title2)
            }
            tab("Alerts") {
                Image(systemName: "bell")
                    .font(.title2)
                    .imBadge()
            }
            tab("Inbox") {
                Image(systemName: "envelope")
                    .font(.title2)
                    .imBadge(count: 7)
            }
            tab("Updates") {
                Image(systemName: "tray")
                    .font(.title2)
                    .imBadge(count: 128, tint: IMTheme.Semantic.info)
            }
            tab("Profile") {
                IMAvatar(url: nil, name: "Grace Hopper", size: .sm)
                    .imBadge(tint: IMTheme.Semantic.success)
            }
        }
        .imCard(padding: .imBlock)
    }

    private func tab(_ title: String, @ViewBuilder glyph: () -> some View) -> some View {
        VStack(spacing: IMTheme.Spacing.xs) {
            glyph()
                .frame(height: IMAvatar.Size.sm.diameter)
            Text(title)
                .font(.caption2)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
