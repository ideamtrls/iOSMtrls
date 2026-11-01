import SwiftUI
import iOSMtrls

/// The press-and-hold menu: a header naming the held target over a 2-up
/// [Play, Add to Queue] row.
struct MusicQueueMenu: View {
    let model: MusicModel

    var body: some View {
        VStack {
            Spacer()
            if let target = model.queueMenuTarget {
                VStack(spacing: IMTheme.Spacing.md) {
                    Text(title(of: target))
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                        .lineLimit(1)
                    IMActionGridRow(
                        IMActionGridButton(systemImage: "play.fill", title: "Play") {
                            model.play(target)
                        },
                        IMActionGridButton(systemImage: "text.badge.plus", title: "Add to Queue") {
                            model.addToQueue(target)
                        }
                    )
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
                .padding(.bottom, IMTheme.Spacing.xxl)
            }
        }
    }

    private func title(of target: MusicQueueTarget) -> String {
        switch target {
        case .artist(let artist): artist.name
        case .album(let album): album.title
        case .track(let track, _): track.title
        }
    }
}
