import SwiftUI
import iOSMtrls

struct LegacyIMThemePage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imTheme",
        section: .foundations,
        title: "Theme",
        subtitle: "Colors · spacing · radius · elevation",
        intro: "The design vocabulary every other primitive composes on — surface and text colors, semantic tints, the spacing and radius scales, and the elevation shadow recipes.",
        systemImage: "paintpalette.fill"
    ) { LegacyIMThemePage() }

    var body: some View {
        LegacyComponentPage(entry: Self.entry) {
            legacyCatalogGroup(title: "Surface") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    legacyCatalogSwatch("Surface.primary", IMTheme.Surface.primary)
                    legacyCatalogSwatch("Surface.page", IMTheme.Surface.page)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Text & Icon") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    legacyCatalogSwatch("Text.primary", IMTheme.Text.primary, textColor: true)
                    legacyCatalogSwatch("Text.secondary", IMTheme.Text.secondary, textColor: true)
                    legacyCatalogSwatch("Icon.muted", IMTheme.Icon.muted, textColor: true)
                    legacyCatalogSwatch("Icon.disabled", IMTheme.Icon.disabled, textColor: true)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Decoration") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    legacyCatalogSwatch("selectionRing", IMTheme.selectionRing)
                    legacyCatalogSwatch("separator", IMTheme.separator)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Semantic") {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                    legacyCatalogSwatch("destructive", IMTheme.destructive)
                    legacyCatalogSwatch("success", IMTheme.success)
                    legacyCatalogSwatch("warning", IMTheme.warning)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Spacing") {
                HStack(spacing: IMTheme.Spacing.md) {
                    legacyCatalogSpacingChip("xxl", IMTheme.Spacing.xxl)
                    legacyCatalogSpacingChip("xl", IMTheme.Spacing.xl)
                    legacyCatalogSpacingChip("lg", IMTheme.Spacing.lg)
                    legacyCatalogSpacingChip("md", IMTheme.Spacing.md)
                    legacyCatalogSpacingChip("sm", IMTheme.Spacing.sm)
                    legacyCatalogSpacingChip("xs", IMTheme.Spacing.xs)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Radius") {
                HStack(spacing: IMTheme.Spacing.md) {
                    legacyCatalogRadiusChip("lg", IMTheme.Radius.lg)
                    legacyCatalogRadiusChip("md", IMTheme.Radius.md)
                    legacyCatalogRadiusChip("sm", IMTheme.Radius.sm)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }

            legacyCatalogGroup(title: "Elevation") {
                HStack(spacing: IMTheme.Spacing.lg) {
                    legacyCatalogElevationChip("medium", .medium)
                    legacyCatalogElevationChip("low", .low)
                    legacyCatalogElevationChip("none", .none)
                }
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
    }
}

struct LegacyIMTypographyPage: View {
    @MainActor static let entry = LegacyComponentEntry(
        id: "imTypography",
        section: .foundations,
        title: "Typography",
        subtitle: "Header components & the working type ramp",
        intro: "The two header components — IMPageHeader for screen titles, IMSectionHeader for uppercase group labels, both carrying the .imElevation(.text) legibility shadow — shown composed as on a real screen, plus the system type ramp from title down (largeTitle and callout omitted; nothing in the kit uses them).",
        systemImage: "textformat.size"
    ) { LegacyIMTypographyPage() }

    var body: some View {
        // No scaffold title and no group headers — every header on this page
        // is a specimen, and each names the component it renders.
        LegacyComponentPage(entry: Self.entry, showsTitle: false) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                IMPageHeader("Page Header")
                IMSectionHeader("Section Header")
            }
            .padding(.horizontal, IMTheme.Spacing.lg)

            // The ramp, largest to smallest. largeTitle and callout are
            // omitted — nothing in the kit uses them.
            VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                legacyCatalogTypeRow("title",       .title,       .title1)
                legacyCatalogTypeRow("title2",      .title2,      .title2)
                legacyCatalogTypeRow("title3",      .title3,      .title3)
                legacyCatalogTypeRow("headline",    .headline,    .headline)
                legacyCatalogTypeRow("body",        .body,        .body)
                legacyCatalogTypeRow("subheadline", .subheadline, .subheadline)
                legacyCatalogTypeRow("footnote",    .footnote,    .footnote)
                legacyCatalogTypeRow("caption",     .caption,     .caption1)
                legacyCatalogTypeRow("caption2",    .caption2,    .caption2)
            }
            .padding(.horizontal, IMTheme.Spacing.lg)
        }
    }
}

enum LegacyFoundationsPages {
    @MainActor static let entries: [LegacyComponentEntry] = [
        LegacyIMThemePage.entry,
        LegacyIMTypographyPage.entry,
    ]
}
