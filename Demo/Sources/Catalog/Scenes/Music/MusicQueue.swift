import SwiftUI
import iOSMtrls

/// The Queue sheet's content, under the sheet's own "Queue" title: one
/// frosted card that scrolls with the sheet, the playing song first, then up
/// next in play order, each row on its album's colour (`imArtRow`). Each row
/// is a cover, the title and the album. The playing row sits above up
/// next's IMReorderableRowList, outside it, so it never drags or swipes; up
/// next is the list's page form (scrolling off), so its rows sit on the art
/// too: a row's grip drags it, and a swipe removes it. With nothing up next,
/// the playing row stands alone. Edits don't toast: the list shows the
/// change.
struct MusicQueueSheet: View {
    @Bindable var model: MusicModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if let track = model.currentTrack {
                    nowPlayingRow(track)
                        .imArtRow { art(track) }
                }
                IMReorderableRowList($model.upNext, actions: { entry in
                    [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
                        model.removeFromQueue(entry.id)
                    }]
                }) { entry in
                    upNextRow(entry)
                        .imArtRow { art(entry.track) }
                }
                // Content in the sheet's scroll view, so the rows reach
                // the art behind them.
                .scrollDisabled(true)
            }
            .lineLimit(1)
            .imCard(padding: EdgeInsets(), fill: .frosted)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.bottom, IMTheme.Spacing.lg)
            .imArtRows()
        }
    }

    /// A row's colour: its album's cover, nothing until it's ready.
    private func art(_ track: MusicTrack) -> some View {
        MusicCoverImage(cover: model.cover(track.albumID), url: track.coverURL, cornerRadius: 0) {
            Color.clear
        }
    }

    // MARK: - Rows

    /// The playing song: its title in `IMTheme.Frosted.tint`, and the speaker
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
                        .foregroundStyle(IMTheme.Frosted.tint)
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

    /// An up-next song, read as one element; the list gives it Move Up and
    /// Move Down, then Remove, for VoiceOver.
    private func upNextRow(_ entry: MusicQueueEntry) -> some View {
        let track = entry.track

        return IMListRow(
            title: track.title,
            subtitle: model.catalog?.album(track.albumID)?.title,
            leading: { MusicThumb(url: track.coverURL, cover: model.cover(track.albumID)) }
        )
        .accessibilityElement(children: .combine)
    }
}
