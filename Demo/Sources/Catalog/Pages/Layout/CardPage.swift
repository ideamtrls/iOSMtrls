import SwiftUI
import iOSMtrls

struct CardPage: View {
    static let entry = ComponentEntry(
        id: "card",
        category: .layout,
        title: "Card",
        summary: "The elevated surface every container builds on",
        systemImage: "rectangle.portrait",
        keywords: ["imCard", "imRowPadding", "surface", "container", "elevation", "padding", "row", "radius", "shadow", "imSurfaceStyle", "nested", "fill", "frosted", "glass", "IMSurfaceFill"],
        related: ["section", "elevation", "listCard", "disclosure", "musicScene"]
    ) { CardPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            ProjectSummary()
        } playground: {
            CardPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Padded content") {
                    // example: Padded content
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.xs) {
                        Text("Weekly report")
                            .font(.headline)
                        Text("Sent every Monday at 9:00 AM")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Wrapping a row that pads itself") {
                    // example: Wrapping a row that pads itself
                    Toggle("Send weekly report", isOn: .constant(true))
                        .toggleStyle(.imRow)
                        .imCard()
                    // end example
                }
            }

            ExampleGroup("Padding") {
                Example("Row and block padding") {
                    // example: Row and block padding
                    VStack(spacing: IMTheme.Spacing.lg) {
                        Text("Row padding")
                            .imRowPadding()
                            .imCard()
                        Text("Block padding")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .imCard(padding: .imBlock)
                    }
                    // end example
                }
            }

            ExampleGroup("Elevation") {
                Example("None, low, and medium") {
                    // example: None, low, and medium
                    VStack(spacing: IMTheme.Spacing.lg) {
                        Text("No shadow")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock, elevation: .none)
                        Text("Low (default)")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock)
                        Text("Medium")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock, elevation: .medium)
                    }
                    // end example
                }
            }

            ExampleGroup("Radius") {
                Example("Small, medium, and large") {
                    // example: Small, medium, and large
                    HStack(spacing: IMTheme.Spacing.lg) {
                        Text("sm")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock, radius: IMTheme.Radius.sm)
                        Text("md")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock, radius: IMTheme.Radius.md)
                        Text("lg")
                            .frame(maxWidth: .infinity)
                            .imCard(padding: .imBlock, radius: IMTheme.Radius.lg)
                    }
                    // end example
                }
            }

            ExampleGroup("Fill") {
                Example("Frosted") {
                    // example: Frosted
                    ZStack {
                        IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/800"), cornerRadius: IMTheme.Radius.lg)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Street Fight")
                                .font(.headline)
                            Text("American Food · 9 songs")
                                .font(.caption)
                                .foregroundStyle(IMTheme.Frosted.secondaryText)
                        }
                        .imRowPadding()
                        .imCard(fill: .frosted)
                        .padding(IMTheme.Spacing.lg)
                    }
                    .frame(height: 240)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Nested cards demote") {
                    // example: Nested cards demote
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        Text("Notifications")
                            .font(.headline)
                        Text("The inner card draws no fill, shadow, or padding.")
                            .font(.footnote)
                            .foregroundStyle(IMTheme.Text.secondary)
                        Toggle("Email digest", isOn: .constant(true))
                            .toggleStyle(.imRow)
                            .imCard(padding: .imBlock)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                Example("Custom row beside library rows") {
                    // example: Custom row beside library rows
                    VStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Weekly report")
                                .font(.headline)
                            Text("Sent every Monday at 9:00 AM")
                                .font(.caption)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                        .imRowPadding()
                        IMDivider(inset: IMTheme.Spacing.lg)
                        Toggle("Send weekly report", isOn: .constant(true))
                            .toggleStyle(.imRow)
                    }
                    .imCard()
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "padding", type: "EdgeInsets?", default: "nil",
            "Insets the content inside the card. `nil` adds none, for content that pads itself: a library row, or custom content padded with `.imRowPadding()`; `.imBlock` is the standard block inset. Skipped when the card is nested inside another card."
        ),
        .init(
            "radius", type: "CGFloat?", default: "nil",
            "Corner radius of the continuous rounded rectangle. `nil` uses `tokens.radius.lg` (16 pt)."
        ),
        .init(
            "elevation", type: "IMElevation", default: ".low",
            "The two-layer drop shadow: `.none`, `.low`, or `.medium`. `.text` is tuned for floating labels, not cards."
        ),
        .init(
            "fill", type: "IMSurfaceFill", default: ".solid",
            "The surface: `.solid`, the opaque `Surface.primary` card, or `.frosted`, glass for a card over artwork or photos — a backdrop blur under a translucent fill with a light edge, its shadow outside the card only. Put secondary text on it in `IMTheme.Frosted.secondaryText` and a lifted row on `IMTheme.Frosted.highlight`."
        ),
        .init(
            ".imRowPadding()", type: "View modifier",
            "Applied before the card, pads custom content to the row recipe every library row uses (16 pt sides, 22 pt top and bottom) so it lines up with list rows, inputs, pickers, and toggles. Follows `.imTokens(_:)` spacing and still applies inside a nested card."
        ),
        .init(
            ".imSurfaceStyle(_:)", type: "IMSurfaceStyle", default: ".elevated",
            "Inherited environment value. A card sets `.flat` on its own content, so a nested card draws nothing and skips its padding."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Supplies the default radius, and the spacing `.imRowPadding()` reads, for everything below it."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The card is decoration. It adds no element or trait, so VoiceOver reads only the content inside it."),
        .dynamicType("The card hugs its content and grows with it; padding and radius are fixed in points."),
        .reduceMotion("No motion."),
        .contrast("In dark mode a hairline outlines the card, because a shadow alone can't separate it from the page. Light mode relies on the shadow. A frosted card takes its contrast from what's behind it, so check its text over the real artwork; `IMTheme.Frosted.secondaryText` is darker in light mode and lighter in dark mode than the standard secondary text to hold up on the glass. The light glass is white at 0.6, so primary and frosted secondary text hold 4.5:1 on it even over near-black art."),
    ]
}

