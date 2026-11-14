import SwiftUI

// Internal helpers shared across the Content primitives. These are not public
// API — they exist so sibling primitives share one recipe instead of drifting
// apart. Non-component file, so it carries no `#Preview`.

// MARK: - Header treatment

extension View {
    /// The shared header treatment behind `IMPageHeader` and `IMSectionHeader`:
    /// the header's type role read from the live `IMTokens.Typography` set (so
    /// `.imTokens` overrides reach it), its foreground (an `IMTheme.Text`
    /// style, which resolves from what the header sits on), a legibility
    /// shadow — the two-layer `.imElevation(.text)` so the header survives over
    /// an `IMBackdropBlur`, or on art the art-text shadows in the art's tone —
    /// and a leading-aligned full-width frame — plus
    /// the `.isHeader` accessibility trait, so both headers land in VoiceOver's
    /// headings rotor. The two headers differ only in `role` and `foreground`,
    /// so defining the rest here keeps them from drifting if the legibility
    /// recipe is ever retuned.
    func imHeaderTreatment(
        _ role: KeyPath<IMTokens.Typography, Font>,
        foreground: AnyShapeStyle
    ) -> some View {
        modifier(IMHeaderTreatment(role: role, foreground: foreground))
    }
}

private struct IMHeaderTreatment: ViewModifier {
    let role: KeyPath<IMTokens.Typography, Font>
    let foreground: AnyShapeStyle
    @Environment(\.imTokens) private var tokens

    func body(content: Content) -> some View {
        content
            .font(tokens.typography[keyPath: role])
            .foregroundStyle(foreground)
            .modifier(IMHeaderLegibility())
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// The header's legibility shadow: on art, the art-text shadows in the art's
/// tone; elsewhere, the text elevation.
private struct IMHeaderLegibility: ViewModifier {
    @Environment(\.imContentBackground) private var background

    @ViewBuilder
    func body(content: Content) -> some View {
        if case .art(let tone) = background {
            content.imArtTextShadow(tone)
        } else {
            content.imElevation(.text)
        }
    }
}

// MARK: - Async image dispatch

/// Shared remote-image dispatch behind `IMAvatar` and `IMRemoteImage`, backed
/// by `IMImagePipeline`. A memory-cache hit renders `success` on the first
/// frame; a miss renders `fallback` and loads in `.task(id: url)`, swapping to
/// `success` once the decoded image arrives. Loading, failure, and a `nil`
/// url all render `fallback`; failures aren't cached, so a re-appearing view
/// retries. Each caller keeps its own image treatment (`IMAvatar`:
/// resizable/scaledToFill + shape clip; `IMRemoteImage`:
/// `aspectRatio(contentMode:)`) by supplying it in the `success` builder; the
/// framing/clip stay at the call site so they wrap the fallback too.
struct IMAsyncImageContent<Success: View, Fallback: View>: View {
    let url: URL?
    @ViewBuilder let success: (Image) -> Success
    @ViewBuilder let fallback: () -> Fallback

    /// The image this view loaded itself, tagged with its URL so a changed
    /// `url` never shows the previous image.
    @State private var loaded: LoadedImage?

    private struct LoadedImage {
        let url: URL
        let image: UIImage
    }

    var body: some View {
        if let url, let image = image(for: url) {
            success(Image(uiImage: image))
        } else if let url {
            fallback()
                .task(id: url) { await load(url) }
        } else {
            fallback()
        }
    }

    private func image(for url: URL) -> UIImage? {
        if let loaded, loaded.url == url { return loaded.image }
        return IMImagePipeline.shared.cachedImage(for: url)
    }

    private func load(_ url: URL) async {
        guard let image = try? await IMImagePipeline.shared.image(for: url),
              !Task.isCancelled else { return }
        loaded = LoadedImage(url: url, image: image)
    }
}
