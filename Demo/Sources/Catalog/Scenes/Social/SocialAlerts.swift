import SwiftUI
import iOSMtrls

/// The alerts: the All / Mentions control over the alert rows, each swiped
/// left to mark it read or unread, or to mute its sender. As the root view
/// (the FAB's Alerts tile swaps it in for the feed) it carries the page
/// header and no back button; as a panel (`isPanel`, pushed by the feed's
/// bell) the panel chrome titles it, Back returns to the feed, and it brings
/// the scene's backdrop.
struct SocialAlertsView: View {
    @Bindable var model: SocialModel
    var isPanel = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                if !isPanel {
                    IMPageHeader { Text("Alerts").foregroundStyle(IMTheme.Text.primary) }
                        .padding(.horizontal, IMTheme.Spacing.lg)
                }
                IMSegmentedControl(
                    selection: $model.alertFilter,
                    options: SocialAlertFilter.allCases.map { .init(label: $0.title, value: $0) }
                )
                .padding(.horizontal, IMTheme.Spacing.lg)

                if model.shownNotifications.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 0) {
                        ForEach(model.shownNotifications) { notification in
                            SocialAlertRow(notification: notification, model: model)
                        }
                    }
                    .socialCard(padding: EdgeInsets())
                    .padding(.horizontal, IMTheme.Spacing.lg)
                }
            }
            .padding(.top, isPanel ? IMTheme.Spacing.md : IMTheme.Spacing.lg)
            .padding(.bottom, socialFabClearance)
        }
        .modifier(AlertsSurface(isPanel: isPanel))
    }

    @ViewBuilder
    private var emptyState: some View {
        switch model.alertFilter {
        case .all:
            IMEmptyState(
                "No alerts",
                systemImage: "bell",
                description: "Likes, replies, and new followers show up here."
            )
        case .mentions:
            IMEmptyState(
                "No mentions",
                systemImage: "at",
                description: "When someone mentions or replies to you, it shows up here."
            )
        }
    }
}

/// A root view softens what scrolls under the status bar; a panel lets its
/// bar do that and brings the backdrop the root content would have given it.
private struct AlertsSurface: ViewModifier {
    let isPanel: Bool

    func body(content: Content) -> some View {
        if isPanel {
            // The panel chrome is transparent, so the backdrop runs up behind
            // the bar.
            content.background { SocialBackdrop() }
        } else {
            content.imStatusBarEdge()
        }
    }
}

/// One alert: the sender's avatar (badged while unread), what they did over
/// when, and the kind's glyph. A tap opens it; the swipe tray marks it read
/// or unread and mutes the sender, with Mute at the edge.
private struct SocialAlertRow: View {
    let notification: SocialNotification
    let model: SocialModel

    private var actor: SocialUser { model.user(notification.actorID) }

    var body: some View {
        IMSwipeableRow(actions: actions) {
            Button {
                model.open(notification)
            } label: {
                IMListRow(leading: {
                    avatar
                }, trailing: {
                    Image(systemName: notification.kind.systemImage)
                        .font(.footnote)
                        .foregroundStyle(IMTheme.Icon.muted)
                        .accessibilityHidden(true)
                }, content: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(actor.name) \(notification.kind.verb)")
                            .font(.subheadline.weight(notification.isRead ? .regular : .semibold))
                            .foregroundStyle(IMTheme.Text.primary)
                        Text(detail)
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                            .lineLimit(2)
                    }
                })
            }
            .buttonStyle(.plain)
            .accessibilityValue(notification.isRead ? "" : "Unread")
        }
    }

    private var actions: [IMSwipeAction] {
        [
            IMSwipeAction(
                notification.isRead ? "Mark Unread" : "Mark Read",
                systemImage: notification.isRead ? "envelope.badge" : "envelope.open",
                tint: IMTheme.Semantic.info
            ) {
                model.toggleRead(notification.id)
            },
            IMSwipeAction("Mute", systemImage: "speaker.slash") {
                model.mute(notification.actorID)
            }
        ]
    }

    private var avatar: some View {
        let avatar = IMAvatar(url: actor.avatarURL, name: actor.name, size: .sm)
        return Group {
            if notification.isRead {
                avatar
            } else {
                avatar.imBadge(tint: IMTheme.Semantic.info)
            }
        }
        .accessibilityHidden(true)
    }

    /// "1h", or "1h · “Keen to read the chess section…”" with a snippet.
    private var detail: String {
        guard let snippet = notification.snippet else { return notification.timestamp }
        return "\(notification.timestamp) · “\(snippet)”"
    }
}
