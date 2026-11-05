import SwiftUI
import iOSMtrls

struct SelectionCheckPage: View {
    static let entry = ComponentEntry(
        id: "selectionCheck",
        category: .selection,
        title: "Selection Check",
        summary: "Corner checkmark for selectable tiles",
        systemImage: "checkmark.circle.fill",
        keywords: ["imSelectionCheck", "IMSelectionMark", "checkmark", "photo", "grid", "multi-select"],
        related: ["chipGroup", "listRow", "photosScene", "badge"]
    ) { SelectionCheckPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            HStack(spacing: IMTheme.Spacing.md) {
                PhotoTile(.teal, isSelected: true)
                PhotoTile(.indigo, isSelected: false)
                PhotoTile(.orange, isSelected: true)
            }
        } examples: {
            ExampleGroup("Variants") {
                Example("On a tile") {
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                        .fill(.teal.gradient)
                        .frame(width: 96, height: 96)
                        .imSelectionCheck(true)
                }
                Example("The mark alone") {
                    IMSelectionMark()
                        .padding(IMTheme.Spacing.md)
                        .background(.indigo.gradient, in: Circle())
                }
            }

            ExampleGroup("States") {
                Example("Light and dark photos") {
                    HStack(spacing: IMTheme.Spacing.md) {
                        RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                            .fill(.white.gradient)
                            .frame(width: 96, height: 96)
                            .imSelectionCheck(true)
                        RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                            .fill(.black.gradient)
                            .frame(width: 96, height: 96)
                            .imSelectionCheck(true)
                    }
                }
            }

            ExampleGroup("Composition") {
                Example("Selectable grid") { PhotoPicker() }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imSelectionCheck(_:)", type: "Bool",
            "Overlays the mark on the view's top-trailing corner while `true`; draws nothing when `false`, so bind live selection state directly."
        ),
        .init(
            "IMSelectionMark()", type: "View",
            "The bare mark: a black disc with a white tick and a thin white ring (`checkmark.circle.fill` at the body font), with the text-legibility shadow (`.imElevation(.text)`). Takes no parameters."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "The modifier insets the mark from the corner by `spacing.xs` of the inherited token set."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The mark carries the label “Selected”, so a selected tile's mark reads as that; it adds no button trait, so make the tile itself a `Button` and keep its label meaningful."),
        .dynamicType("The checkmark uses the body font, so it scales with text size while the tile keeps its own size."),
        .contrast("The black disc carries the white tick over light photos, and the white ring separates the disc from dark ones, so the mark reads on any image. It's the same in light and dark mode, because it sits on the photo, not the page; a tight two-layer shadow lifts it off busy images."),
        .reduceMotion("No motion: the mark appears and disappears instantly."),
    ]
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
    private let photos: [Color] = [.teal, .indigo, .orange, .pink, .green, .purple]
    @State private var selected: Set<Int> = [0, 3]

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
