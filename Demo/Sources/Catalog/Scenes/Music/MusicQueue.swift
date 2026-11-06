import SwiftUI
import iOSMtrls

/// The Queue sheet's content, under the sheet's own "Queue" title: one plain
/// list, the playing song first, then up next in play order. Each row is a
/// cover, the title and the album. The playing row sits above up next's
/// IMReorderableRowList, outside it, so it never drags or swipes; up next
/// reorders by press and hold and drag, and a swipe removes a row. With
/// nothing up next, the playing row stands alone. Edits don't toast: the
/// list shows the change.
struct MusicQueueSheet: View {
    @Bindable var model: MusicModel

    var body: some View {
        let upNext = model.upNext

        VStack(spacing: 0) {
            if let track = model.currentTrack {
                nowPlayingRow(track)
            }
            IMReorderableRowList($model.upNext, actions: { entry in
                [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
                    model.removeFromQueue(entry.id)
                }]
            }) { entry in
                upNextRow(entry, at: upNext.firstIndex(of: entry), of: upNext.count)
            }
        }
        .lineLimit(1)
        .imCard()
        .padding(.horizontal, IMTheme.Spacing.lg)
        .padding(.bottom, IMTheme.Spacing.lg)
    }

    // MARK: - Rows

    /// The playing song: its title in the now-playing tint, and the speaker
    /// mark trailing. The content slot restates the row's stock label
    /// (`rowTitle` over a secondary caption, 2 pt apart), whose title is
    /// always primary, so its text sets like the rows under it.
    private func nowPlayingRow(_ track: MusicTrack) -> some View {
        IMListRow(
            leading: { MusicThumb(url: track.coverURL, cover: model.cover(track.albumID)) },
            trailing: { MusicSpeakerMark() },
            content: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(IMTheme.Typography.rowTitle)
                        .foregroundStyle(musicNowPlayingTint)
                    if let album = model.currentAlbum {
                        Text(album.title)
                            .font(IMTheme.Typography.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
            }
        )
        .accessibilityElement(children: .combine)
        .accessibilityValue("Now playing")
    }

    /// An up-next song. Dragging is out of VoiceOver's reach, so the row
    /// reads as one element with Move Up and Move Down actions, each left off
    /// at its end of the list.
    private func upNextRow(_ entry: MusicQueueEntry, at index: Int?, of count: Int) -> some View {
        let track = entry.track

        return IMListRow(
            title: track.title,
            subtitle: model.catalog?.album(track.albumID)?.title,
            leading: { MusicThumb(url: track.coverURL, cover: model.cover(track.albumID)) }
        )
        .accessibilityElement(children: .combine)
        // SwiftUI lists these actions last-first, so Move Down is written
        // first for VoiceOver to offer Move Up, then Move Down.
        .accessibilityActions {
            if let index, index < count - 1 {
                Button("Move Down") { model.moveInQueue(entry.id, by: 1) }
            }
            if let index, index > 0 {
                Button("Move Up") { model.moveInQueue(entry.id, by: -1) }
            }
        }
    }
}
