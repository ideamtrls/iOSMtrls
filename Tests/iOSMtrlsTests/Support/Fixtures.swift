import SwiftUI
@testable import iOSMtrls

// Scaffolding for fixtures that show states the `#Preview` content structs
// don't. Kept visually identical to the previews' own scaffolding so the extra
// references read the same way.

/// The scrolling page of placeholder rows the overlay previews present over.
struct PlaceholderScene: View {
    var body: some View {
        ScrollView {
            VStack(spacing: IMTheme.Spacing.lg) {
                ForEach(0..<20, id: \.self) { i in
                    RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous)
                        .fill(IMTheme.Surface.primary)
                        .frame(height: 64)
                        .overlay(
                            Text("Placeholder row \(i + 1)")
                                .font(.subheadline)
                                .foregroundStyle(IMTheme.Text.secondary)
                        )
                }
            }
            .padding(IMTheme.Spacing.lg)
        }
        .background(IMTheme.Surface.page)
    }
}

/// Centers `content` on the page surface with standard padding — the frame
/// most component previews use.
struct PageFrame<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(IMTheme.Surface.page)
    }
}

/// Simple identifiable sample used by collection fixtures.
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

/// The card face the carousel / card stack previews draw.
struct SampleCard: View {
    let item: SampleItem
    var elevation: IMElevation = .low

    var body: some View {
        RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
            .fill(IMTheme.Surface.primary)
            .overlay(
                VStack(spacing: IMTheme.Spacing.sm) {
                    Text(item.title)
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            )
            .imElevation(elevation)
    }
}
