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

    /// Styles text that sits directly on an art backdrop: white, with a tight
    /// and a soft black shadow so its edges hold over the brightest colours.
    /// Apply it to a `Text` or to a stack of them.
    public func imArtText() -> some View {
        modifier(IMArtTextModifier())
    }
}

/// Static art backdrop: the receiver run through the recipe.
private struct IMArtBackdropModifier: ViewModifier {
    func body(content: Content) -> some View {
        IMArtBackdropRecipe { content }
    }
}

/// Crossfading art backdrop: the substrate re-identifies on `id` and
/// dissolves inside the recipe, so the blur and wash keep stable identity.
/// Reduce Motion drops the dissolve to an instant swap.
private struct IMArtBackdropCrossfadeModifier<ID: Hashable>: ViewModifier {
    let id: ID

    @Environment(\.imTokens) private var tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        IMArtBackdropRecipe {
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
    let substrate: Substrate

    @Environment(\.colorScheme) private var colorScheme

    init(@ViewBuilder substrate: () -> Substrate) {
        self.substrate = substrate()
    }

    var body: some View {
        Color.clear
            .overlay { substrate }
            .clipped()
            .blur(radius: artBackdropBlurRadius, opaque: true)
            .saturation(artBackdropSaturation)
            .overlay {
                Color.black.opacity(colorScheme == .dark ? artBackdropDarkWash : artBackdropLightWash)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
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
