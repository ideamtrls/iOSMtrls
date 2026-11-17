import SwiftUI
import iOSMtrls

struct PausedBackdropPage: View {
    static let entry = ComponentEntry(
        id: "pausedBackdrop",
        category: .overlays,
        title: "Paused Backdrop",
        summary: "Blur and scrim that still a substrate",
        systemImage: "pause.rectangle",
        keywords: ["imPausedBackdrop", "IMPausedScrim", "modal", "page", "crossfading", "blur", "scrim", "substrate"]
    ) { PausedBackdropPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            PausedPreview()
        } loaded: {
            PhotoDetailChoice()
        }
    }

}

/// The default `.modal` recipe over a photo.
private struct PausedPreview: View {
    var body: some View {
        ZStack {
            Color.clear
                .overlay {
                    IMRemoteImage(url: catalogPhoto(.orchard, 600), size: 300)
                }
                .imPausedBackdrop()
            Text("Paused")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg))
    }
}

/// The photo detail demo under its blur choice.
private struct PhotoDetailChoice: View {
    @State private var blur: IMBlur = .mist

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            BlurChoice(blur: $blur)
            PhotoDetailWash(blur: blur)
        }
    }
}

/// A photo detail: the `.page` wash of the photo behind the photo itself, blurred by `blur`.
private struct PhotoDetailWash: View {
    let blur: IMBlur
    private let photo = catalogPhoto(.orchard, 600)

    var body: some View {
        ZStack {
            Color.clear
                .overlay {
                    IMRemoteImage(url: photo, size: 400)
                }
                .imPausedBackdrop(.page, blur: blur)
            VStack(spacing: IMTheme.Spacing.md) {
                IMRemoteImage(url: photo, size: 160, cornerRadius: IMTheme.Radius.md)
                VStack(spacing: IMTheme.Spacing.xs) {
                    Text("Orchard at Dusk")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("October 12 · Hudson Valley")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg))
    }
}
