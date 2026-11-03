import SwiftUI
import iOSMtrls

/// The press-and-hold menu, laid out like the Calendar day peek: a preview
/// card of what you held, riding just above its tile row, which sits where
/// the FAB menu's rows sit (the `IMActionGrid` insets). A song gets a 2-up
/// `[Play, Add to Queue]`; an album or an artist gets a 3-up
/// `[Play, Shuffle, Queue]`, one word a tile, with Queue read as "Add to
/// Queue".
struct MusicQueueMenu: View {
    let model: MusicModel

    /// The preview's art: a size up from the rows' thumbnails.
    private static let previewArtSize: CGFloat = 56

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: IMTheme.Spacing.xxl)
            if let target = model.queueMenuTarget {
                VStack(spacing: IMTheme.Spacing.md) {
                    preview(target)
                    tiles(target)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.bottom, IMTheme.Spacing.xxl)
                // Ahead of the spacer, so the preview gets the whole height
                // above the row before the spacer takes what's left.
                .layoutPriority(1)
            }
        }
    }

    // MARK: - Preview

    /// The held target in a solid card: its art, then its name over one
    /// line of what it holds.
    private func preview(_ target: MusicQueueTarget) -> some View {
        let summary = summary(of: target)

        return IMListRow(
            leading: { MusicThumb(url: summary.art, cover: summary.cover, size: Self.previewArtSize) },
            content: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(summary.title)
                        .font(IMTheme.Typography.rowTitle)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text(summary.detail)
                        .font(.footnote)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .lineLimit(1)
                }
            }
        )
        .accessibilityElement(children: .combine)
        .imCard()
    }

    /// The preview's art (with a song's or album's embedded cover), name and
    /// line: "Silent Artillery Of Time · 3:39" for a song,
    /// "American Food · 3 songs" for an album, and "3 albums · 9 songs" for
    /// an artist, shown with the artist's photo.
    private func summary(of target: MusicQueueTarget) -> (art: URL?, cover: UIImage?, title: String, detail: String) {
        switch target {
        case .track(let track, _):
            let album = model.catalog?.album(track.albumID)?.title
            let detail = [album, musicTimeLabel(seconds: track.durationSeconds)]
                .compactMap { $0 }
                .joined(separator: " · ")
            return (track.coverURL, model.cover(track.albumID), track.title, detail)
        case .album(let album):
            return (album.coverURL, model.cover(album.id), album.title, "\(album.artist) · \(musicCount(album.trackIDs.count, "song"))")
        case .artist(let artist):
            let songs = model.catalog?.tracks(by: artist).count ?? 0
            let detail = "\(musicCount(artist.albumIDs.count, "album")) · \(musicCount(songs, "song"))"
            return (artist.imageURL, nil, artist.name, detail)
        }
    }

    // MARK: - Tiles

    @ViewBuilder
    private func tiles(_ target: MusicQueueTarget) -> some View {
        switch target {
        case .track:
            IMActionGridRow(
                IMActionGridButton(systemImage: "play.fill", title: "Play") {
                    model.play(target)
                },
                IMActionGridButton(systemImage: "text.badge.plus", title: "Add to Queue") {
                    model.addToQueue(target)
                }
            )
        case .album, .artist:
            IMActionGridRow(
                IMActionGridButton(systemImage: "play.fill", title: "Play") {
                    model.play(target)
                },
                IMActionGridButton(systemImage: "shuffle", title: "Shuffle") {
                    model.play(target, shuffled: true)
                },
                IMActionGridButton(
                    systemImage: "text.badge.plus",
                    title: "Queue",
                    accessibilityLabel: "Add to Queue"
                ) {
                    model.addToQueue(target)
                }
            )
        }
    }
}

// MARK: - Press and hold

extension View {
    /// Press and hold opens the queue menu on `target`, with a light tap of
    /// haptics, and cancels the tap underneath. VoiceOver gets the menu's
    /// actions directly: Play and Shuffle for artists and albums (a song's
    /// tap already plays it), and Add to Queue.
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
            // SwiftUI lists these actions last-first, so they're written in
            // reverse for VoiceOver to offer Play, Shuffle, then Add to Queue.
            .accessibilityActions {
                Button("Add to Queue") { model.addToQueue(target) }
                switch target {
                case .artist, .album:
                    Button("Shuffle") { model.play(target, shuffled: true) }
                    Button("Play") { model.play(target) }
                case .track:
                    EmptyView()
                }
            }
    }
}
