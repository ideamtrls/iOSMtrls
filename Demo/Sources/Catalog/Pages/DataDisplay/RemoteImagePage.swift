import SwiftUI
import iOSMtrls

struct RemoteImagePage: View {
    static let entry = ComponentEntry(
        id: "remoteImage",
        category: .dataDisplay,
        title: "Remote Image",
        summary: "Cached async image with a fallback",
        systemImage: "photo",
        keywords: ["IMRemoteImage", "IMRemoteImageFallback", "AsyncImage", "url", "thumbnail", "placeholder", "cache"]
    ) { RemoteImagePage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewRemoteImage()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } loaded: {
            TripAlbums()
        }
    }

}

private let mountainURL = URL(string: "https://picsum.photos/seed/mountain/400")

private struct PreviewRemoteImage: View {
    var body: some View {
        IMRemoteImage(url: mountainURL, size: 160, cornerRadius: IMTheme.Radius.md)
    }
}

private func picsum(_ seed: String, _ width: Int, _ height: Int) -> URL? {
    URL(string: "https://picsum.photos/seed/\(seed)/\(width)/\(height)")
}

private struct TripAlbums: View {
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: IMTheme.Spacing.sm) {
                IMRemoteImage(
                    url: picsum("harbor", 800, 400),
                    cornerRadius: IMTheme.Radius.md,
                    accessibilityLabel: "Fishing boats in the harbor at dawn"
                )
                .frame(height: 160)
                HStack(spacing: IMTheme.Spacing.sm) {
                    IMRemoteImage(url: picsum("orchard", 300, 400), cornerRadius: IMTheme.Radius.md)
                        .aspectRatio(3 / 4, contentMode: .fit)
                    IMRemoteImage(url: picsum("mountain", 300, 400), cornerRadius: IMTheme.Radius.md)
                        .aspectRatio(3 / 4, contentMode: .fit)
                    IMRemoteImage(url: nil, cornerRadius: IMTheme.Radius.md, fallbackSystemImage: "mountain.2")
                        .aspectRatio(3 / 4, contentMode: .fit)
                }
            }
            .padding(.imBlock)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Coast", subtitle: "24 photos", leading: {
                IMRemoteImage(url: picsum("salt", 200, 200), size: 44, cornerRadius: IMTheme.Radius.sm)
            })
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Untitled Album", subtitle: "No photos yet", leading: {
                IMRemoteImage(url: nil, size: 44, cornerRadius: IMTheme.Radius.sm) {
                    ZStack {
                        IMTheme.neutralFill
                        Image(systemName: "rectangle.stack")
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                }
            })
        }
        .imCard()
    }
}
