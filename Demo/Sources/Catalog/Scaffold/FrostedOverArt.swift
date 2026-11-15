import SwiftUI
import iOSMtrls

/// A frosted demonstration: `content` padded by the large spacing over a photo, the
/// whole under `surfaceFill = .frosted`, so the component draws its frosted
/// form over art while the rest of the page stays solid. The photo is
/// `art`'s for the appearance, clipped to the large radius, and its size
/// is the content's.
struct FrostedOverArt<Content: View>: View {
    let art: CatalogArt
    let content: Content

    @Environment(\.colorScheme) private var colorScheme

    init(art: CatalogArt = .valley, @ViewBuilder content: () -> Content) {
        self.art = art
        self.content = content()
    }

    var body: some View {
        content
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity)
            .background {
                IMRemoteImage(url: art.url(for: colorScheme), cornerRadius: IMTheme.Radius.lg)
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
            .imTokens { $0.surfaceFill = .frosted }
    }
}
