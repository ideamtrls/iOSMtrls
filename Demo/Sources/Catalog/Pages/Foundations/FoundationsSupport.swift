import SwiftUI
import iOSMtrls

// Specimen helpers shared by the Foundations pages. They draw the token tables
// in each page's Preview; Example regions never use them.

/// A color swatch row: chip, token name, and a short note.
struct FoundationsSwatch: View {
    enum Style { case fill, glyph }

    let name: String
    let color: Color
    var style: Style = .fill
    var note: String?

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            chip
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline.monospaced())
                    .foregroundStyle(IMTheme.Text.primary)
                if let note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var chip: some View {
        let shape = RoundedRectangle(cornerRadius: IMTheme.Radius.sm, style: .continuous)
        switch style {
        case .fill:
            shape.fill(color)
                .frame(width: 48, height: 34)
                .overlay(shape.strokeBorder(IMTheme.separator, lineWidth: IMTheme.hairlineWidth))
        case .glyph:
            Text("Aa")
                .font(.title3.bold())
                .foregroundStyle(color)
                .frame(width: 48, height: 34)
                .background(IMTheme.Surface.primary, in: shape)
                .overlay(shape.strokeBorder(IMTheme.separator, lineWidth: IMTheme.hairlineWidth))
        }
    }
}

extension View {
    /// A flat region for a specimen: edge-to-edge on `Surface.primary` (place it
    /// at `.fullBleed`), padded by the page gutter, leading aligned.
    func foundationsStrip() -> some View {
        padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(IMTheme.Surface.primary)
    }
}

/// A token table as a flat region (place it at `.fullBleed`): each subview is
/// one row padded with `.imRowPadding()`, so the table sits at the same inset
/// and height as library rows, with hairlines inset like theirs between rows,
/// on an edge-to-edge `Surface.primary` strip. An optional title sits above
/// the strip as a section header at the same inset.
struct FoundationsRowTable<Rows: View>: View {
    let title: String?
    let rows: Rows

    init(_ title: String? = nil, @ViewBuilder rows: () -> Rows) {
        self.title = title
        self.rows = rows()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
            if let title {
                IMSectionHeader(title)
                    .padding(.horizontal, IMTheme.Spacing.lg)
            }
            Group(subviews: rows) { subviews in
                VStack(spacing: 0) {
                    ForEach(subviews) { row in
                        row.imRowPadding()
                        if row.id != subviews.last?.id {
                            IMDivider(inset: IMTheme.Spacing.lg)
                        }
                    }
                }
            }
            .background(IMTheme.Surface.primary)
        }
    }
}

/// A bar as wide as the spacing value, labelled with its name and points.
struct FoundationsSpacingChip: View {
    let name: String
    let value: CGFloat

    var body: some View {
        VStack(spacing: IMTheme.Spacing.xs) {
            RoundedRectangle(cornerRadius: 2)
                .fill(IMTheme.Semantic.info)
                .frame(width: value, height: 24)
                .frame(minWidth: 32)
            Text(name).font(.caption2.monospaced())
                .foregroundStyle(IMTheme.Text.primary)
            Text("\(Int(value)) pt").font(.caption2)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A square surface, corner-rounded to the radius, labelled inside.
struct FoundationsRadiusChip: View {
    let name: String
    let value: CGFloat

    var body: some View {
        VStack(spacing: 2) {
            Text(name).font(.caption.monospaced())
                .foregroundStyle(IMTheme.Text.primary)
            Text("\(Int(value)) pt").font(.caption2)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .frame(width: 76, height: 76)
        .background(IMTheme.Surface.primary, in: RoundedRectangle(cornerRadius: value, style: .continuous))
        .imElevation(.low)
        .accessibilityElement(children: .combine)
    }
}

/// A shape casting the elevation level, labelled.
struct FoundationsElevationChip: View {
    let name: String
    let level: IMElevation

    var body: some View {
        Text(name).font(.caption.monospaced())
            .foregroundStyle(IMTheme.Text.primary)
            .frame(width: 96, height: 64)
            .background(IMTheme.Surface.primary, in: RoundedRectangle(cornerRadius: IMTheme.Radius.md, style: .continuous))
            .imElevation(level)
    }
}

/// One type-ramp row: a sample, then the style name with the resolved font
/// name and size read live from `UIFont.preferredFont(forTextStyle:)`.
struct FoundationsTypeRow: View {
    let name: String
    let font: Font
    let uiStyle: UIFont.TextStyle

    var body: some View {
        let resolved = UIFont.preferredFont(forTextStyle: uiStyle)
        VStack(alignment: .leading, spacing: 2) {
            Text("The quick brown fox")
                .font(font)
                .foregroundStyle(IMTheme.Text.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(".\(name) · \(resolved.fontName) · \(Int(resolved.pointSize)) pt")
                .font(.caption2.monospaced())
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
