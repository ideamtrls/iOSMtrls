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

    /// Overlay the elevated-surface chrome shared by `CardModifier`,
    /// `IMFilledButtonBody`, and `IMToolbarButton`: a dark-mode-only
    /// `IMTheme.selectionRing` hairline drawn between the fill and the shadow,
    /// then the two-layer `.imElevation`. The conditional-dark counterpart to
    /// `.imHairline` — light mode lets the shadow separate the surface, so no
    /// hairline is drawn; dark mode adds it so a pure-black card registers
    /// against the near-black page.
    func imElevatedHairline<S: InsettableShape>(
        _ shape: S,
        elevation: IMElevation = .low
    ) -> some View {
        modifier(ElevatedHairlineModifier(shape: shape, elevation: elevation))
    }
}

/// Fuses the two things every elevated surface does together — the
/// dark-mode-only hairline overlay and the `.imElevation` shadow — so the
/// recipe lives in one place instead of being re-derived per primitive. The
/// overlay is applied before elevation, matching the hand-written order in
/// `CardModifier`, `IMFilledButtonBody`, and `IMToolbarButton`.
private struct ElevatedHairlineModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    let elevation: IMElevation
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .overlay {
                if colorScheme == .dark {
                    shape.strokeBorder(IMTheme.selectionRing, lineWidth: IMTheme.hairlineWidth)
                }
            }
            .imElevation(elevation)
    }
}

// MARK: - Previews

private struct HairlinePreviewContent: View {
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
