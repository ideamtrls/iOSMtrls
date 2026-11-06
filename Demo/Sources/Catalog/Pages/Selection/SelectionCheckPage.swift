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
                PhotoTile(.teal, isSelected: true)
                PhotoTile(.indigo, isSelected: false)
                PhotoTile(.orange, isSelected: true)
            }
        } loaded: {
            PhotoPicker()
        }
    }

}

private struct PhotoTile: View {
    let color: Color
    let isSelected: Bool

    init(_ color: Color, isSelected: Bool) {
        self.color = color
        self.isSelected = isSelected
    }

    var body: some View {
        RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
            .fill(color.gradient)
            .frame(width: 96, height: 96)
            .imSelectionCheck(isSelected)
    }
}

private struct PhotoPicker: View {
    /// Stand-in photos, light and dark among them.
    private let photos: [Color] = [.teal, .white, .orange, .indigo, .black, .pink, .green, .yellow, .purple]
    @State private var selected: Set<Int> = [1, 3, 4, 8]

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: IMTheme.Spacing.sm), count: 3),
            spacing: IMTheme.Spacing.sm
        ) {
            ForEach(photos.indices, id: \.self) { index in
                Button {
                    if selected.contains(index) {
                        selected.remove(index)
                    } else {
                        selected.insert(index)
                    }
                } label: {
                    Rectangle()
                        .fill(photos[index].gradient)
                        .aspectRatio(1, contentMode: .fit)
                        .imSelectionCheck(selected.contains(index))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Photo \(index + 1)")
            }
        }
    }
}
