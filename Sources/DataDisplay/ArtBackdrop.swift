import SwiftUI

// MARK: - Art backdrop

/// Blur radius of the art backdrop: heavy enough that a cover reads as its
/// colours, never as its picture.
private let artBackdropBlurRadius: CGFloat = 120

/// Saturation boost after the blur, so the averaged colours stay vivid.
private let artBackdropSaturation: Double = 2.2

/// Black wash over the saturated blur, per colour scheme: white text holds
/// at least 4.5:1 against the backdrop's 90th-percentile luminance over every
/// cover and the artist photo in the Demo's Music scene. The light wash is
/// one step above the least that passes (0.13); the dark wash stays heavier.
///
/// There is no brightening step. SwiftUI's `brightness(_:)` is additive, so
/// any lift has to be paid back with more wash to hold the contrast, and
/// every lift measured left less colour than the wash alone.
private let artBackdropLightWash: Double = 0.14
private let artBackdropDarkWash: Double = 0.45

/// Substrate dissolve for `crossfading:` — the paused backdrop's timing, so a
/// screen's colour change reads the same whichever backdrop it uses. Bespoke
/// (not a token): a theme override must not distort a full-frame dissolve.
private let artBackdropCrossfade: Animation = .easeInOut(duration: 0.25)

extension View {
    /// Turns the receiver into an **art backdrop**: the art behind a screen,
    /// full-bleed, blurred very heavily, saturated, then dimmed by a black
    /// wash (heavier in dark mode) so white `imArtText()` stays legible over
    /// it.
    ///
    /// Apply it to the substrate — usually an `IMRemoteImage` with
    /// `cornerRadius: 0` — and stack the screen above it in a `ZStack`. The
    /// backdrop proposes the substrate the full-bleed frame and clips what
    /// overflows, so pass a substrate that fills the frame it's given (an
    /// `IMRemoteImage`, a gradient, a resizable image scaled to fill). The
    /// whole backdrop ignores the safe area, never takes touches, and is
    /// hidden from VoiceOver.
    ///
    /// ```swift
    /// ZStack {
    ///     IMRemoteImage(url: album.coverURL, cornerRadius: 0)
    ///         .imArtBackdrop()
    ///     AlbumPage(album)
    /// }
    /// ```
    public func imArtBackdrop() -> some View {
        modifier(IMArtBackdropModifier())
    }

    /// Art backdrop that also owns the substrate cross-dissolve. When `id`
    /// changes the substrate fades to its new content under the stable blur
    /// and wash — Reduce Motion–aware, so the swap is instant under
    /// `\.accessibilityReduceMotion` and the call site writes no animation
    /// code. See `imArtBackdrop()` for the recipe and the substrate rules.
    ///
    /// ```swift
    /// IMRemoteImage(url: current.coverURL, cornerRadius: 0)
    ///     .imArtBackdrop(crossfading: current.id)
    /// ```
    ///
    /// - Parameter id: Identity of the current substrate; a change crossfades it.
    public func imArtBackdrop<ID: Hashable>(crossfading id: ID) -> some View {
        modifier(IMArtBackdropCrossfadeModifier(id: id))
    }

    /// A picture as a whole app's background: the art backdrop, lifted toward
    /// white in light mode and pushed toward black in dark mode, so it suits
    /// the appearance. Text on it uses `IMTheme.Text.primary`, not `imArtText()`,
    /// and cards over it are usually frosted.
    ///
    /// By default the picture reads only as its colors. Lower `blur` to keep
    /// its subject recognizable, and lower `lightWash` and `darkWash`, from 0
    /// to 1, to let more of it show through. Check text on it when you do: a
    /// sharper, stronger picture gives text less to stand on.
    ///
    /// ```swift
    /// IMRemoteImage(url: url, cornerRadius: 0) { IMTheme.Surface.page }
    ///     .imPageBackdrop()
    ///
    /// IMRemoteImage(url: beans, cornerRadius: 0) { IMTheme.Surface.page }
    ///     .imPageBackdrop(blur: 8, lightWash: 0.5, darkWash: 0.4)
    /// ```
    public func imPageBackdrop(
        blur: CGFloat = 120,
        lightWash: Double = 0.6,
        darkWash: Double = 0.45
    ) -> some View {
        modifier(IMArtBackdropModifier(blur: blur, saturation: pageBackdropSaturation(blur: blur)))
            .modifier(IMPageBackdropWash(lightWash: lightWash, darkWash: darkWash))
    }

