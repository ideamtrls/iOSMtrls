import SwiftUI

/// Large, screen-level title header — the page-title counterpart to
/// `IMSectionHeader`. Generic over any `Content` view so callers can supply
/// custom label content while the title font, foreground color, legibility
/// shadow, and leading alignment stay on-system.
///
/// Carries the same two-layer `.imElevation(.text)` shadow as `IMSectionHeader`,
/// so the title stays legible over a `IMBackdropBlur`.
///
/// String convenience for the common case:
/// ```swift
/// IMPageHeader("Library")
/// ```
///
/// Or supply custom content:
/// ```swift
/// IMPageHeader { Label("Inbox", systemImage: "tray") }
/// ```
public struct IMPageHeader<Content: View>: View {
    /// Caller-supplied label content rendered inside the header treatment.
    @ViewBuilder public let content: Content

    /// Creates a page header with fully custom content. The title font,
    /// `IMTheme.Text.primary` foreground, and `.imElevation(.text)` legibility
    /// shadow are applied by the generic body; the content supplies only what
    /// sits inside that treatment.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content.imHeaderTreatment(font: .title.weight(.bold))
    }
}

// MARK: - String convenience

extension IMPageHeader where Content == Text {
    /// Creates a page header from a raw title string — the common case. Unlike
    /// `IMSectionHeader`, the title renders as-is (no uppercasing): a page title
    /// reads as a heading, not a label.
    nonisolated public init(_ title: String) {
        self.content = Text(title)
    }
}

// MARK: - Previews

struct PageHeaderPreviewContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.lg) {
            // String convenience — the title, rendered as-is.
            IMPageHeader("Library")

            // Custom content — caller supplies the label, the header
            // contributes font, foreground, shadow, and alignment.
            IMPageHeader {
                HStack(spacing: IMTheme.Spacing.sm) {
                    Image(systemName: "tray.full")
                    Text("Inbox")
                    Spacer()
                }
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(IMTheme.Surface.page)
    }
}

#Preview("IMPageHeader") {
    PageHeaderPreviewContent()
}

#Preview("IMPageHeader · Dark") {
    PageHeaderPreviewContent()
        .preferredColorScheme(.dark)
}
