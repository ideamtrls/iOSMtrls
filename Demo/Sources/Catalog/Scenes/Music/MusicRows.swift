import SwiftUI
import iOSMtrls

/// The rows and cells every Music list is built from: artist rows, the
/// two-column album grid, track rows, and the cover thumbnail they share.
/// Each one that navigates or plays is a plain `Button` that also opens the
/// queue menu on press and hold (`.musicQueueMenu`).

// MARK: - Thumbnail

/// A cover thumbnail: the `music.note` glyph while there's no art, and
/// decorative, since the row beside it names the track.
struct MusicThumb: View {
    let url: URL?
    var size: CGFloat = musicThumbSize

    var body: some View {
        IMRemoteImage(
            url: url,
            size: size,
            cornerRadius: IMTheme.Radius.sm,
            fallbackSystemImage: "music.note"
        )
    }
}

// MARK: - Artist row

/// An artist with their album and song counts. A tap opens the artist panel.
struct MusicArtistRow: View {
    let artist: MusicArtist
    let model: MusicModel

    var body: some View {
        Button {
            model.path.append(.artist(artist.id))
        } label: {
            IMListRow(
                title: artist.name,
                subtitle: summary,
                showsChevron: true,
                leading: {
                    // The row's title already names the artist.
                    IMAvatar(url: nil, name: artist.name, size: .md)
                        .accessibilityHidden(true)
                }
            )
        }
        .buttonStyle(.plain)
        .musicQueueMenu(.artist(artist), model: model)
    }

    /// "3 albums · 9 songs".
    private var summary: String {
        let songs = model.catalog?.tracks(by: artist).count ?? 0
        return "\(musicCount(artist.albumIDs.count, "album")) · \(musicCount(songs, "song"))"
    }
}

// MARK: - Album grid

/// Albums as a two-column grid of square covers over title and artist, in
/// the gutter. A tap opens the album panel.
struct MusicAlbumGrid: View {
    let albums: [MusicAlbum]
    let model: MusicModel

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.md), count: 2),
            spacing: IMTheme.Spacing.md
        ) {
            ForEach(albums) { album in
                Button {
                    model.path.append(.album(album.id))
                } label: {
                    cell(album)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(album.title), \(album.artist)")
                .musicQueueMenu(.album(album), model: model)
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
    }

    private func cell(_ album: MusicAlbum) -> some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            IMRemoteImage(url: album.coverURL, cornerRadius: IMTheme.Radius.md, fallbackSystemImage: "music.note")
                .aspectRatio(1, contentMode: .fit)
            VStack(alignment: .leading, spacing: 2) {
                Text(album.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(IMTheme.Text.primary)
                    .lineLimit(1)
                Text(album.artist)
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
        }
        // The gaps between the cover and the text are part of the cell too.
        .contentShape(Rectangle())
    }
}

// MARK: - Track row

/// A track: its number or cover leading, then the current mark and the
/// duration trailing. A tap plays `context`, the list the row sits in, from
/// this track.
struct MusicTrackRow: View {
    let track: MusicTrack
    var subtitle: String? = nil
    /// The track's place in its album, shown in place of the cover.
    var number: Int? = nil
    let context: [MusicTrack]
    let model: MusicModel

    /// The width of the number column, so one- and two-digit numbers align.
    private static let numberWidth: CGFloat = 28

    var body: some View {
        let isCurrent = model.isCurrent(track)

        Button {
            model.play(context, from: context.firstIndex(of: track) ?? 0)
        } label: {
            IMListRow(
                title: track.title,
                subtitle: subtitle,
                leading: {
                    if let number {
                        Text("\(number)")
                            .monospacedDigit()
                            .foregroundStyle(IMTheme.Text.secondary)
                            .frame(width: Self.numberWidth)
                    } else {
                        MusicThumb(url: track.coverURL)
                    }
                },
                trailing: {
                    HStack(spacing: IMTheme.Spacing.sm) {
                        if isCurrent {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.caption)
                                .foregroundStyle(.tint)
                                .accessibilityHidden(true)
                        }
                        Text(musicTimeLabel(seconds: track.durationSeconds))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
            )
        }
        .buttonStyle(.plain)
        .accessibilityValue(isCurrent ? "Now playing" : "")
        .musicQueueMenu(.track(track, context: context), model: model)
    }
}

// MARK: - Queue menu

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
