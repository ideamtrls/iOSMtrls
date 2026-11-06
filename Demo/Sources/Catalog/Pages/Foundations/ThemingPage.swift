import SwiftUI
import iOSMtrls

struct ThemingPage: View {
    static let entry = ComponentEntry(
        id: "theming",
        category: .foundations,
        title: "Theming",
        summary: "Re-tune style tokens, keep the signature look",
        systemImage: "slider.horizontal.3",
        keywords: ["IMTokens", "imTokens", "IMTheme", "IMSurfaceStyle", "imSurfaceStyle", "standard", "override", "environment", "brand", "signature tokens"]
    ) { ThemingPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            HStack(alignment: .top, spacing: IMTheme.Spacing.lg) {
                TokenSpecimen()
                TokenSpecimen()
                    .imTokens {
                        $0.semantic.info = .teal
                        $0.radius.lg = 4
                        $0.spacing.sm = 16
                    }
            }
        } loaded: {
            BrandedNotebook()
        }
    }

}

// MARK: - Specimen

/// Built-in components that read tokens: a card (radius), a tag (info tint),
/// and a chip group (spacing).
private struct TokenSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            IMTag("Info", systemImage: "info.circle.fill", tint: .info)
            IMChipGroup(["Swift", "UI", "Kit"], id: \.self, label: \.self, selection: .constant(["Swift"]))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: .imBlock)
    }
}

/// A card under a whole brand token set: teal info tint and tighter corners
/// on the card, its tag and chips, and the inner card re-lifted with
/// `.imSurfaceStyle(.elevated)` so it floats inside the outer one.
private struct BrandedNotebook: View {
    private static let brand: IMTokens = {
        var tokens = IMTokens.standard
        tokens.semantic.info = .teal
        tokens.radius = .init(sm: 4, md: 6, lg: 10)
        return tokens
    }()

    @State private var shelves: Set<String> = ["Sketches"]

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Field Notes")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Shared with 4 people")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                Spacer(minLength: IMTheme.Spacing.sm)
                IMTag("Beta", systemImage: "sparkles", tint: .info)
            }
            IMChipGroup(["Sketches", "Maps", "Recipes"], id: \.self, label: \.self, selection: $shelves)
            Label("Harbor sketches, edited today", systemImage: "pin.fill")
                .font(.subheadline)
                .foregroundStyle(IMTheme.Text.primary)
                .imRowPadding()
                .imCard()
                .imSurfaceStyle(.elevated)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .imCard(padding: .imBlock)
        .imTokens(Self.brand)
    }
}
