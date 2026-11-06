import SwiftUI
import iOSMtrls

struct ElevationPage: View {
    static let entry = ComponentEntry(
        id: "elevation",
        category: .foundations,
        title: "Elevation",
        summary: "Two-layer shadows cast by a shape",
        systemImage: "square.3.layers.3d",
        keywords: ["imElevation", "IMElevation", "shadow", "drop shadow", "low", "medium", "none", "text", "two-layer"]
    ) { ElevationPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            HStack(spacing: IMTheme.Spacing.xl) {
                FoundationsElevationChip(name: ".medium", level: .medium)
                FoundationsElevationChip(name: ".low", level: .low)
                FoundationsElevationChip(name: ".none", level: .none)
            }
        } loaded: {
            VStack(spacing: IMTheme.Spacing.lg) {
                HStack(spacing: IMTheme.Spacing.md) {
                    AlbumTile(title: "Morning Light", artist: "Iris Vale")
                    AlbumTile(title: "Harbor Walk", artist: "The Quays")
                }

                HStack(spacing: IMTheme.Spacing.md) {
                    Image(systemName: "music.note")
                        .font(.title3)
                        .foregroundStyle(IMTheme.Text.secondary)
                        .frame(width: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Night Market")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("Now playing")
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    Spacer(minLength: IMTheme.Spacing.sm)
                    Image(systemName: "pause.fill")
                        .font(.title3)
                        .foregroundStyle(IMTheme.Text.primary)
                }
                .imRowPadding()
                .imCard(elevation: .medium)
            }
        }
    }

}

/// A tile whose low shadow is cast by its background shape, not its text.
private struct AlbumTile: View {
    let title: String
    let artist: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
            Text(artist)
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .bottomLeading)
        .background {
            RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .imElevation(.low)
        }
    }
}
