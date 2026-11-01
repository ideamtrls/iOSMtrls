import SwiftUI
import iOSMtrls

/// The Add to Album sheet's content: every album as a row; a tap adds the
/// sheet's photos to it. The title comes from `.imSheet(title:)`.
struct PhotosAlbumSheet: View {
    let model: PhotosModel

    var body: some View {
        let targets = model.albumSheetTargets

        ScrollView {
            VStack(spacing: 0) {
                ForEach(model.albums) { album in
                    // An empty or stale target list never marks an album full.
                    let holdsAll = !targets.isEmpty && targets.allSatisfy(album.photoIDs.contains)
                    Button {
                        model.add(to: album.id)
                    } label: {
                        IMListRow(
                            title: album.name,
                            subtitle: photoCount(album.photoIDs.count),
                            leading: {
                                cover(of: album)
                            },
                            trailing: {
                                if holdsAll {
                                    Image(systemName: "checkmark")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(.tint)
                                        .accessibilityHidden(true)
                                }
                            }
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(holdsAll ? .isSelected : [])
                }
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
    }

    private func cover(of album: PhotoAlbum) -> some View {
        IMRemoteImage(url: model.cover(of: album)?.thumbURL, cornerRadius: IMTheme.Radius.sm) {
            IMTheme.Surface.page
        }
        .frame(width: 44, height: 44)
    }
}