    /// The page backdrop, dissolving to new content when `id` changes.
    public func imPageBackdrop<ID: Hashable>(
        crossfading id: ID,
        blur: CGFloat = 120,
        lightWash: Double = 0.6,
        darkWash: Double = 0.45
    ) -> some View {
        modifier(IMArtBackdropCrossfadeModifier(id: id, blur: blur, saturation: pageBackdropSaturation(blur: blur)))
            .modifier(IMPageBackdropWash(lightWash: lightWash, darkWash: darkWash))
    }

    /// Styles text that sits directly on an art backdrop: white, with a tight
    /// and a soft black shadow so its edges hold over the brightest colours.
    /// Apply it to a `Text` or to a stack of them.
    public func imArtText() -> some View {
        modifier(IMArtTextModifier())
    }
}

/// The saturation boost makes up for the color a heavy blur averages away, so
/// it fades out as the blur comes down; a sharp picture keeps its own color.
private func pageBackdropSaturation(blur: CGFloat) -> Double {
    let share = min(max(Double(blur / artBackdropBlurRadius), 0), 1)
    return 1 + (artBackdropSaturation - 1) * share
}

/// Takes an art backdrop toward the page's appearance: lighter in light mode,
/// darker in dark mode.
private struct IMPageBackdropWash: ViewModifier {
    let lightWash: Double
    let darkWash: Double

    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.overlay {
            (colorScheme == .dark ? Color.black.opacity(darkWash) : Color.white.opacity(lightWash))
                .ignoresSafeArea()
        }
    }
}

/// Static art backdrop: the receiver run through the recipe.
private struct IMArtBackdropModifier: ViewModifier {
    var blur: CGFloat = artBackdropBlurRadius
    var saturation: Double = artBackdropSaturation

    func body(content: Content) -> some View {
        IMArtBackdropRecipe(blur: blur, saturation: saturation) { content }
    }
}

/// Crossfading art backdrop: the substrate re-identifies on `id` and
/// dissolves inside the recipe, so the blur and wash keep stable identity.
/// Reduce Motion drops the dissolve to an instant swap.
private struct IMArtBackdropCrossfadeModifier<ID: Hashable>: ViewModifier {
    let id: ID
    var blur: CGFloat = artBackdropBlurRadius
    var saturation: Double = artBackdropSaturation

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        IMArtBackdropRecipe(blur: blur, saturation: saturation) {
            ZStack {
                content
                    .id(id)
                    .transition(.opacity)
            }
        }
        .animation(tokens.motion.resolvedOrNil(artBackdropCrossfade, reduceMotion: reduceMotion), value: id)
    }
}

/// The art-backdrop recipe over any substrate: proposed the full-bleed frame
/// (an overlay of a clear base, so an oversized substrate can't grow the
/// caller's layout), clipped, blurred with opaque edges, saturated, then
/// washed with black. Full-bleed, untouchable, and hidden from VoiceOver.
private struct IMArtBackdropRecipe<Substrate: View>: View {
    let blur: CGFloat
    let saturation: Double
    let substrate: Substrate

    @Environment(\.colorScheme) private var colorScheme

    init(blur: CGFloat, saturation: Double, @ViewBuilder substrate: () -> Substrate) {
        self.blur = blur
        self.saturation = saturation
        self.substrate = substrate()
    }

