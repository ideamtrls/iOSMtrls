import SwiftUI

// Art behind a screen: one picture under the whole screen (the art backdrop)
// or one picture per row (art rows). Both run the same recipe — a heavy
// blur, a saturation boost, then a wash toward the mode (white in light mode,
// black in dark mode) — over the page color, and both tell the content on
// them that it sits on art in the mode's tone, so its text picks colors that
// read there.

// MARK: - Recipe constants

/// Blur radius of the art: heavy enough that a cover reads as its colors,
/// never as its picture.
private let artBlurRadius: CGFloat = 120

/// Saturation boost after the blur, so the averaged colors stay vivid.
private let artSaturation: Double = 2.2

/// Saturation boost after the wash, which a white or black wash takes out of
/// the colors. Measured over black, white and saturated covers and their
/// blends, the wash's worst case holds through it (`ArtWashTests`).
private let artLightWashSaturation: Double = 1.8
private let artDarkWashSaturation: Double = 1.6

/// The least light wash that holds the art's secondary text (`#2C2C2E`) at
/// 4.5:1 over a black cover, and the least dark wash that holds its dark
/// secondary (`#D1D1D6`) at 4.5:1 over a white cover. Below them, secondary
/// text on that art takes the primary color.
private let artSecondaryLightWash: Double = 0.58
private let artSecondaryDarkWash: Double = 0.65

/// How far one row's color reaches past the midpoint to its neighbor, and so
/// half the height over which the two blend. About the blur radius, so the
/// blend reads as more of the same blur.
private let artRowBlend: CGFloat = 120

/// How far the art rows' layer runs past the content: room for the first
/// and last rows' colors to run on past them, into overscroll and below
/// content shorter than the screen.
private let artRowBleed: CGFloat = 1000

/// Picture dissolve — the paused backdrop's timing, so a screen's color
/// change reads the same whichever backdrop it uses. Bespoke (not a token):
/// a theme override must not distort a full-frame dissolve.
private let artCrossfade: Animation = .easeInOut(duration: 0.25)

/// The saturation boosts make up for the color a heavy blur and a wash take
/// out, so they fade out as the blur comes down: a sharp picture keeps its
/// own color.
private func artBoost(_ boost: Double, blur: CGFloat) -> Double {
    let share = min(max(Double(blur / artBlurRadius), 0), 1)
    return 1 + (boost - 1) * share
}

// MARK: - Art backdrop

extension View {
    /// Puts art behind this view: the `substrate`, full-bleed, blurred very
    /// heavily, saturated, then washed toward the mode — white in light mode,
    /// black in dark mode — so the screen stays light in light mode and dark
    /// in dark mode whatever the art. Apply it to the screen's content (a
    /// scroll view, or a view that fills the screen); the art fills the
    /// screen behind it, ignoring the safe area, never takes touches, and is
    /// hidden from VoiceOver.
    ///
    /// The content learns it sits on art (`IMContentBackground.art`), in the
    /// mode's tone unless you pass `tone`, so `IMTheme.Text` styles,
    /// `imArtText()`, headers, footers, empty states and ghost buttons on it
    /// pick colors that read there. With the default washes the art's
    /// primary text holds at least 8.5:1 and its secondary text at least
    /// 5.5:1 over any picture, a white or black one included.
    ///
    /// Where there's no picture — the substrate draws nothing yet, or is
    /// clear — the page color shows. Pass a substrate that fills the frame
    /// it's given and draws nothing until its picture is ready, such as an
    /// `IMRemoteImage` with a clear fallback; or use `imArtBackdrop(url:)`,
    /// which also keeps the last picture until the next one is ready.
    ///
    /// Lower `blur` to keep the picture's subject recognizable, and lower the
    /// washes, from 0 to 1, to let more of it show through. Below the default
    /// washes the art no longer guarantees its text: pass the `tone` the
    /// picture actually has, and check the text. Frosted glass over art you
    /// wash less is yours to check too.
    ///
    /// ```swift
    /// AlbumPage(album)
    ///     .imArtBackdrop {
    ///         IMRemoteImage(url: album.coverURL, cornerRadius: 0) { Color.clear }
    ///     }
    ///
    /// ShopPage()
    ///     .imArtBackdrop(blur: 8, lightWash: 0.5, darkWash: 0.6) { beans }
    /// ```
    ///
    /// - Parameters:
    ///   - blur: The blur radius, in points. 120 reads as colors only.
    ///   - lightWash: The white wash in light mode, 0 to 1.
    ///   - darkWash: The black wash in dark mode, 0 to 1.
    ///   - tone: The art's tone, for art the washes don't decide (sharp art,
    ///     lowered washes). `nil` follows the mode.
    ///   - substrate: The picture.
    public func imArtBackdrop<Substrate: View>(
        blur: CGFloat = 120,
        lightWash: Double = 0.7,
        darkWash: Double = 0.7,
        tone: IMArtTone? = nil,
        @ViewBuilder substrate: () -> Substrate
    ) -> some View {
        modifier(IMArtBackdropModifier(
            wash: IMArtWash(blur: blur, light: lightWash, dark: darkWash),
            tone: tone,
            substrate: substrate()
        ))
    }

