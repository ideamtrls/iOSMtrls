import SwiftUI
import iOSMtrls

/// The press-and-hold menu, laid out like the Calendar day peek: a preview of
/// what you held — the row it came from in a card, saying what kind of thing
/// it is — riding just above a 2-up `[Play, Add to Queue]` row, which sits
/// where the FAB menu's rows sit (the `IMActionGrid` insets).
struct MusicQueueMenu: View {
    let model: MusicModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: IMTheme.Spacing.xxl)
            if let target = model.queueMenuTarget {
                VStack(spacing: IMTheme.Spacing.md) {
                    preview(target)
                        .padding(.horizontal, IMTheme.Spacing.lg)
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "play.fill", title: "Play") {
                            model.play(target)
                        },
                        IMActionGridButton(systemImage: "text.badge.plus", title: "Add to Queue") {
                            model.addToQueue(target)
                        }
                    )
                    .padding(.horizontal, IMTheme.Spacing.lg)
                }
                .padding(.bottom, IMTheme.Spacing.xxl)
                // Ahead of the spacer, so the preview gets the whole height
                // above the row before the spacer takes what's left.
                .layoutPriority(1)
            }
        }
    }

    /// The held target as a row in a card: an artist's avatar or a cover
    /// leading, its name over what it is.
    private func preview(_ target: MusicQueueTarget) -> some View {
        Group {
            switch target {
            case .artist(let artist):
                let songs = model.catalog?.tracks(by: artist).count ?? 0
                IMListRow(
                    title: artist.name,
                    subtitle: "Artist · \(musicCount(songs, "song"))",
                    leading: {
                        // The row's title already names the artist.
                        IMAvatar(url: nil, name: artist.name, size: .md)
                            .accessibilityHidden(true)
                    }
                )
            case .album(let album):
                IMListRow(
                    title: album.title,
                    subtitle: "Album · \(album.artist)",
                    leading: { MusicThumb(url: album.coverURL) }
                )
            case .track(let track, _):
                IMListRow(
                    title: track.title,
                    subtitle: "Song · \(track.artist) · \(musicTimeLabel(seconds: track.durationSeconds))",
                    leading: { MusicThumb(url: track.coverURL) }
                )
            }
        }
        .imCard()
    }
}

// MARK: - Press and hold

extension View {
    /// Press and hold opens the queue menu on `target`, with a light tap of
    /// haptics, and cancels the tap underneath. VoiceOver gets the menu's
    /// actions directly: Play for artists and albums (a song's tap already
    /// plays it), and Add to Queue.
    func musicQueueMenu(_ target: MusicQueueTarget, model: MusicModel) -> some View {
        modifier(MusicQueueMenuModifier(target: target, model: model))
    }
}

private struct MusicQueueMenuModifier: ViewModifier {
    let target: MusicQueueTarget
    let model: MusicModel
    /// Bumped on every hold, to fire the haptic.
    @State private var holds = 0

    func body(content: Content) -> some View {
        content
            // Ahead of the button's tap: a hold opens the menu and cancels
            // the tap; a tap ends the hold early and plays or opens.
            .highPriorityGesture(
                LongPressGesture().onEnded { _ in
                    holds += 1
                    model.queueMenuTarget = target
                }
            )
            .sensoryFeedback(.impact(weight: .light), trigger: holds)
            // SwiftUI lists these actions last-first, so Add to Queue is
            // written first for VoiceOver to offer Play, then Add to Queue.
            .accessibilityActions {
                Button("Add to Queue") { model.addToQueue(target) }
                switch target {
                case .artist, .album:
                    Button("Play") { model.play(target) }
                case .track:
                    EmptyView()
                }
            }
    }
}