    var body: some View {
        Color.clear
            .overlay { substrate }
            .clipped()
            .blur(radius: blur, opaque: true)
            .saturation(saturation)
            .overlay {
                Color.black.opacity(colorScheme == .dark ? artBackdropDarkWash : artBackdropLightWash)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - Art rows

/// How far one row's colour reaches past the midpoint to its neighbor, and so
/// half the height over which the two blend. About the blur radius, so the
/// blend reads as more of the same blur.
private let artRowBlend: CGFloat = 120

/// How far the first and last rows' colours run past the content: room for
/// overscroll and for content shorter than the screen.
private let artRowBleed: CGFloat = 1000

/// One row's substrate and where the row sits.
private struct IMArtRowEntry {
    let bounds: Anchor<CGRect>
    let substrate: AnyView
}

private struct IMArtRowsKey: PreferenceKey {
    static var defaultValue: [IMArtRowEntry] { [] }

    static func reduce(value: inout [IMArtRowEntry], nextValue: () -> [IMArtRowEntry]) {
        value += nextValue()
    }
}

extension View {
    /// Gives this row its own colour on an `imArtRows()` page: the substrate,
    /// through the art-backdrop recipe, sits behind the row and scrolls with
    /// it, blending into its neighbors' colours with no line between them.
    /// Pass a substrate that fills the frame it's given. Rows report in page
    /// order; a row outside an `imArtRows()` draws nothing extra.
    public func imArtRow<Substrate: View>(@ViewBuilder substrate: () -> Substrate) -> some View {
        let substrate = AnyView(substrate())
        return anchorPreference(key: IMArtRowsKey.self, value: .bounds) {
            [IMArtRowEntry(bounds: $0, substrate: substrate)]
        }
    }

    /// Draws the colours of the `imArtRow` rows inside the receiver, behind it
    /// and at its full width. Apply it to the scrolling content, outside its
    /// horizontal gutter, so the colour moves with the rows and nothing behind
    /// the page swaps as it scrolls. White `imArtText()` stays legible over it.
    ///
    /// ```swift
    /// ScrollView {
    ///     VStack {
    ///         ForEach(artists) { artist in
    ///             ArtistRow(artist)
    ///                 .imArtRow { IMRemoteImage(url: artist.imageURL, cornerRadius: 0) }
    ///         }
    ///     }
    ///     .padding(.horizontal, IMTheme.Spacing.lg)
    ///     .imArtRows()
    /// }
    /// ```
    public func imArtRows() -> some View {
        modifier(IMArtRowsModifier())
    }
}

private struct IMArtRowsModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.backgroundPreferenceValue(IMArtRowsKey.self) { rows in
            GeometryReader { proxy in
                IMArtRowsLayer(
                    rows: rows.map { (substrate: $0.substrate, frame: proxy[$0.bounds]) },
                    size: proxy.size
                )
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

/// Each row's substrate is blurred on its own, which keeps every blurred layer
/// small however long the page gets, then fades in over the row above it.
private struct IMArtRowsLayer: View {
    let rows: [(substrate: AnyView, frame: CGRect)]
    let size: CGSize

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(rows.indices, id: \.self) { index in
                band(index)
            }
            Color.black
                .opacity(colorScheme == .dark ? artBackdropDarkWash : artBackdropLightWash)
                .frame(width: size.width, height: size.height + 2 * artRowBleed)
                .offset(y: -artRowBleed)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private func band(_ index: Int) -> some View {
        let isFirst = index == rows.startIndex
        let isLast = index == rows.index(before: rows.endIndex)
        let top = isFirst ? -artRowBleed : midpoint(above: index) - artRowBlend
        let bottom = isLast ? size.height + artRowBleed : midpoint(above: index + 1) + artRowBlend
        let height = max(bottom - top, 1)
        let fade = isFirst ? 0 : min(2 * artRowBlend / height, 1)

        return Color.clear
            .overlay { rows[index].substrate }
            .frame(width: size.width, height: height)
            .clipped()
            .blur(radius: artBackdropBlurRadius, opaque: true)
            .saturation(artBackdropSaturation)
            .mask {
                LinearGradient(
                    stops: [.init(color: .clear, location: 0), .init(color: .black, location: fade)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .offset(y: top)
    }

    /// Halfway between row `index` and the row above it.
    private func midpoint(above index: Int) -> CGFloat {
        (rows[index - 1].frame.maxY + rows[index].frame.minY) / 2
    }
}

// MARK: - Art text

/// White text with the two art-text shadows: a tight one for the glyph edges
/// and a soft one that lifts the line off the backdrop.
private struct IMArtTextModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.30), radius: 1, x: 0, y: 1)
            .shadow(color: .black.opacity(0.28), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Previews

struct ArtBackdropPreviewContent: View {
    /// A colourful substrate, so the blur, the saturation boost, and the wash
    /// are easy to see.
    private var substrate: some View {
        LinearGradient(
            stops: [
                .init(color: .indigo, location: 0.0),
                .init(color: .purple, location: 0.35),
                .init(color: .pink,   location: 0.7),
                .init(color: .orange, location: 1.0),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        ZStack {
            substrate.imArtBackdrop()

            VStack(spacing: IMTheme.Spacing.xs) {
                Text("Street Fight")
                    .font(.title3.bold())
                Text("American Food · 3 songs · 11 min")
                    .font(.footnote.weight(.medium))
            }
            .imArtText()
        }
    }
}

#Preview("Art Backdrop") {
    ArtBackdropPreviewContent()
}

#Preview("Art Backdrop · Dark") {
    ArtBackdropPreviewContent()
        .preferredColorScheme(.dark)
}