    /// The art backdrop, dissolving its picture when `id` changes, under a
    /// stable blur and wash — Reduce Motion–aware, so the swap is instant
    /// under `\.accessibilityReduceMotion` and the call site writes no
    /// animation code. See `imArtBackdrop(blur:lightWash:darkWash:tone:substrate:)`.
    ///
    /// ```swift
    /// PlayerContent()
    ///     .imArtBackdrop(crossfading: album.id) {
    ///         IMRemoteImage(url: album.coverURL, cornerRadius: 0) { Color.clear }
    ///     }
    /// ```
    public func imArtBackdrop<ID: Hashable, Substrate: View>(
        crossfading id: ID,
        blur: CGFloat = 120,
        lightWash: Double = 0.7,
        darkWash: Double = 0.7,
        tone: IMArtTone? = nil,
        @ViewBuilder substrate: () -> Substrate
    ) -> some View {
        modifier(IMArtBackdropModifier(
            wash: IMArtWash(blur: blur, light: lightWash, dark: darkWash),
            tone: tone,
            substrate: IMArtCrossfade(id: id, picture: substrate())
        ))
    }

    /// The art backdrop for the picture at `url`, loaded through the
    /// library's image pipeline. The page color shows until the first
    /// picture is ready; after that a new `url` keeps the last picture until
    /// its own is ready, then dissolves to it. A `nil` url is no art: the
    /// page color. See `imArtBackdrop(blur:lightWash:darkWash:tone:substrate:)`.
    public func imArtBackdrop(
        url: URL?,
        blur: CGFloat = 120,
        lightWash: Double = 0.7,
        darkWash: Double = 0.7,
        tone: IMArtTone? = nil
    ) -> some View {
        modifier(IMArtBackdropModifier(
            wash: IMArtWash(blur: blur, light: lightWash, dark: darkWash),
            tone: tone,
            substrate: IMArtPicture(url: url)
        ))
    }

    /// Styles text that sits directly on art: the art's primary color, with
    /// a tight and a soft shadow so its edges hold over the brightest and
    /// darkest colors — near-black with a light shadow on light art, white
    /// with a dark shadow on dark art. The tone is the art's
    /// (`IMContentBackground.art`), or the mode's elsewhere. Apply it to a
    /// `Text` or a stack of them; the font is yours.
    public func imArtText() -> some View {
        modifier(IMArtTextModifier())
    }
}

/// The washes and blur of one art surface.
struct IMArtWash: Equatable {
    let blur: CGFloat
    let light: Double
    let dark: Double

    /// Whether these washes hold the art's secondary text in `colorScheme`.
    func holdsSecondary(in colorScheme: ColorScheme) -> Bool {
        colorScheme == .dark ? dark >= artSecondaryDarkWash : light >= artSecondaryLightWash
    }
}

