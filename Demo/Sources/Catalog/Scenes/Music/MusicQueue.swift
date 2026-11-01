import SwiftUI
import iOSMtrls

/// The Queue sheet's content, under the sheet's own "Queue" title: up next as
/// an IMReorderableRowList — drag to reorder, swipe to remove — scrolling
/// under a card of the current track and its transport, pinned at the
/// bottom. With nothing up next, IMEmptyState takes the list's place above
/// the card.
///
/// The sheet's own edits toast "Queue updated"; the queue moving on at a
/// track's end, or from the card's buttons, doesn't.
struct MusicQueueSheet: View {
    let model: MusicModel

    var body: some View {
        upNextList
            // The list scrolls its last row clear of the card.
            .safeAreaBar(edge: .bottom, spacing: 0) {
                if let track = model.currentTrack {
                    nowPlayingCard(track)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                        .padding(.top, IMTheme.Spacing.md)
                }
            }
    }

    // MARK: - Up next

    @ViewBuilder
    private var upNextList: some View {
        let upNext = model.upNext
        if upNext.isEmpty {
            IMEmptyState(
                "Nothing up next",
                systemImage: "music.note.list",
                description: "Songs you add to the queue play after this one."
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            IMReorderableRowList(editableUpNext, actions: { entry in
                [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {
                    edit { model.removeFromQueue(entry.id) }
                }]
            }) { entry in
                row(entry, at: upNext.firstIndex(of: entry), of: upNext.count)
            }
        }
    }

    /// Up next, as the list's drag writes it back.
    private var editableUpNext: Binding<[MusicQueueEntry]> {
        Binding(
            get: { model.upNext },
            set: { entries in edit { model.upNext = entries } }
        )
    }

    /// An entry's title over its artist, one line each, with its duration
    /// trailing. Dragging is out of VoiceOver's reach, so the row reads as
    /// one element with Move Up and Move Down actions, each left off at its
    /// end of the list.
    private func row(_ entry: MusicQueueEntry, at index: Int?, of count: Int) -> some View {
        let track = entry.track

        return IMListRow(
            title: track.title,
            subtitle: track.artist,
            leading: { MusicThumb(url: track.coverURL) },
            trailing: {
                Text(musicTimeLabel(seconds: track.durationSeconds))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        )
        .lineLimit(1)
        .accessibilityElement(children: .combine)
        // SwiftUI lists these actions last-first, so Move Down is written
        // first for VoiceOver to offer Move Up, then Move Down.
        .accessibilityActions {
            if let index, index < count - 1 {
                Button("Move Down") { edit { model.moveInQueue(entry.id, by: 1) } }
            }
            if let index, index > 0 {
                Button("Move Up") { edit { model.moveInQueue(entry.id, by: -1) } }
            }
        }
    }

    /// Runs one of the sheet's own queue edits and toasts it.
    private func edit(_ change: () -> Void) {
        change()
        model.toast = IMToast.Item(text: "Queue updated")
    }

    // MARK: - Now playing

    /// The current track's cover, title and artist, then Previous,
    /// Play/Pause and Next, greyed the way the Player's are.
    private func nowPlayingCard(_ track: MusicTrack) -> some View {
        HStack(spacing: IMTheme.Spacing.md) {
            MusicThumb(url: track.coverURL)
            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(IMTheme.Typography.rowTitle)
                    .foregroundStyle(IMTheme.Text.primary)
                Text(track.artist)
                    .font(IMTheme.Typography.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .lineLimit(1)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            // The buttons' 44 pt targets already space their glyphs, leaving
            // the title as much room as it can get.
            HStack(spacing: 0) {
                IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous") {
                    model.previous()
                }
                .disabled(!model.canGoBack)
                IMIconButton(
                    systemImage: model.isPlaying ? "pause.fill" : "play.fill",
                    accessibilityLabel: model.isPlaying ? "Pause" : "Play"
                ) {
                    model.togglePlay()
                }
                IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next") {
                    model.next()
                }
                .disabled(!model.canGoForward)
            }
        }
        .imRowPadding()
        .imCard()
    }
}
