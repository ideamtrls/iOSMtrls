import SwiftUI

extension View {
    /// Overlay a `IMTheme.hairlineWidth`-thick stroke in the given shape and
    /// color. Standardizes the "0.5pt outline" idiom used by IMAvatar, the
    /// floating action button, and — only while solid, since a frosted
    /// surface takes the frosted edge instead — IMChipGroup, action-grid
    /// tiles, IMToast, IMBanner and IMAlert: same width across every
    /// primitive so the hairlines stay in lockstep.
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

    /// The `.imHairline` ring a transient or tiled surface draws around its
    /// card — action-grid tiles, the banner, the alert — only while that card
    /// is solid. A frosted or tinted card already outlines itself with the
    /// `IMTheme.Frosted.edge` hairline, so a `selectionRing` ring over it
    /// would double the edge. The look is read where the ring is attached,
    /// outside the card, so it is the card's own look (`\.imSurfaceLook`).
    func imSolidOutline<S: InsettableShape>(_ shape: S) -> some View {
        modifier(SolidOutlineModifier(shape: shape))
    }

    /// Paint the elevated-surface chrome shared by `CardModifier`,
    /// `IMFilledButtonBody` and `IMToolbarButton` around the receiver, in the
    /// look the app's surface setting gives a surface where it sits
    /// (`\.imSurfaceLook`: `IMTokens.surfaceFill` resolved on the
    /// `imContentBackground` here, solid under Reduce Transparency):
    ///
    /// - `.solid`: a `IMTheme.Surface.primary` fill of `shape` carrying the
    ///   two-layer `.imElevation` shadow as the background, and a
    ///   dark-mode-only `IMTheme.selectionRing` hairline overlaid on top. The
    ///   conditional-dark counterpart to `.imHairline` — light mode lets the
    ///   shadow separate the surface, so no hairline is drawn; dark mode adds
    ///   it so a pure-black card registers against the near-black page.
    /// - `.frosted`: the shadow cast outside `shape` only, then
    ///   `IMBackdropBlur` at `IMTheme.Frosted.blurRadius` clipped to `shape`,
    ///   then `IMTheme.Frosted.fill` over it, as the background; and the
    ///   `IMTheme.Frosted.edge` hairline overlaid in both modes, in place of
    ///   the dark-mode `selectionRing`.
    /// - `.tinted`: the shadow cast outside `shape` only, then the tint,
    ///   `IMTheme.Frosted.embeddedFill`, with no blur of its own over the
    ///   frost it sits on; and the `IMTheme.Frosted.edge` hairline in both
    ///   modes.
    ///
    /// It tells the receiver what it sits on: `.surface` when solid, frost
    /// (`.frosted`) when frosted or tinted, so text takes the frosted colors
    /// there and a surface nested in a frosted one tints in turn.
    ///
    /// The shadow is cast by a background shape alone, never by the
    /// receiver, so its offscreen passes cover one static shape instead of
    /// the whole content subtree — a press fade, a text change, or an
    /// animation inside the surface doesn't re-render the shadow. Anything
    /// the receiver puts in its own background (a filled button's press
    /// wash) sits above the fill in every look.
    ///
    /// The look changes only what one background and one overlay draw, so
    /// the receiver keeps its identity, and its state, when the look changes.
    /// A surface with a recipe of its own (the sheet card, `IMTabs`) draws
    /// the same parts, `ElevatedSurfaceBackground` and
    /// `ElevatedSurfaceEdge`, in a background and an overlay of its own.
    func imElevatedSurface<S: InsettableShape>(
        _ shape: S,
        elevation: IMElevation = .low
    ) -> some View {
        modifier(ElevatedSurfaceModifier(shape: shape, elevation: elevation, look: nil))
    }

    /// The elevated-surface chrome in `look` whatever the app's setting, for
    /// a surface whose look is fixed rather than resolved where it sits: the
    /// toast pill in a frosted app, and the segmented control's track. It
    /// draws `look` even under Reduce Transparency, so a caller passes a
    /// frosted or tinted look only once it knows the surface isn't solid, as
    /// both do after reading `\.imSurfaceLook`.
    func imElevatedSurface<S: InsettableShape>(
        _ shape: S,
        elevation: IMElevation = .low,
        look: IMSurfaceLook
    ) -> some View {
        modifier(ElevatedSurfaceModifier(shape: shape, elevation: elevation, look: look))
    }
}

/// Fuses the things every elevated surface does together — the fill, the
/// `.imElevation` shadow cast from the surface's shape, and the hairline
/// overlay — so the recipe lives in one place instead of being re-derived per
/// primitive. The look changes only what the one background and the one
/// overlay draw, so the receiver keeps its identity, and its state, when the
/// look changes (Reduce Transparency turned on, a new setting).
private struct ElevatedSurfaceModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    let elevation: IMElevation
    /// The look to draw whatever the setting, or `nil` for the one resolved
    /// here.
    let look: IMSurfaceLook?
    @Environment(\.imSurfaceLook) private var resolvedLook

    func body(content: Content) -> some View {
        let look = look ?? resolvedLook
        content
            // Solid: text on it takes the mode's colors, even over art.
            // Frosted or tinted: secondary text takes the frosted secondary
            // color, and a surface nested in it tints in turn.
            .imContentBackground(look == .solid ? .surface : .frosted)
            .background { ElevatedSurfaceBackground(shape: shape, elevation: elevation, look: look) }
            .overlay { ElevatedSurfaceEdge(shape: shape, look: look) }
    }
}

