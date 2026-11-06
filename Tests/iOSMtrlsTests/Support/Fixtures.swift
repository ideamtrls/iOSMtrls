import Foundation

/// Simple identifiable sample the collection and sheet tests build from.
struct SampleItem: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let subtitle: String

    static let stories: [SampleItem] = [
        SampleItem(id: 1, title: "Morning Light", subtitle: "A walk through the harbor"),
        SampleItem(id: 2, title: "City of Doors", subtitle: "Photo essay · 12 images"),
        SampleItem(id: 3, title: "Field Notes", subtitle: "Dispatches from the trail"),
        SampleItem(id: 4, title: "Night Market", subtitle: "Sounds and signs after dark"),
    ]
}
