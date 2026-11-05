import SwiftUI
import iOSMtrls

struct SectionPage: View {
    static let entry = ComponentEntry(
        id: "section",
        category: .layout,
        title: "Section",
        summary: "A titled group: header, card or flat block, footer",
        systemImage: "rectangle.grid.1x2",
        keywords: ["IMSection", "group", "header", "footer", "card", "flat", "rows", "inset", "settings"],
        related: ["card", "sectionHeader", "listRow", "disclosure"]
    ) { SectionPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMSection("Account", footer: "Changes take effect at next sign-in.", style: .flat) {
                AccountFields()
            }
            .padding(.vertical, IMTheme.Spacing.md)
            .background(IMTheme.Surface.primary)
        } card: {
            IMSection("Account", footer: "Changes take effect at next sign-in.", inset: false) {
                AccountFields()
            }
        } playground: {
            SectionPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Notifications") {
                    FlatNotifications()
                } card: {
                    CardNotifications()
                }
                ExamplePair("About") {
                    FlatAbout()
                } card: {
                    CardAbout()
                }
            }

            ExampleGroup("Content") {
                Example("Rows") {
                    // example: Rows
                    IMSection("Notifications", footer: "Email digest sends one summary a day.", style: .rows) {
                        Toggle("Push alerts", isOn: .constant(true))
                        Toggle("Email digest", isOn: .constant(false))
                    }
                    .toggleStyle(.imRow)
                    // end example
                }
                Example("With a footer") {
                    // example: With a footer
                    IMSection("Privacy", footer: "Analytics never include project names.", style: .rows) {
                        Toggle("Share usage data", isOn: .constant(false))
                            .toggleStyle(.imRow)
                    }
                    // end example
                }
                Example("Flat card") {
                    // example: Flat card
                    IMSection("Calendar", elevation: .none) {
                        Text("No shadow; the fill still lifts it off the page")
                            .foregroundStyle(IMTheme.Text.primary)
                    }
                    // end example
                }
                Example("Without screen-edge inset") {
                    // example: Without screen-edge inset
                    IMSection("Storage", inset: false) {
                        Text("2.4 GB of 5 GB used")
                            .foregroundStyle(IMTheme.Text.primary)
                    }
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Rows with dividers") {
                    // example: Rows with dividers
                    IMSection("Team", style: .rows) {
                        Text("Ada Lovelace")
                            .imRowPadding()
                        IMDivider(inset: IMTheme.Spacing.lg)
                        Text("Grace Hopper")
                            .imRowPadding()
                    }
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "title", type: "String",
            "Header text, drawn by `IMSectionHeader` above the content. Unlabeled."
        ),
        .init(
            "footer", type: "String?", default: "nil",
            "Secondary caption in `.footnote` below the content block."
        ),
        .init(
            "style", type: "IMSection.Style", default: ".card",
            "`.card` wraps block content in `.imCard(padding:)` with the block inset. `.flat` puts it on a full-bleed `IMTheme.Surface.primary` fill with no corners or shadow, like a list row. `.rows` stacks rows bare in a bare `.imCard()` that adds no padding, since each row brings the row recipe."
        ),
        .init(
            "elevation", type: "IMElevation", default: ".low",
            "The card's shadow for `.card` and `.rows`, passed to `.imCard(elevation:)`. `.none` draws a flat card (fill and radius kept; dark mode keeps its hairline). The `.flat` style ignores it."
        ),
        .init(
            "fill", type: "IMSurfaceFill", default: ".solid",
            "Whether the card of `.card` and `.rows` is solid or frosted, passed to `.imCard(fill:)`. Use `.frosted` over a picture. The `.flat` style ignores it."
        ),
        .init(
            "inset", type: "Bool", default: "true",
            "Pads the header, footer, and card by `spacing.lg` horizontally. `false` removes it for hosts that are already inset. A flat block stays full-bleed either way."
        ),
        .init(
            "content", type: "some View",
            "The block's content, built once at init. Stored as `content`."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Re-tunes header spacing, the horizontal inset, the block inset, and card radius."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The header is a plain text element; the footer reads after the content. The section itself adds no container trait."),
        .dynamicType("Header, footer, and content all scale with text size; the block grows to fit and nothing is clipped."),
        .reduceMotion("No motion."),
    ]
}