/// What an elevated surface draws behind its content in `look`: the opaque
/// `Surface.primary` fill casting the elevation shadow when solid; when
/// frosted, the shadow outside the shape only, the backdrop blur clipped to
/// the shape and `Frosted.fill`; when tinted, the shadow outside the shape
/// only and the tint, with no blur of its own. A surface with its own recipe
/// (the sheet card, the tabs) draws it in a background of its own, so its
/// content keeps its identity across looks too.
struct ElevatedSurfaceBackground<S: InsettableShape>: View {
    let shape: S
    let elevation: IMElevation
    let look: IMSurfaceLook

    var body: some View {
        switch look {
        case .solid:
            shape
                .fill(IMTheme.Surface.primary)
                .imElevation(elevation)
        case .frosted:
            ZStack {
                FrostedShadow(shape: shape, elevation: elevation)
                IMBackdropBlur(radius: IMTheme.Frosted.blurRadius)
                    .clipShape(shape)
                    .allowsHitTesting(false)
                shape.fill(IMTheme.Frosted.fill)
            }
        case .tinted:
            // No blur of its own: the frost it sits on shows through.
            ZStack {
                FrostedShadow(shape: shape, elevation: elevation)
                shape.fill(IMTheme.Frosted.embeddedFill)
            }
        }
    }
}

/// The hairline an elevated surface draws over its content in `look`: when
/// solid, a ring in dark mode only (the brighter `controlOutline` for a
/// control inside a solid card, else `selectionRing`); when frosted or
/// tinted, the `Frosted.edge` in both modes.
struct ElevatedSurfaceEdge<S: InsettableShape>: View {
    let shape: S
    let look: IMSurfaceLook
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.imControlSurface) private var isControl
    @Environment(\.imOnPrimarySurface) private var onPrimarySurface

    var body: some View {
        switch look {
        case .solid:
            if colorScheme == .dark {
                // A control inside a black card takes the brighter outline,
                // so it still reads as raised; on the page or on frost it
                // keeps the card's ring, like everything else there.
                shape.strokeBorder(isControl && onPrimarySurface ? IMTheme.controlOutline : IMTheme.selectionRing, lineWidth: IMTheme.hairlineWidth)
            }
        case .frosted, .tinted:
            shape.strokeBorder(IMTheme.Frosted.edge, lineWidth: IMTheme.hairlineWidth)
        }
    }
}

/// `.imSolidOutline`: the `.imHairline` ring while solid, nothing otherwise.
/// The ring comes and goes inside an overlay, so the receiver keeps its
/// identity (and its state) whatever the look.
private struct SolidOutlineModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.imSurfaceLook) private var look

    func body(content: Content) -> some View {
        content.overlay {
            if look == .solid {
                Color.clear.imHairline(shape)
            }
        }
    }
}

/// The elevation shadow of a frosted or tinted surface, outside its shape
/// only. A translucent fill can't cast the shadow itself (a shadow follows
/// its caster's alpha) and mustn't sit over one (it would show through the
/// fill, and the backdrop blur would sample it and darken the frost), so an
/// opaque copy of the shape casts the shadow and everything inside the shape
/// is masked away. The caster is inset by `casterInset` so its own
/// anti-aliased edge falls wholly inside the masked area and leaves no dark
/// fringe at the surface's edge.
private struct FrostedShadow<S: InsettableShape>: View {
    let shape: S
    let elevation: IMElevation

    /// Keeps the caster's edge 1.5 px (at 3x) inside the cut-out.
    private static var casterInset: CGFloat { 0.5 }

    var body: some View {
        shape
            .inset(by: Self.casterInset)
            .fill(Color.black)
            .imElevation(elevation)
            .mask {
                OutsideOf(shape: shape)
                    .fill(style: FillStyle(eoFill: true))
            }
            .allowsHitTesting(false)
    }
}

/// Everything around `shape` out to `reach` points past its frame: a rect
/// with the shape cut out (even-odd), so it masks a shadow down to the part
/// that falls outside the shape.
struct OutsideOf<S: Shape>: Shape {
    let shape: S

    /// Past the farthest any elevation's shadow reaches (`.medium`'s far
    /// layer: radius 28, 18 down).
    private static var reach: CGFloat { 100 }

    func path(in rect: CGRect) -> Path {
        var path = Path(rect.insetBy(dx: -Self.reach, dy: -Self.reach))
        path.addPath(shape.path(in: rect))
        return path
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

extension EnvironmentValues {
    /// Set by the controls that draw an elevated surface — filled buttons and
    /// toolbar chips — around that surface, so its dark-mode outline is
    /// `IMTheme.controlOutline` rather than a card's `selectionRing` when it
    /// sits on a `Surface.primary` surface (`imOnPrimarySurface`).
    @Entry var imControlSurface: Bool = false

    /// Set on the content of a surface painted in `Surface.primary` — a solid
    /// elevated `.imCard()` — so a control inside it, black on black in dark
    /// mode, takes the brighter `IMTheme.controlOutline`. On the page, or on
    /// frost (a sheet), a control's outline is the same `selectionRing` as a
    /// card's.
    @Entry var imOnPrimarySurface: Bool = false
}
