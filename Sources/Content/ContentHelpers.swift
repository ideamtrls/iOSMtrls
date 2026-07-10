import SwiftUI

// Internal helpers shared across the Content primitives. These are not public
// API — they exist so sibling primitives share one recipe instead of drifting
// apart. Non-component file, so it carries no `#Preview`.

// MARK: - Header treatment

extension View {
    /// The shared header treatment behind `IMPageHeader` and `IMSectionHeader`:
    /// `IMTheme.Text.primary` foreground, the two-layer `.imElevation(.text)`
    /// legibility shadow so the header survives over an `IMBackdropBlur`, and a
    /// leading-aligned full-width frame. The two headers differ only in `font`,
    /// so defining the rest here keeps them from drifting if the legibility
    /// recipe is ever retuned.
    func imHeaderTreatment(font: Font) -> some View {
        self.font(font)
            .foregroundStyle(IMTheme.Text.primary)
            .imElevation(.text)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Async image dispatch

/// Shared `AsyncImage` dispatch behind `IMAvatar` and `IMRemoteImage`. When
/// `url` is non-nil it loads the image and shows `success` **only** on
/// `.success`; every other phase (`.empty`, `.failure`, `@unknown`) — and a
/// `nil` url — render `fallback`. Each caller keeps its own image treatment
/// (`IMAvatar`: resizable/scaledToFill + shape clip; `IMRemoteImage`:
/// `aspectRatio(contentMode:)`) by supplying it in the `success` builder; the
/// framing/clip stay at the call site so they wrap the fallback too.
struct IMAsyncImageContent<Success: View, Fallback: View>: View {
    let url: URL?
    @ViewBuilder let success: (Image) -> Success
    @ViewBuilder let fallback: () -> Fallback

    var body: some View {
        if let url {
            AsyncImage(url: url) { phase in
                if case .success(let image) = phase {
                    success(image)
                } else {
                    fallback()
                }
            }
        } else {
            fallback()
        }
    }
}