private struct ProjectSummary: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Project Atlas")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
            Text("12 tasks open, 3 due this week")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        .imRowPadding()
        .imCard()
    }
}

/// Padding, radius, and elevation, live.
private struct CardPlayground: View {
    @State private var padding = Padding.row
    @State private var radius = Radius.large
    @State private var elevation = Elevation.low

    var body: some View {
        Playground {
            title
                .imCard(padding: padding.insets, radius: radius.value, elevation: elevation.value)
        } controls: {
            IMMenuPicker("Padding", selection: $padding, options: Padding.allCases, display: \.title)
            PlaygroundRow("Radius") {
                IMSegmentedControl(
                    selection: $radius,
                    options: Radius.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Elevation") {
                IMSegmentedControl(
                    selection: $elevation,
                    options: Elevation.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
        } code: {
            "VStack(alignment: .leading, spacing: 2) {"
            "    Text(\"Project Atlas\")"
            "        .font(.headline)"
            "    Text(\"12 tasks open, 3 due this week\")"
            "        .font(.caption)"
            "        .foregroundStyle(IMTheme.Text.secondary)"
            "}"
            if padding == .row {
                ".imRowPadding()"
            } else {
                ".frame(maxWidth: .infinity, alignment: .leading)"
            }
            if let argument = arguments {
                ".imCard(\(argument))"
            } else {
                ".imCard()"
            }
        }
    }

    /// Row padding lays the title and subtitle out itself; every other option
    /// leaves the insets to the card.
    @ViewBuilder
    private var title: some View {
        let lines = VStack(alignment: .leading, spacing: 2) {
            Text("Project Atlas")
                .font(.headline)
            Text("12 tasks open, 3 due this week")
                .font(.caption)
                .foregroundStyle(IMTheme.Text.secondary)
        }
        if padding == .row {
            lines.imRowPadding()
        } else {
            lines.frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var arguments: String? {
        let parts = [padding.argument, radius.argument, elevation.argument].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    enum Padding: CaseIterable {
        case none, row, block, spacious

        var title: String {
            switch self {
            case .none: "None"
            case .row: "Row"
            case .block: "Block"
            case .spacious: "Spacious"
            }
        }

        var insets: EdgeInsets? {
            switch self {
            case .none, .row: nil
            case .block: .imBlock
            case .spacious: EdgeInsets(top: 32, leading: 32, bottom: 32, trailing: 32)
            }
        }

        var argument: String? {
            switch self {
            case .none, .row: nil
            case .block: "padding: .imBlock"
            case .spacious: "padding: EdgeInsets(top: 32, leading: 32, bottom: 32, trailing: 32)"
            }
        }
    }

    enum Radius: CaseIterable {
        case small, medium, large

        var title: String {
            switch self {
            case .small: "S"
            case .medium: "M"
            case .large: "L"
            }
        }

        var value: CGFloat? {
            switch self {
            case .small: IMTheme.Radius.sm
            case .medium: IMTheme.Radius.md
            case .large: nil
            }
        }

        var argument: String? {
            switch self {
            case .small: "radius: IMTheme.Radius.sm"
            case .medium: "radius: IMTheme.Radius.md"
            case .large: nil
            }
        }
    }

    enum Elevation: CaseIterable {
        case none, low, medium

        var title: String {
            switch self {
            case .none: "None"
            case .low: "Low"
            case .medium: "Medium"
            }
        }

        var value: IMElevation {
            switch self {
            case .none: .none
            case .low: .low
            case .medium: .medium
            }
        }

        var argument: String? {
            switch self {
            case .none: "elevation: .none"
            case .low: nil
            case .medium: "elevation: .medium"
            }
        }
    }
}
