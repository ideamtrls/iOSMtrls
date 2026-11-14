import SwiftUI
import iOSMtrls

struct ColorPage: View {
    static let entry = ComponentEntry(
        id: "color",
        category: .foundations,
        title: "Color",
        summary: "Surfaces, text, icons, tints, and outlines",
        systemImage: "paintpalette",
        keywords: ["IMTheme", "Surface", "Text", "Icon", "Semantic", "selectionRing", "separator", "dark mode", "tint", "adaptive"]
    ) { ColorPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            FoundationsRowTable {
                FoundationsSwatch(name: "Surface.primary", color: IMTheme.Surface.primary, note: "Floating surfaces: white, then black")
                FoundationsSwatch(name: "Surface.page", color: IMTheme.Surface.page, note: "The page behind them: gray, then off-black")
                FoundationsSwatch(name: "Text.primary", color: IMTheme.Text.primary, style: .glyph)
                FoundationsSwatch(name: "Text.secondary", color: IMTheme.Text.secondary, style: .glyph)
                FoundationsSwatch(name: "Icon.muted", color: IMTheme.Icon.muted, style: .glyph)
                FoundationsSwatch(name: "selectionRing", color: IMTheme.selectionRing, note: "Default .imHairline color")
                FoundationsSwatch(name: "separator", color: IMTheme.separator, note: "System separator")
            }
        } loaded: {
            VStack(spacing: 0) {
                BackupRow(glyph: "checkmark.circle.fill", tint: IMTheme.Semantic.success, title: "Photos", subtitle: "Backed up 5 minutes ago")
                IMDivider(inset: IMTheme.Spacing.lg)
                BackupRow(glyph: "arrow.triangle.2.circlepath", tint: IMTheme.Semantic.info, title: "Contacts", subtitle: "Syncing now")
                IMDivider(inset: IMTheme.Spacing.lg)
                BackupRow(glyph: "exclamationmark.triangle.fill", tint: IMTheme.Semantic.warning, title: "Documents", subtitle: "Storage almost full")
                IMDivider(inset: IMTheme.Spacing.lg)
                BackupRow(glyph: "xmark.octagon.fill", tint: IMTheme.Semantic.destructive, title: "Messages", subtitle: "Last backup failed")
                IMDivider(inset: IMTheme.Spacing.lg)
                BackupRow(glyph: "icloud.slash", title: "Mail", subtitle: "Backup off", isEnabled: false)
            }
            .imCard()
        }
    }

}

/// A hand-built status row: a semantic glyph, a primary title over a
/// secondary subtitle, and a muted chevron. Off, every part takes
/// `Icon.disabled`.
private struct BackupRow: View {
    let glyph: String
    var tint: Color = IMTheme.Icon.disabled
    let title: String
    let subtitle: String
    var isEnabled = true

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            Image(systemName: glyph)
                .font(.title3)
                .foregroundStyle(isEnabled ? tint : IMTheme.Icon.disabled)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(isEnabled ? AnyShapeStyle(IMTheme.Text.primary) : AnyShapeStyle(IMTheme.Icon.disabled))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(isEnabled ? AnyShapeStyle(IMTheme.Text.secondary) : AnyShapeStyle(IMTheme.Icon.disabled))
            }
            Spacer(minLength: IMTheme.Spacing.sm)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(isEnabled ? IMTheme.Icon.muted : IMTheme.Icon.disabled)
        }
        .imRowPadding()
        .accessibilityElement(children: .combine)
    }
}
