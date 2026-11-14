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
/// by `IMImagePipeline`. It fills the frame it's proposed and asks for the
/// image at that size times the display scale, so the pipeline decodes no
/// more pixels than are drawn. A memory-cache hit renders `success` on the
/// first frame; a miss renders `fallback` and loads in `.task(id:)`, swapping
/// to `success` once the decoded image arrives. When the frame's size changes,
/// the image already loaded for the url stays while the new size loads.
/// Loading, failure, and a `nil` url all render `fallback`; failures aren't
/// cached, so a re-appearing view retries. Each caller keeps its own image
/// treatment (`IMAvatar`: resizable/scaledToFill + shape clip;
/// `IMRemoteImage`: `aspectRatio(contentMode:)`) by supplying it in the
/// `success` builder; the framing/clip stay at the call site so they wrap
/// the fallback too.
struct IMAsyncImageContent<Success: View, Fallback: View>: View {
    let url: URL?
    @ViewBuilder let success: (Image) -> Success
    @ViewBuilder let fallback: () -> Fallback

    @Environment(\.displayScale) private var displayScale

    /// The image this view loaded itself, tagged with its request so a
    /// changed `url` never shows the previous image.
    @State private var loaded: LoadedImage?

    private struct LoadedImage {
        let request: IMImageRequest
        let image: UIImage
    }

    var body: some View {
        // The reader is proposed the caller's frame; the content is framed to
        // it so an overflowing `.fill` image stays centered.
        GeometryReader { proxy in
            content(size: proxy.size)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    @ViewBuilder
    private func content(size: CGSize) -> some View {
        if let url, let request = IMImageRequest(url: url, pointSize: size, scale: displayScale) {
            if let image = image(for: request) {
                success(Image(uiImage: image))
            } else {
                Group {
                    if let loaded, loaded.request.url == url {
                        success(Image(uiImage: loaded.image))
                    } else {
                        fallback()
                    }
                }
                .task(id: request) { await load(request) }
            }
        } else {
            fallback()
        }
    }

    private func image(for request: IMImageRequest) -> UIImage? {
        if let loaded, loaded.request == request { return loaded.image }
        return IMImagePipeline.shared.cachedImage(for: request)
    }

    private func load(_ request: IMImageRequest) async {
        guard let image = try? await IMImagePipeline.shared.image(for: request),
              !Task.isCancelled else { return }
        loaded = LoadedImage(request: request, image: image)
    }
}
