import SwiftUI

/// What a view's text sits on, so the library's text styles pick colors that
/// read on it.
///
/// Surfaces set it for their content: a solid card, button or tab surface is
/// `.surface`, a frosted or tinted one `.frosted`, and the art backdrop and art
/// rows `.art(_:)` in their tone. `IMTheme.Text.primary` and `.secondary`
/// resolve through it, so everything that sits on a surface — headers,
/// footers, empty states, buttons, row values — takes the right colors with
/// no caller code.
/// Outside any surface it is `.surface`: the page.
///
/// Set it yourself for a surface of your own with `.imContentBackground(_:)`.
public enum IMContentBackground: Sendable, Hashable {
    /// An opaque surface in the mode's colors: the page, or a solid card,
    /// sheet or button. Text takes the system's label colors.
    case surface
    /// Frost. Text takes the system's primary color, and
    /// `IMTheme.Frosted.secondaryText` for secondary text.
    case frosted
    /// Art washed toward a tone. Text takes that tone's colors, which read
    /// whatever the mode.
    case art(IMArtTone)
}

/// The lightness of washed art, which decides the text on it.
public enum IMArtTone: Sendable, Hashable {
    /// Light art: near-black text with a light shadow.
    case light
    /// Dark art: white text with a dark shadow.
    case dark

    /// The tone that follows a color scheme: light art in light mode, dark
    /// art in dark mode.
    public init(_ colorScheme: ColorScheme) {
        self = colorScheme == .dark ? .dark : .light
    }
}

extension EnvironmentValues {
    /// What the content sits on. Set by the library's surfaces; `.surface`
    /// outside them.
    @Entry public var imContentBackground: IMContentBackground = .surface

    /// Whether the nearest art surface's washes hold its secondary text at
    /// 4.5:1. When they don't (an app lowered them), secondary text on that
    /// art takes the tone's primary color.
    @Entry var imArtSecondaryHolds: Bool = true
}

extension View {
    /// Tells the text inside what it sits on, for a surface of your own: a
    /// branded backdrop, say, that is dark whatever the mode.
    ///
    /// ```swift
    /// FeedContent()
    ///     .imContentBackground(.art(.dark))
    ///     .background { BrandGradient() }
    /// ```
    public func imContentBackground(_ background: IMContentBackground) -> some View {
        environment(\.imContentBackground, background)
    }
}

/// A text color that resolves from the surface it sits on: the shape style
/// behind `IMTheme.Text.primary` and `IMTheme.Text.secondary`.
///
/// | Sits on | primary | secondary |
/// |---|---|---|
/// | `.surface` | the system's primary label | the system's secondary label |
/// | `.frosted` | the system's primary label | `IMTheme.Frosted.secondaryText` |
/// | `.art(.light)` | near-black | `#2C2C2E` |
/// | `.art(.dark)` | white | `#D1D1D6` |
///
/// On art the colors follow the art's tone, not the mode. Secondary text on
/// art an app washed too lightly to hold it at 4.5:1 takes the primary color.
/// A destructive label (a destructive ghost button) takes the overridable
/// `semantic.destructive` token on surfaces. On frost the stock red gives way
/// to a red that holds 4.5:1 there, `#A62528` in light mode and `#FF696B` in
/// dark, and an app's own token is used as given. On art it takes a red that
/// holds 4.5:1 in that tone: `#7A1C17` on light art, `#FFB5B0` on dark.
/// A tinted label or glyph (an icon button's on state) takes the accent,
/// and on frost `IMTheme.Frosted.tint`, which holds 4.5:1 there.
public struct IMTextStyle: ShapeStyle {
    enum Role: Sendable, Hashable {
        case primary, secondary, destructive, tint
    }

    let role: Role

    nonisolated init(_ role: Role) {
        self.role = role
    }

    public func resolve(in environment: EnvironmentValues) -> Color {
        switch environment.imContentBackground {
        case .surface:
            switch role {
            case .primary: Color.primary
            case .secondary: Color.secondary
            case .destructive: environment.imTokens.semantic.destructive
            case .tint: Color.accentColor
            }
        case .frosted:
            switch role {
            case .primary: Color.primary
            case .secondary: IMTheme.Frosted.secondaryText
            case .destructive:
                environment.imTokens.semantic.destructive == IMTheme.Semantic.destructive
                    ? IMTheme.TagInk.destructive
                    : environment.imTokens.semantic.destructive
            case .tint: IMTheme.Frosted.tint
            }
        case .art(let tone):
            switch role {
            case .primary: IMArtInk.primary(tone)
            case .secondary:
                environment.imArtSecondaryHolds ? IMArtInk.secondary(tone) : IMArtInk.primary(tone)
            case .destructive: IMArtInk.destructive(tone)
            case .tint: Color.accentColor
            }
        }
    }
}

extension IMTextStyle {
    /// A destructive label: the `semantic.destructive` token, with the reds
    /// that hold on frost and on art.
    static let destructive = IMTextStyle(.destructive)

    /// A tinted label or glyph: the accent, and `IMTheme.Frosted.tint` on
    /// frost.
    static let tint = IMTextStyle(.tint)
}

/// The text colors on art, fixed per tone so they read whatever the mode.
enum IMArtInk {
    static func primary(_ tone: IMArtTone) -> Color {
        tone == .light ? Color(.sRGB, white: 0) : Color(.sRGB, white: 1)
    }

    static func secondary(_ tone: IMArtTone) -> Color {
        tone == .light
            ? Color(.sRGB, red: 44 / 255, green: 44 / 255, blue: 46 / 255)
            : Color(.sRGB, red: 209 / 255, green: 209 / 255, blue: 214 / 255)
    }

    /// The system red's hue, dark enough on light art and light enough on
    /// dark art to hold 4.5:1 over the default washes' farthest pixel.
    static func destructive(_ tone: IMArtTone) -> Color {
        tone == .light
            ? Color(.sRGB, red: 122 / 255, green: 28 / 255, blue: 23 / 255)
            : Color(.sRGB, red: 255 / 255, green: 181 / 255, blue: 176 / 255)
    }
}
