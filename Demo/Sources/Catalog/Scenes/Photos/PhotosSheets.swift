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
            .imCard()
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.bottom, IMTheme.Spacing.lg)
        }
    }

    private func cover(of album: PhotoAlbum) -> some View {
        AlbumCover(photo: model.cover(of: album), size: 44, cornerRadius: IMTheme.Radius.sm)
    }
}

/// The Info sheet's content: Details and Camera, each an
/// `IMSection(style: .rows)` of stacked rows, then the keywords. The title
/// comes from `.imSheet(title:)`.
struct PhotoInfoSheet: View {
    let photo: PhotoItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                IMSection("Details", style: .rows, inset: false) {
                    LabeledContent("Date", value: photo.fullDate)
                    LabeledContent("Place", value: photo.place.detail)
                    LabeledContent("Dimensions", value: photo.pixelSize)
                    LabeledContent("Size", value: photo.fileSize)
                }
                .labeledContentStyle(.imRow)
                IMSection("Camera", style: .rows, inset: false) {
                    LabeledContent("Camera", value: photo.camera)
                    LabeledContent("Lens", value: photo.lens)
                    LabeledContent("Exposure", value: photo.exposure)
                    LabeledContent("ISO", value: photo.iso)
                }
                .labeledContentStyle(.imRow)
                VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                    IMSectionHeader("Keywords")
                    IMFlowLayout {
                        ForEach(photo.keywords, id: \.self) { word in
                            IMTag(word)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Keywords")
                    .accessibilityValue(photo.keywords.formatted(.list(type: .and)))
                }
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.bottom, IMTheme.Spacing.lg)
        }
    }
}
