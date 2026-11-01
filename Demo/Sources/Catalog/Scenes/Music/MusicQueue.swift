import SwiftUI
import iOSMtrls

/// The Queue sheet's content, under the sheet's own "Queue" title: up next as
/// an IMReorderableRowList bound to the model's `upNext` (empty →
/// IMEmptyState), over the card-framed player controls.
struct MusicQueueSheet: View {
    @Bindable var model: MusicModel

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            // The queue fills the upper area and scrolls; the card-framed
            // player controls sit at the bottom, within thumb reach. An empty
            // queue shows IMEmptyState in the fill area instead of the list.
            if model.upNext.isEmpty {
                IMEmptyState(
                    "Nothing up next",
                    systemImage: "music.note.list"
                )
                .frame(maxHeight: .infinity)
            } else {
                IMReorderableRowList($model.upNext, id: \.id) { entry in
                    IMListRow(
                        title: entry.track.title,
                        subtitle: entry.track.artist,
                        leading: {
                            IMRemoteImage(
                                url: entry.track.coverURL,
                                size: musicCoverThumbSize,
                                cornerRadius: IMTheme.Radius.sm,
                                fallback: {
                                    IMSkeleton.rect(
                                        width: musicCoverThumbSize,
                                        height: musicCoverThumbSize,
                                        cornerRadius: IMTheme.Radius.sm
                                    )
                                }
                            )
                        },
                        trailing: {
                            Text(musicTimeLabel(seconds: entry.track.durationSeconds))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    )
                }
                .onChange(of: model.upNext.map(\.id)) { _, _ in
                    model.toast = IMToast.Item(text: "Queue updated")
                }
            }

            if let track = model.currentTrack {
                MusicPlayerControls(model: model, track: track)
                    .imCard()
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity)
    }
}
