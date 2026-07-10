import SwiftUI
import iOSMtrls

/// The Alerts view: a standalone scene view (not a panel) of notification
/// rows with unread dot badges. Swapped in for the feed by SocialScene; you
/// return to the feed through the FAB action menu, so it carries no back button.
struct SocialNotificationsView: View {
    let model: SocialModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                header
                    .padding(.horizontal, IMTheme.Spacing.lg)
                rows
            }
            .padding(.vertical, IMTheme.Spacing.lg)
        }
    }

    private var header: some View {
        // IMPageHeader already fills the width leading-aligned, so no HStack +
        // Spacer wrapper is needed.
        IMPageHeader("Alerts")
    }

    private var rows: some View {
        VStack(spacing: 0) {
            ForEach(model.notifications, id: \.id) { notification in
                let actor = model.user(notification.actorID)
                Button {
                    model.open(notification)
                } label: {
                    IMListRow(leading: {
                        if notification.isRead {
                            IMAvatar(url: actor.avatarURL, initials: actor.initials, size: .sm)
                        } else {
                            IMAvatar(url: actor.avatarURL, initials: actor.initials, size: .sm)
                                .imBadge(tint: IMTheme.Semantic.info)
                        }
                    }, trailing: {
                        Image(systemName: notification.kind.systemImage)
                            .font(.footnote)
                            .foregroundStyle(IMTheme.Icon.muted)
                    }, content: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(actor.name) \(notification.kind.verb)")
                                .font(.footnote.weight(notification.isRead ? .regular : .semibold))
                                .foregroundStyle(IMTheme.Text.primary)
                            Text(notification.timestamp)
                                .font(.caption2)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    })
                }
                .buttonStyle(.plain)
            }
        }
    }
}
