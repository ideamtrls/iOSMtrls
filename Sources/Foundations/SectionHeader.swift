import SwiftUI

/// Section header that remains legible over a `IMBackdropBlur` via a two-layer
/// text-legibility shadow. Generic over any `Content` view so callers can
/// supply custom label content while the font weight, foreground color,
/// elevation shadow, and leading alignment remain on-system.
///
/// Use the `@ViewBuilder content` init for custom label content:
/// ```swift
/// IMSectionHeader { MyCustomBadgedLabel() }
/// ```
///
/// Use the string convenience init for the standard uppercased caption label:
/// ```swift
/// IMSectionHeader("Recents")
/// ```
public struct IMSectionHeader<Content: View>: View {
    /// Caller-supplied label content rendered inside the header treatment.
    @ViewBuilder public let content: Content

    /// Creates a section header with fully custom content. The caption-semibold
    /// font, `IMTheme.Text.primary` foreground, and `.imElevation(.text)`
    /// shadow are applied by the generic body; the content supplies only what
    /// sits inside that treatment.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content.imHeaderTreatment(font: .caption.weight(.semibold))
    }
}

// MARK: - String convenience

/// Concrete label used by the string convenience init. Renders the title
/// uppercased with slight tracking so the all-caps caption reads as a label
/// rather than shouting.
public struct IMSectionHeaderStringLabel: View {
    /// Raw title; uppercased at render time.
    let title: String

    /// Slight letterspacing so the uppercased caption reads as a label
    /// rather than shouting.
    private static let titleTracking: CGFloat = 0.5

    /// Creates the standard uppercased caption label from a raw title. Not for
    /// direct construction — reach for `IMSectionHeader(_:)`, which builds it.
    nonisolated init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title.uppercased())
            .tracking(Self.titleTracking)
            // Override Form's default uppercased styling so our cased text wins.
            .textCase(nil)
    }
}

extension IMSectionHeader where Content == IMSectionHeaderStringLabel {
    /// Creates a section header with the standard uppercased caption label
    /// from a string title — `IMSectionHeader("Title")`.
    ///
    /// The uppercase transform and tracking are applied here (Text-specific
    /// modifiers). The shared generic body contributes font, foreground, shadow,
    /// and leading alignment.
    nonisolated public init(_ title: String) {
        self.content = IMSectionHeaderStringLabel(title)
    }
}

// MARK: - Previews

struct SectionHeaderPreviewContent: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            // String convenience — uppercased, tracked caption.
            IMSectionHeader("Recents")

            // Custom content — caller supplies the label, the header
            // contributes font, foreground, shadow, and alignment.
            IMSectionHeader {
                HStack(spacing: IMTheme.Spacing.xs) {
                    Image(systemName: "star.fill")
                    Text("FAVORITES")
                    Spacer()
                    Text("12")
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMSectionHeader") {
    SectionHeaderPreviewContent()
}

#Preview("IMSectionHeader · Dark") {
    SectionHeaderPreviewContent()
        .preferredColorScheme(.dark)
}
