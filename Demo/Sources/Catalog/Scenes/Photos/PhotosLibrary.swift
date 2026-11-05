import SwiftUI
import iOSMtrls

/// Bottom room every Photos scroll view leaves so its last row clears the
/// FAB: the FAB's diameter plus an `xl` gap.
@MainActor let photosFabClearance: CGFloat = IMFloatingActionButton.diameter + IMTheme.Spacing.xl

/// The root headers' height: a toolbar chip's (the light/dark switch, the
/// Done chip), so entering select mode doesn't move the content, and the
/// Albums header sits where the Library's does.
@MainActor let photosHeaderHeight: CGFloat = 36

/// The shared 3-column thumbnail grid. Each tile is a square that fills its
/// column; a checked tile carries the selection mark and the selected trait.
struct PhotoGrid: View {
    let photos: [PhotoItem]
    var selectedIDs: Set<Int> = []
    let onTap: (PhotoItem) -> Void

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.sm), count: 3),
            spacing: IMTheme.Spacing.sm
        ) {
            ForEach(photos) { photo in
                let isChecked = selectedIDs.contains(photo.id)
                Button {
                    onTap(photo)
                } label: {
                    IMRemoteImage(url: photo.thumbURL, cornerRadius: IMTheme.Radius.md)
                        .aspectRatio(1, contentMode: .fit)
                        .imSelectionCheck(isChecked)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(photo.accessibilityName)
                .accessibilityAddTraits(isChecked ? .isSelected : [])
            }
        }
    }
}

/// The Library: the page header and photo count, the filter chips, then the
/// filtered photos in month sections. While the library loads, everything
/// under the title is that same layout shimmering and inert — redacted, but
/// for the chip titles — so nothing moves when it lands.
struct PhotosLibraryView: View {
    @Bindable var model: PhotosModel

    var body: some View {
        let photos = model.libraryPhotos

        ScrollView {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                    header
                    // Always laid out, so the chips hold still when a filter
                    // comes up empty: at zero the line keeps its font and
                    // height but shows nothing and is hidden from VoiceOver.
                    Text(photos.isEmpty ? " " : photoCount(photos.count))
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .accessibilityHidden(photos.isEmpty)
                        .libraryLoading(model.isLoading)
                }

                VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
                    // Redacted text measures at other widths, which would
                    // shift the chips when the library lands, so they keep
                    // their titles (still inert and shimmering).
                    IMChipGroup(model.filters, label: \.title, selection: $model.filter)
                        .unredacted()

                    if photos.isEmpty {
                        emptyState
                    } else {
                        ForEach(model.libraryMonths) { month in
                            LibraryMonthSection(month: month, selectedIDs: checkedIDs, onTap: handleTap)
                        }
                    }
                }
                .libraryLoading(model.isLoading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, IMTheme.Spacing.lg)
            .padding(.top, IMTheme.Spacing.lg)
            .padding(.bottom, photosFabClearance)
        }
        .imStatusBarEdge()
    }

    /// The page title with the light/dark switch, or in select mode the
    /// selection's title with the Done chip that ends it (no toolbar, so both
    /// chips live in the header).
    @ViewBuilder
    private var header: some View {
        headerContent
            .frame(minHeight: photosHeaderHeight)
    }

    @ViewBuilder
    private var headerContent: some View {
        if model.selecting == .library {
            HStack {
                IMPageHeader(model.selectionTitle)
                Spacer()
                IMToolbarButton(systemImage: "checkmark", accessibilityLabel: "Done") {
                    model.endSelecting()
                }
            }
        } else {
            HStack {
                IMPageHeader("Library")
                Spacer()
                SceneAppearanceButton()
            }
        }
    }

    private var emptyState: some View {
        Group {
            if model.filter == .favorites {
                IMEmptyState(
                    "No favorites",
                    systemImage: "heart",
                    description: "Photos you mark with the heart show up here."
                )
            } else {
                IMEmptyState(
                    "No photos",
                    systemImage: "photo.on.rectangle",
                    description: "Photos you take show up here."
                )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, IMTheme.Spacing.xxl)
    }

    /// The Library's checks show only while it is the selecting surface.
    private var checkedIDs: Set<Int> {
        model.selecting == .library ? model.selectedIDs : []
    }

    /// Selecting, a tap checks the photo; otherwise it opens the detail paging
    /// the filtered library.
    private func handleTap(_ photo: PhotoItem) {
        if model.selecting == .library {
            model.toggleSelected(photo.id)
        } else {
            model.openDetail(photo.id, in: model.libraryPhotos)
        }
    }
}

/// One month of the Library: its header over its grid.
private struct LibraryMonthSection: View {
    let month: PhotoMonth
    let selectedIDs: Set<Int>
    let onTap: (PhotoItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            IMSectionHeader(month.id)
            PhotoGrid(photos: month.photos, selectedIDs: selectedIDs, onTap: onTap)
        }
    }
}

private extension View {
    /// The Library's loading look: this same view, redacted, shimmering, and
    /// inert. It switches once, when the library lands.
    @ViewBuilder
    func libraryLoading(_ isLoading: Bool) -> some View {
        if isLoading {
            redacted(reason: .placeholder)
                .imShimmer()
                .disabled(true)
        } else {
            self
        }
    }
}

/// The scene's background: a photo as a page backdrop, or the plain page with
/// no photo.
struct PhotosBackdrop: View {
    let photo: PhotoItem?

    var body: some View {
        IMRemoteImage(url: photo?.thumbURL, cornerRadius: 0) {
            IMTheme.Surface.page
        }
        .imPageBackdrop(crossfading: photo?.id)
    }
}
