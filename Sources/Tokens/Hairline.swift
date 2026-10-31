import SwiftUI

extension View {
    /// Overlay a `IMTheme.hairlineWidth`-thick stroke in the given shape and
    /// color. Standardizes the "0.5pt outline" idiom used by Sheet, IMBanner,
    /// FAB, IMAvatar, and IMChipGroup — same width across every primitive so the
    /// hairlines stay in lockstep.
    ///
    /// ```
    /// .imHairline(Circle())
    /// .imHairline(RoundedRectangle(cornerRadius: IMTheme.Radius.lg), color: IMTheme.separator)
    /// ```
    public func imHairline<S: InsettableShape>(
        _ shape: S,
        color: Color = IMTheme.selectionRing,
        width: CGFloat = IMTheme.hairlineWidth
    ) -> some View {
        overlay(shape.strokeBorder(color, lineWidth: width))
    }

    /// Paint the elevated-surface chrome shared by `CardModifier`,
    /// `IMFilledButtonBody`, and `IMToolbarButton` around the receiver: a
    /// `IMTheme.Surface.primary` fill of `shape` carrying the two-layer
    /// `.imElevation` shadow as the background, and a dark-mode-only
    /// `IMTheme.selectionRing` hairline overlaid on top. The conditional-dark
    /// counterpart to `.imHairline` — light mode lets the shadow separate the
    /// surface, so no hairline is drawn; dark mode adds it so a pure-black
    /// card registers against the near-black page.
    ///
    /// The shadow is cast by the background shape alone, never by the
    /// receiver: the fill is opaque, so the silhouette is identical, but the
    /// shadow's offscreen passes cover one static shape instead of the whole
    /// content subtree — a press fade, a text change, or an animation inside
    /// the surface doesn't re-render the shadow.
    func imElevatedSurface<S: InsettableShape>(
        _ shape: S,
        elevation: IMElevation = .low
    ) -> some View {
        modifier(ElevatedSurfaceModifier(shape: shape, elevation: elevation))
    }
}

/// Fuses the three things every elevated surface does together — the fill,
/// the `.imElevation` shadow cast from that fill, and the dark-mode-only
/// hairline overlay — so the recipe lives in one place instead of being
/// re-derived per primitive.
private struct ElevatedSurfaceModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    let elevation: IMElevation
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .background {
                shape
                    .fill(IMTheme.Surface.primary)
                    .imElevation(elevation)
            }
            .overlay {
                if colorScheme == .dark {
                    shape.strokeBorder(IMTheme.selectionRing, lineWidth: IMTheme.hairlineWidth)
                }
            }
    }
}

// MARK: - Previews

struct HairlinePreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            Circle()
                .fill(IMTheme.Surface.primary)
                .frame(width: 64, height: 64)
                .imHairline(Circle())
                .imElevation(.low)

            RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous)
                .fill(IMTheme.Surface.primary)
                .frame(width: 200, height: 72)
                .imHairline(
                    RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous),
                    color: IMTheme.separator
                )
                .imElevation(.low)
        }
        .padding(IMTheme.Spacing.lg)
    }
}

#Preview("Hairline") {
    HairlinePreviewContent()
        .background(IMTheme.Surface.page)
}

#Preview("Hairline · Dark") {
    HairlinePreviewContent()
        .background(IMTheme.Surface.page)
        .preferredColorScheme(.dark)
}
