import SwiftUI
import iOSMtrls

/// The Add to Album sheet: every album as a row; a tap adds the sheet's
/// photos to it.
struct PhotosAlbumSheet: View {
    @Bindable var model: PhotosModel

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Text("Add to Album")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
                .padding(.top, IMTheme.Spacing.sm)

            IMReorderableRowList($model.albums) { album in
                Button {
                    model.add(to: album.id)
                } label: {
                    IMListRow(
                        title: album.name,
                        subtitle: photoCount(album.photoIDs.count),
                        leading: {
                            Image(systemName: "rectangle.stack")
                                .foregroundStyle(IMTheme.Icon.muted)
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, IMTheme.Spacing.lg)
        .frame(maxHeight: .infinity)
    }
}