/// Tells the content on an art surface what it sits on: art in `tone`, or
/// in the mode's tone, and whether the washes hold its secondary text.
private struct IMArtSurfaceModifier: ViewModifier {
    let wash: IMArtWash
    let tone: IMArtTone?

    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let modeTone = IMArtTone(colorScheme)
        let tone = tone ?? modeTone
        content
            .imContentBackground(.art(tone))
            // A tone the app chose over the mode's is the app's to vouch for.
            .environment(\.imArtSecondaryHolds, tone != modeTone || wash.holdsSecondary(in: colorScheme))
            .transformPreference(IMArtTonePreferenceKey.self) { $0 = $0 ?? tone }
    }
}

/// `imArtBackdrop`: the content on art, the art behind it.
private struct IMArtBackdropModifier<Substrate: View>: ViewModifier {
    let wash: IMArtWash
    let tone: IMArtTone?
    let substrate: Substrate

    func body(content: Content) -> some View {
        content
            .modifier(IMArtSurfaceModifier(wash: wash, tone: tone))
            .background {
                IMArtBlur(blur: wash.blur) { substrate }
                    .modifier(IMArtWashModifier(wash: wash))
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// A picture blurred with opaque edges and saturated, proposed its full frame
/// (an overlay of a clear base, so an oversized picture can't grow the
/// layout) and clipped to it. Where the picture draws nothing, the result is
/// clear.
private struct IMArtBlur<Picture: View>: View {
    let blur: CGFloat
    let picture: Picture

    init(blur: CGFloat, @ViewBuilder picture: () -> Picture) {
        self.blur = blur
        self.picture = picture()
    }

    var body: some View {
        Color.clear
            .overlay { picture }
            .clipped()
            .blur(radius: blur, opaque: true)
            .saturation(artBoost(artSaturation, blur: blur))
    }
}

/// The wash over blurred art, toward the mode, then a saturation boost to
/// win back some of the color the wash took, all over the page color. The
/// wash lands only where there's art (`sourceAtop` in one compositing
/// group), so where the art is clear the page color shows exactly.
private struct IMArtWashModifier: ViewModifier {
    let wash: IMArtWash

    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let isDark = colorScheme == .dark
        ZStack {
            content
            (isDark ? Color.black.opacity(wash.dark) : Color.white.opacity(wash.light))
                .blendMode(.sourceAtop)
        }
        .compositingGroup()
        .saturation(artBoost(isDark ? artDarkWashSaturation : artLightWashSaturation, blur: wash.blur))
        .background(IMTheme.Surface.page)
    }
}

/// A picture that dissolves to new content when `id` changes, Reduce
/// Motion–aware.
private struct IMArtCrossfade<ID: Hashable, Picture: View>: View {
    let id: ID
    let picture: Picture

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            picture
                .id(id)
                .transition(.opacity)
        }
        .animation(tokens.motion.resolvedOrNil(artCrossfade, reduceMotion: reduceMotion), value: id)
    }
}

/// The picture at `url`, filling its frame, from the image pipeline at the
/// frame's size times the display scale. It keeps the last picture it showed
/// until the next one is ready (a new url, or the frame's new size), then
/// dissolves to it (instantly under Reduce Motion); it draws nothing before
/// its first picture and for a `nil` url.
private struct IMArtPicture: View {
    let url: URL?

