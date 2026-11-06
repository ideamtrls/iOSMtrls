import SwiftUI
import iOSMtrls

struct TypographyPage: View {
    static let entry = ComponentEntry(
        id: "typography",
        category: .foundations,
        title: "Typography",
        summary: "The system type ramp, title to caption",
        systemImage: "textformat.size",
        keywords: ["font", "Dynamic Type", "title", "headline", "body", "callout", "caption", "type ramp", "text style", "weight", "IMTokens.Typography", "type roles"]
    ) { TypographyPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            FoundationsRowTable {
                FoundationsTypeRow(name: "title", font: .title, uiStyle: .title1)
                FoundationsTypeRow(name: "title2", font: .title2, uiStyle: .title2)
                FoundationsTypeRow(name: "title3", font: .title3, uiStyle: .title3)
                FoundationsTypeRow(name: "headline", font: .headline, uiStyle: .headline)
                FoundationsTypeRow(name: "body", font: .body, uiStyle: .body)
                FoundationsTypeRow(name: "callout", font: .callout, uiStyle: .callout)
                FoundationsTypeRow(name: "subheadline", font: .subheadline, uiStyle: .subheadline)
                FoundationsTypeRow(name: "footnote", font: .footnote, uiStyle: .footnote)
                FoundationsTypeRow(name: "caption", font: .caption, uiStyle: .caption1)
                FoundationsTypeRow(name: "caption2", font: .caption2, uiStyle: .caption2)
            }
        } loaded: {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                    Text("Travel")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(IMTheme.Text.secondary)
                    Text("Harbor at Dawn")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("A walk through the old port")
                        .font(.subheadline)
                        .foregroundStyle(IMTheme.Text.secondary)
                    Text("Photographed over three mornings in March, from the fish market to the lighthouse at the end of the breakwater.")
                        .font(.body)
                        .foregroundStyle(IMTheme.Text.primary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, IMTheme.Spacing.sm)
                }
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)

                IMDivider(inset: IMTheme.Spacing.lg)

                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Lisbon Trip")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                        Text("12 photos · Shared")
                            .font(.caption)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    Spacer(minLength: IMTheme.Spacing.sm)
                    Text("IMG_0412")
                        .font(.caption.monospaced())
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                .imRowPadding()
            }
            .imCard()
        }
    }

}
