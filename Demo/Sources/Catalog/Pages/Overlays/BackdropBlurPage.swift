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
            CrispAndBlurred(blur: .mist)
        } loaded: {
            NowPlayingChoice()
        }
    }

}

/// The default blur next to its source, live.
private struct CrispAndBlurred: View {
    let blur: IMBlur
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let art = CatalogArt.garden.url(for: colorScheme)
        HStack(spacing: IMTheme.Spacing.md) {
            IMRemoteImage(url: art, size: 140)
            ZStack {
                IMRemoteImage(url: art, size: 140)
                IMBackdropBlur(blur)
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
        }
    }
}

/// Mist or Frost, for a page's blur demo.
struct BlurChoice: View {
    @Binding var blur: IMBlur

    var body: some View {
        IMSegmentedControl(
            selection: $blur,
            options: [.init(label: "Mist", value: IMBlur.mist), .init(label: "Frost", value: IMBlur.frost)]
        )
    }
}

/// The now-playing demo under its blur choice.
private struct NowPlayingChoice: View {
    @State private var blur: IMBlur = .mist

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            BlurChoice(blur: $blur)
            NowPlayingBlur(blur: blur)
        }
    }
}

/// Crisp cover art and its title over the same art, blurred by `blur`.
private struct NowPlayingBlur: View {
    let blur: IMBlur
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let art = CatalogArt.garden.url(for: colorScheme)
        ZStack {
            IMRemoteImage(url: art)
            IMBackdropBlur(blur)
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
