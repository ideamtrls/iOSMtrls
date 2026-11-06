import SwiftUI
import iOSMtrls

struct BackdropBlurPage: View {
    static let entry = ComponentEntry(
        id: "backdropBlur",
        category: .overlays,
        title: "Backdrop Blur",
        summary: "Pure Gaussian blur with no tint",
        systemImage: "aqi.medium",
        keywords: ["IMBackdropBlur", "blur", "gaussian", "frosted", "material", "radius"]
    ) { BackdropBlurPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            CrispAndBlurred(radius: IMTheme.Overlay.blurRadius)
        } loaded: {
            NowPlayingBlur()
        }
    }

}

/// The default blur next to its source, live.
private struct CrispAndBlurred: View {
    let radius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let art = CatalogArt.winter.url(for: colorScheme)
        HStack(spacing: IMTheme.Spacing.md) {
            IMRemoteImage(url: art, size: 140)
            ZStack {
                IMRemoteImage(url: art, size: 140)
                IMBackdropBlur(radius: radius)
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
        }
    }
}

/// Crisp cover art and its title over the same art, blurred.
private struct NowPlayingBlur: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let art = CatalogArt.winter.url(for: colorScheme)
        ZStack {
            IMRemoteImage(url: art)
            IMBackdropBlur()
            VStack(spacing: IMTheme.Spacing.md) {
                IMRemoteImage(url: art, size: 140, cornerRadius: IMTheme.Radius.md)
                VStack(spacing: IMTheme.Spacing.xs) {
                    Text("Harbor Lights")
                        .font(.headline)
                    Text("The Lanterns")
                        .font(.subheadline)
                }
                .foregroundStyle(.white)
            }
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg))
    }
}