    var body: some View {
        GeometryReader { proxy in
            IMArtPictureContent(url: url, size: proxy.size)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

private struct IMArtPictureContent: View {
    let url: URL?
    let size: CGSize

    @State private var shown: Shown?

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.displayScale) private var displayScale

    private struct Shown {
        let request: IMImageRequest
        let image: UIImage
    }

    var body: some View {
        let request = url.flatMap { IMImageRequest(url: $0, pointSize: size, scale: displayScale) }
        let picture = current(for: request)
        ZStack {
            if let picture {
                Image(uiImage: picture.image)
                    .resizable()
                    .scaledToFill()
                    .id(picture.request.url)
                    .transition(.opacity)
            }
        }
        .animation(tokens.motion.resolvedOrNil(artCrossfade, reduceMotion: reduceMotion), value: picture?.request.url)
        .task(id: request) {
            guard let request else {
                if url == nil { shown = nil }
                return
            }
            if shown?.request == request { return }
            guard let image = try? await IMImagePipeline.shared.image(for: request),
                  !Task.isCancelled else { return }
            shown = Shown(request: request, image: image)
        }
    }

    /// The request's picture if it's at hand (loaded, or in the pipeline's
    /// cache), else the last one shown — none for a `nil` url.
    private func current(for request: IMImageRequest?) -> Shown? {
        guard url != nil else { return nil }
        guard let request else { return shown }
        if let shown, shown.request == request { return shown }
        if let cached = IMImagePipeline.shared.cachedImage(for: request) {
            return Shown(request: request, image: cached)
        }
        return shown
    }
}

// MARK: - Art rows

/// One row's picture and where the row sits, under the row's own identity:
/// its band keeps its picture while the rows around it come and go.
struct IMArtRowEntry {
    let id: UUID
    let bounds: Anchor<CGRect>
    let substrate: AnyView
}

struct IMArtRowsKey: PreferenceKey {
    static var defaultValue: [IMArtRowEntry] { [] }

    static func reduce(value: inout [IMArtRowEntry], nextValue: () -> [IMArtRowEntry]) {
        value += nextValue()
    }
}

/// `imArtRow`: the row reports its picture and bounds, under an identity of
/// its own.
private struct IMArtRowModifier: ViewModifier {
    let substrate: AnyView

    @State private var id = UUID()

    func body(content: Content) -> some View {
        content.anchorPreference(key: IMArtRowsKey.self, value: .bounds) { [id, substrate] in
            [IMArtRowEntry(id: id, bounds: $0, substrate: substrate)]
        }
    }
}

extension View {
    /// Gives this row its own color on an `imArtRows()` page: the picture,
    /// through the art recipe, sits behind the row and scrolls with it,
    /// blending into its neighbors' colors with no line between them. Pass a
    /// picture that fills the frame it's given and draws nothing until it's
    /// ready (the page color shows there), or use `imArtRow(url:)`. Rows
    /// report in page order, from an eager stack or a lazy one; a row
    /// outside an `imArtRows()` draws nothing extra.
    public func imArtRow<Substrate: View>(@ViewBuilder substrate: () -> Substrate) -> some View {
        modifier(IMArtRowModifier(substrate: AnyView(substrate())))
    }

    /// Gives this row the picture at `url`, loaded through the library's
    /// image pipeline. The row's band keeps its last picture until a new
    /// `url`'s is ready, then dissolves to it; before its first picture, and
    /// for a `nil` url, it is the page color.
    public func imArtRow(url: URL?) -> some View {
        imArtRow { IMArtPicture(url: url) }
    }

    /// Draws the colors of the `imArtRow` rows inside the receiver, behind it
    /// and at its full width, washed toward the mode like the art backdrop:
    /// light in light mode, dark in dark mode. Apply it to the scrolling
    /// content, outside its horizontal gutter, so the color moves with the
    /// rows and nothing behind the page swaps as it scrolls. The content
    /// learns it sits on art in the mode's tone (or `tone`), so text on it
    /// picks colors that read there. With no rows — still loading, or empty —
    /// it is the page color.
    ///
    /// The rows can sit in a `LazyVStack`, so a feed of any length lays out
    /// only the rows near the screen: the layer draws the bands of the rows
    /// laid out, each as it would with every row laid out. Past the first
    /// and last of them the color runs on, then fades into the page color.
    ///
    /// The washes and `tone` work as on `imArtBackdrop`: below the defaults
    /// the art no longer guarantees its text, and frosted glass over art you
    /// wash less is yours to check.
    ///
    /// ```swift
    /// ScrollView {
    ///     LazyVStack {
    ///         ForEach(episodes) { episode in
    ///             EpisodeRow(episode)
    ///                 .imArtRow(url: episode.artURL)
    ///         }
    ///     }
    ///     .padding(.horizontal, IMTheme.Spacing.lg)
    ///     .imArtRows()
    /// }
    /// ```
    public func imArtRows(
        lightWash: Double = 0.7,
        darkWash: Double = 0.7,
        tone: IMArtTone? = nil
    ) -> some View {
        modifier(IMArtRowsModifier(wash: IMArtWash(blur: artBlurRadius, light: lightWash, dark: darkWash), tone: tone))
    }
}

private struct IMArtRowsModifier: ViewModifier {
    let wash: IMArtWash
    let tone: IMArtTone?

    func body(content: Content) -> some View {
        content
            .modifier(IMArtSurfaceModifier(wash: wash, tone: tone))
            .backgroundPreferenceValue(IMArtRowsKey.self) { rows in
                GeometryReader { proxy in
                    IMArtRowsLayer(
                        rows: rows.map { .init(id: $0.id, substrate: $0.substrate, frame: proxy[$0.bounds]) },
                        size: proxy.size,
                        wash: wash
                    )
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
    }
}

/// Each row's picture is blurred on its own, over the row and out to where
/// it meets its neighbors, which keeps every blurred layer small however
/// long the page gets. A band fades in where the row above's fades out, and
/// the bands add (`plusLighter`), so their weights sum to one down the page:
/// two pictures cross-fade with no dip, and a band with no picture yet fades
/// its neighbors into the page color instead of cutting them off. One wash
/// lands over the blended bands, so it holds wherever two colors meet.
///
/// Past the first and last rows laid out (the page's ends, or the edges of
/// what a lazy stack has laid out) run copies of them, each flipped against
/// the next, for at least `2 × artRowBlend`, and then a blank band: the
/// color runs on past the rows and then fades into the page color, and a
/// row's band is the same whether its neighbor is laid out or not. The layer
/// runs `artRowBleed` past the content at both ends, on the page color.
private struct IMArtRowsLayer: View {
    struct Row {
        let id: UUID
        let substrate: AnyView
        let frame: CGRect
    }

    let rows: [Row]
    let size: CGSize
    let wash: IMArtWash

    /// A row, a copy of the first or last row past it (numbered outward,
    /// negative above), or the blank band past those.
    private enum BandID: Hashable {
        case row(UUID)
        case copy(UUID, Int)
        case blank(above: Bool)
    }

    private struct Band {
        let id: BandID
        let substrate: AnyView?
        let flipped: Bool
        let frame: CGRect
    }

    var body: some View {
        let bands = bands
        ZStack(alignment: .topLeading) {
            ForEach(Array(bands.enumerated()), id: \.element.id) { band in
                if let substrate = band.element.substrate {
                    self.band(band.offset, of: bands, substrate: substrate)
                        .blendMode(.plusLighter)
                }
            }
        }
        .compositingGroup()
        .frame(width: size.width, height: size.height + 2 * artRowBleed, alignment: .topLeading)
        .modifier(IMArtWashModifier(wash: wash))
        .offset(y: -artRowBleed)
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    /// The rows, with the copies and blank bands past each end. A copy has
    /// its row's size and spacing, so its picture is the row's own, at the
    /// same size.
    private var bands: [Band] {
        guard let first = rows.first, let last = rows.last else { return [] }
        func gap(_ upper: Row, _ lower: Row) -> CGFloat { max(lower.frame.minY - upper.frame.maxY, 0) }
        func past(_ row: Row, gap: CGFloat, above: Bool) -> [Band] {
            let pitch = max(row.frame.height + gap, 1)
            let count = min(max(Int((2 * artRowBlend / pitch).rounded(.up)), 1), 6)
            return (1...(count + 1)).map { step in
                let frame = row.frame.offsetBy(dx: 0, dy: (above ? -1 : 1) * CGFloat(step) * pitch)
                guard step <= count else { return Band(id: .blank(above: above), substrate: nil, flipped: false, frame: frame) }
                return Band(id: .copy(row.id, above ? -step : step), substrate: row.substrate, flipped: !step.isMultiple(of: 2), frame: frame)
            }
        }
        let above = past(first, gap: rows.count > 1 ? gap(first, rows[1]) : 0, above: true)
        let below = past(last, gap: rows.count > 1 ? gap(rows[rows.count - 2], last) : 0, above: false)
        return above.reversed()
            + rows.map { Band(id: .row($0.id), substrate: $0.substrate, flipped: false, frame: $0.frame) }
            + below
    }

    /// Band `index`'s picture, in layer coordinates (the content's top is at
    /// `artRowBleed`), from halfway to the band above less `artRowBlend` to
    /// halfway to the band below plus `artRowBlend`. Its weight is
    /// `rise(index) - rise(index + 1)`: it rises across the midpoint above it
    /// and falls across the one below, each over `2 × artRowBlend`, so the
    /// bands' weights sum to one. Bands with a picture are never the first
    /// or last: those are blank.
    private func band(_ index: Int, of bands: [Band], substrate: AnyView) -> some View {
        func midpoint(above band: Int) -> CGFloat {
            (bands[band - 1].frame.maxY + bands[band].frame.minY) / 2
        }
        func rise(_ band: Int, at y: CGFloat) -> CGFloat {
            min(max((y - midpoint(above: band) + artRowBlend) / (2 * artRowBlend), 0), 1)
        }
        let top = midpoint(above: index) - artRowBlend
        let bottom = midpoint(above: index + 1) + artRowBlend
        let height = max(bottom - top, 1)
        let stops = [top, midpoint(above: index) + artRowBlend, midpoint(above: index + 1) - artRowBlend, bottom]
            .map { min(max($0, top), bottom) }
            .sorted()
            .map { y in
                Gradient.Stop(
                    color: .black.opacity(rise(index, at: y) - rise(index + 1, at: y)),
                    location: (y - top) / height
                )
            }

        return IMArtBlur(blur: artBlurRadius) { substrate }
            .frame(width: size.width, height: height)
            .scaleEffect(x: 1, y: bands[index].flipped ? -1 : 1)
            .mask {
                LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
            }
            .offset(y: top + artRowBleed)
    }
}

// MARK: - Art text

/// The art's primary color with the art-text shadows.
private struct IMArtTextModifier: ViewModifier {
    @Environment(\.imContentBackground) private var background
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let tone: IMArtTone = if case .art(let tone) = background { tone } else { IMArtTone(colorScheme) }
        content
            .foregroundStyle(IMArtInk.primary(tone))
            .imArtTextShadow(tone)
    }
}

extension View {
    /// Two shadows in the tone opposite the text: a tight one for the glyph
    /// edges and a soft one that lifts the line off the art. Black under the
    /// white text of dark art, white under the near-black text of light art.
    func imArtTextShadow(_ tone: IMArtTone) -> some View {
        let shadow = tone == .dark ? Color.black : Color.white
        return self
            .shadow(color: shadow.opacity(tone == .dark ? 0.30 : 0.45), radius: 1, x: 0, y: 1)
            .shadow(color: shadow.opacity(tone == .dark ? 0.28 : 0.40), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Tone up the tree

/// The tone of the art a view sits on, reported up the tree by the art
/// backdrop and art rows, so chrome drawn outside the content — the art
/// panel's bar, the status bar — follows it. The first report wins: the
/// art nearest the top of the tree.
struct IMArtTonePreferenceKey: PreferenceKey {
    static let defaultValue: IMArtTone? = nil

    static func reduce(value: inout IMArtTone?, nextValue: () -> IMArtTone?) {
        value = value ?? nextValue()
    }
}

// MARK: - Previews

/// Text on art over a mostly white and a mostly black picture: the wash keeps
/// both light in light mode and dark in dark mode, and the text follows.
struct ArtBackdropPreviewContent: View {
    var body: some View {
        VStack(spacing: 0) {
            sample("Snow", detail: "A white cover", picture: Color(white: 0.97))
            sample("Night", detail: "A black cover", picture: Color(white: 0.03))
            sample("Street Fight", detail: "American Food · 3 songs", picture: LinearGradient(
                colors: [.indigo, .purple, .pink, .orange],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
        }
    }

    private func sample(_ title: String, detail: String, picture: some View) -> some View {
        VStack(spacing: IMTheme.Spacing.xs) {
            Text(title)
                .font(.title3.bold())
            Text(detail)
                .font(.footnote.weight(.medium))
        }
        .imArtText()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imArtBackdrop { picture }
        .clipped()
    }
}

#Preview("Art Backdrop") {
    ArtBackdropPreviewContent()
}

#Preview("Art Backdrop · Dark") {
    ArtBackdropPreviewContent()
        .preferredColorScheme(.dark)
}
