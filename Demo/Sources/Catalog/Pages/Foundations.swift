import SwiftUI
import iOSMtrls

struct IMThemePage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imTheme",
        section: .foundations,
        title: "Theme",
        subtitle: "Colors · spacing · radius · elevation",
        intro: "The design vocabulary every other primitive composes on — surface and text colors, semantic tints, the spacing and radius scales, and the elevation shadow recipes.",
        systemImage: "paintpalette.fill"
    ) { IMThemePage() }

    var body: some View {
        ComponentPage(entry: Self.entry) {
            catalogGroup(title: "Surface") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    catalogSwatch("Surface.primary", IMTheme.Surface.primary)
                    catalogSwatch("Surface.page", IMTheme.Surface.page)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Text & Icon") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    catalogSwatch("Text.primary", IMTheme.Text.primary, textColor: true)
                    catalogSwatch("Text.secondary", IMTheme.Text.secondary, textColor: true)
                    catalogSwatch("Icon.muted", IMTheme.Icon.muted, textColor: true)
                    catalogSwatch("Icon.disabled", IMTheme.Icon.disabled, textColor: true)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Decoration") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    catalogSwatch("selectionRing", IMTheme.selectionRing)
                    catalogSwatch("separator", IMTheme.separator)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Semantic") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    catalogSwatch("destructive", IMTheme.destructive)
                    catalogSwatch("success", IMTheme.success)
                    catalogSwatch("warning", IMTheme.warning)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Spacing") {
                HStack(spacing: IMTheme.Spacing.md) {
                    catalogSpacingChip("xxl", IMTheme.Spacing.xxl)
                    catalogSpacingChip("xl", IMTheme.Spacing.xl)
                    catalogSpacingChip("lg", IMTheme.Spacing.lg)
                    catalogSpacingChip("md", IMTheme.Spacing.md)
                    catalogSpacingChip("sm", IMTheme.Spacing.sm)
                    catalogSpacingChip("xs", IMTheme.Spacing.xs)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Radius") {
                HStack(spacing: IMTheme.Spacing.md) {
                    catalogRadiusChip("lg", IMTheme.Radius.lg)
                    catalogRadiusChip("md", IMTheme.Radius.md)
                    catalogRadiusChip("sm", IMTheme.Radius.sm)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            catalogGroup(title: "Elevation") {
                HStack(spacing: IMTheme.Spacing.lg) {
                    catalogElevationChip("medium", .medium)
                    catalogElevationChip("low", .low)
                    catalogElevationChip("none", .none)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct IMTypographyPage: View {
    @MainActor static let entry = ComponentEntry(
        id: "imTypography",
        section: .foundations,
        title: "Typography",
        subtitle: "Header components & the working type ramp",
        intro: "The two header components — IMPageHeader for screen titles, IMSectionHeader for uppercase group labels, both carrying the .imElevation(.text) legibility shadow — shown composed as on a real screen, plus the system type ramp from title down (largeTitle and callout omitted; nothing in the kit uses them).",
        systemImage: "textformat.size"
    ) { IMTypographyPage() }

    var body: some View {
        // No scaffold title and no group headers — every header on this page
        // is a specimen, and each names the component it renders.
        ComponentPage(entry: Self.entry, showsTitle: false) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMPageHeader("Page Header")
                IMSectionHeader("Section Header")
            }
            .padding(.horizontal, IMTheme.Spacing.lg)

            // The ramp, largest to smallest. largeTitle and callout are
            // omitted — nothing in the kit uses them.
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                catalogTypeRow("title",       .title,       .title1)
                catalogTypeRow("title2",      .title2,      .title2)
                catalogTypeRow("title3",      .title3,      .title3)
                catalogTypeRow("headline",    .headline,    .headline)
                catalogTypeRow("body",        .body,        .body)
                catalogTypeRow("subheadline", .subheadline, .subheadline)
                catalogTypeRow("footnote",    .footnote,    .footnote)
                catalogTypeRow("caption",     .caption,     .caption1)
                catalogTypeRow("caption2",    .caption2,    .caption2)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
    }
}

enum FoundationsPages {
    @MainActor static let entries: [ComponentEntry] = [
        IMThemePage.entry,
        IMTypographyPage.entry,
    ]
}
