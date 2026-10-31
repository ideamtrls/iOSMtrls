import SwiftUI
import iOSMtrls

struct SectionHeaderPage: View {
    static let entry = ComponentEntry(
        id: "sectionHeader",
        category: .foundations,
        title: "Section Header",
        summary: "Sentence-case label for a group",
        systemImage: "textformat.abc",
        keywords: ["IMSectionHeader", "IMSectionHeaderStringLabel", "label", "group title", "callout", "typography", "imElevation"],
        related: ["pageHeader", "section", "typography", "listCard"]
    ) { SectionHeaderPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .fullBleed) {
            IMSectionHeader("Recents")
                .foundationsStrip()
        } playground: {
            SectionHeaderPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Title string", layout: .fullBleed) {
                    // example: Title string
                    IMSectionHeader("Recents")
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(IMTheme.Surface.primary)
                    // end example
                }
                Example("Custom content", layout: .fullBleed) {
                    // example: Custom content
                    IMSectionHeader {
                        Label("Favorites", systemImage: "star.fill")
                    }
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(IMTheme.Surface.primary)
                    // end example
                }
                Example("With a trailing count", layout: .fullBleed) {
                    // example: With a trailing count
                    IMSectionHeader {
                        HStack {
                            Text("Playlists")
                            Spacer()
                            Text("12")
                        }
                    }
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(IMTheme.Surface.primary)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Above a row", layout: .fullBleed) {
                    // example: Above a row
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                        IMSectionHeader("Notifications")
                        Toggle("Allow Alerts", isOn: .constant(true))
                            .toggleStyle(.imRow)
                    }
                    .padding(.vertical, IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(IMTheme.Surface.primary)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("title", type: "String", "Unlabeled string initializer. Renders as written; use sentence case."),
        .init("content", type: "@ViewBuilder () -> Content", "Custom label content. The header supplies the font, the secondary color, the shadow, and alignment."),
        .init("typography.sectionHeader", type: "Font", default: ".callout.weight(.semibold)", "The `IMTokens` type role the header reads. Re-font every section header and field label in a subtree with `.imTokens { $0.typography.sectionHeader = … }`."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads its text with the header trait, so the group appears in VoiceOver's headings rotor. `IMFieldLabel`, which renders a section header above an input, removes the trait: a field label isn't a heading."),
        .dynamicType("Uses the callout text style (16 pt at the default size), so it scales with text size and wraps."),
        .contrast("Semibold callout in `IMTheme.Text.secondary`, the system secondary label color. The soft text shadow aids legibility over blur but doesn't add contrast."),
        .reduceMotion("No motion."),
    ]
}

/// Title and an optional trailing count, live.
private struct SectionHeaderPlayground: View {
    @State private var title = "Recents"
    @State private var showsCount = false

    var body: some View {
        Playground(layout: .fullBleed) {
            Group {
                if showsCount {
                    IMSectionHeader {
                        HStack {
                            Text(title)
                            Spacer()
                            Text("12")
                        }
                    }
                } else {
                    IMSectionHeader(title)
                }
            }
            .foundationsStrip()
        } controls: {
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Title")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $title, placeholder: "Title", autocapitalization: .words)
            }
            Toggle("Trailing count", isOn: $showsCount)
                .toggleStyle(.imRow)
        } code: {
            if showsCount {
                "IMSectionHeader {"
                "    HStack {"
                "        Text(\(title.swiftLiteral))"
                "        Spacer()"
                "        Text(\"12\")"
                "    }"
                "}"
            } else {
                "IMSectionHeader(\(title.swiftLiteral))"
            }
        }
    }
}