// example: Notifications / Flat
private struct FlatNotifications: View {
    var body: some View {
        IMSection("Notifications", style: .flat) {
            Toggle("Email digest", isOn: .constant(true))
                .toggleStyle(.imRow)
        }
        .padding(.vertical, IMTheme.Spacing.md)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Notifications / Card
private struct CardNotifications: View {
    var body: some View {
        IMSection("Notifications", style: .rows, inset: false) {
            Toggle("Email digest", isOn: .constant(true))
                .toggleStyle(.imRow)
        }
    }
}
// end example

// example: About / Flat
private struct FlatAbout: View {
    var body: some View {
        IMSection("About", style: .flat) {
            Text("Atlas keeps every project, task, and deadline in one place so nothing slips between meetings.")
                .font(.body)
                .foregroundStyle(IMTheme.Text.primary)
        }
        .padding(.vertical, IMTheme.Spacing.md)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: About / Card
private struct CardAbout: View {
    var body: some View {
        IMSection("About", inset: false) {
            Text("Atlas keeps every project, task, and deadline in one place so nothing slips between meetings.")
                .font(.body)
                .foregroundStyle(IMTheme.Text.primary)
        }
    }
}
// end example

/// The display name as a block, or as a row (`isRow`, padded by the row
/// recipe) for the `.rows` style.
private struct AccountFields: View {
    var isRow = false

    var body: some View {
        if isRow {
            fields.imRowPadding()
        } else {
            fields
        }
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
            Text("Display name")
                .font(.footnote)
                .foregroundStyle(IMTheme.Text.secondary)
            Text("Ada Lovelace")
                .font(.body)
                .foregroundStyle(IMTheme.Text.primary)
        }
    }
}

/// Style, footer, and inset, live.
private struct SectionPlayground: View {
    @State private var style = Style.card
    @State private var hasFooter = true
    @State private var isInset = true

    var body: some View {
        Playground(layout: .fullBleed) {
            IMSection(
                "Account",
                footer: hasFooter ? "Changes take effect at next sign-in." : nil,
                style: style.value,
                inset: isInset
            ) {
                AccountFields(isRow: style == .rows)
            }
            .padding(.vertical, style == .flat ? IMTheme.Spacing.md : 0)
            .background(style == .flat ? IMTheme.Surface.primary : .clear)
        } controls: {
            PlaygroundRow("Style") {
                IMSegmentedControl(
                    selection: $style,
                    options: Style.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            Toggle("Footer", isOn: $hasFooter)
                .toggleStyle(.imRow)
            Toggle("Inset", isOn: $isInset)
                .toggleStyle(.imRow)
        } code: {
            if extraArguments.isEmpty {
                "IMSection(\"Account\") {"
            } else {
                "IMSection("
                "    \"Account\","
                "    \(extraArguments.joined(separator: ",\n    "))"
                ") {"
            }
            if style == .rows {
                "    // rows"
            } else {
                "    // content"
            }
            "}"
        }
    }

    private var extraArguments: [String] {
        var arguments: [String] = []
        if hasFooter { arguments.append("footer: \"Changes take effect at next sign-in.\"") }
        if style == .flat { arguments.append("style: .flat") }
        if style == .rows { arguments.append("style: .rows") }
        if !isInset { arguments.append("inset: false") }
        return arguments
    }

    enum Style: CaseIterable {
        case card, flat, rows

        var title: String {
            switch self {
            case .card: "Card"
            case .flat: "Flat"
            case .rows: "Rows"
            }
        }

        var value: IMSection<AccountFields>.Style {
            switch self {
            case .card: .card
            case .flat: .flat
            case .rows: .rows
            }
        }
    }
}
