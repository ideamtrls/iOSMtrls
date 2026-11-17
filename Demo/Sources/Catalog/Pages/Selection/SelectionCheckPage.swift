import SwiftUI
import iOSMtrls

struct SelectionCheckPage: View {
    static let entry = ComponentEntry(
        id: "selectionCheck",
        category: .selection,
        title: "Selection Check",
        summary: "Corner checkmark for selectable tiles",
        systemImage: "checkmark.circle.fill",
        keywords: ["imSelectionCheck", "IMSelectionMark", "checkmark", "photo", "grid", "multi-select"]
    ) { SelectionCheckPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            HStack(spacing: IMTheme.Spacing.md) {
                PhotoTile(tilePhotos[0], isSelected: true)
                PhotoTile(tilePhotos[1], isSelected: false)
                PhotoTile(tilePhotos[2], isSelected: true)
            }
        } loaded: {
            PhotoPicker()
        }
    }

}

/// The Preview's three photos: a shrine path, tiles, and a field of lupins.
private let tilePhotos = [
    "Torii path with lantern at Fushimi Inari Taisha Shrine, Kyoto, Japan.jpg",
    "Azulejos Parque Eduardo VII-1.jpg",
    "Lupinus nootkatensis - Iceland 20070706a.jpg",
].map { commonsPhoto($0, width: 300) }

/// The picker's nine photos, light and dark among them.
private let pickerPhotos = [
    "Eikan-do Zenrin-ji, November 2016 -03.jpg",
    "Skógafoss Waterfall 2019.jpeg",
    "Bushwick Collective 036.jpg",
    "Eldfell, Heimaey, Islas Vestman, Suðurland, Islandia, 2014-08-17, DD 069.jpg",
    "Clouds at sunset, Alameda Dom Afonso Henriques, Lisbon, Portugal (approx.. GPS location) julesvernex2.jpg",
    "Fratercula arctica, Borgarfjörður eystri, Iceland, 20240717 1152 1838.jpg",
    "Water reflection of Kinkaku-ji Temple a sunny day, Kyoto, Japan.jpg",
    "View from Castelo de S. Jorge - Lisbon - Portugal.jpg",
    "Wonder Wheel Coney Island 013.jpg",
].map { commonsPhoto($0, width: 400) }

private struct PhotoTile: View {
    let photo: URL?
    let isSelected: Bool

    init(_ photo: URL?, isSelected: Bool) {
        self.photo = photo
        self.isSelected = isSelected
    }

    var body: some View {
        IMRemoteImage(url: photo, size: 96, cornerRadius: IMTheme.Radius.md)
            .imSelectionCheck(isSelected)
    }
}

private struct PhotoPicker: View {
    @State private var selected: Set<Int> = [1, 3, 4, 8]

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.sm), count: 3),
            spacing: IMTheme.Spacing.sm
        ) {
            ForEach(pickerPhotos.indices, id: \.self) { index in
                Button {
                    if selected.contains(index) {
                        selected.remove(index)
                    } else {
                        selected.insert(index)
                    }
                } label: {
                    IMRemoteImage(url: pickerPhotos[index], cornerRadius: 0)
                        .aspectRatio(1, contentMode: .fit)
                        .imSelectionCheck(selected.contains(index))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Photo \(index + 1)")
            }
        }
    }
}
