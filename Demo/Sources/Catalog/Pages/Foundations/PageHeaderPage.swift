import SwiftUI
import iOSMtrls

struct PageHeaderPage: View {
    static let entry = ComponentEntry(
        id: "pageHeader",
        category: .foundations,
        title: "Page Header",
        summary: "Large screen title with a legibility shadow",
        systemImage: "textformat.size.larger",
        keywords: ["IMPageHeader", "title", "heading", "screen title", "imElevation"],
        related: ["sectionHeader", "typography", "elevation", "socialScene"]
    ) { PageHeaderPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMPageHeader("Library")
        } playground: {
            PageHeaderPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Title string") {
                    // example: Title string
                    IMPageHeader("Library")
                    // end example
                }
                Example("Custom content") {
                    // example: Custom content
                    IMPageHeader {
                        Label("Inbox", systemImage: "tray")
                    }
                    // end example
                }
                Example("With a trailing count") {
                    // example: With a trailing count
                    IMPageHeader {
                        HStack {
                            Text("Messages")
                            Spacer()
                            Text("12")
                                .font(.title3)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    }
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Above a card") {
                    // example: Above a card
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.md) {
                        IMPageHeader("Settings")
                        Toggle("Notifications", isOn: .constant(true))
                            .toggleStyle(.imRow)
                            .imCard()
                    }
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("title", type: "String", "Unlabeled string initializer. The title renders as written, not uppercased."),
        .init("content", type: "@ViewBuilder () -> Content", "Custom label content, also stored as `content`. The header applies `.title.weight(.bold)`, `IMTheme.Text.primary`, `.imElevation(.text)`, and full-width leading alignment around it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads its text. It doesn't add the header trait, so add `.accessibilityAddTraits(.isHeader)` when the title should appear in the VoiceOver headings rotor."),
        .dynamicType("Uses the title text style, so it scales with text size and wraps to multiple lines."),
        .contrast("The soft text shadow keeps the title legible over blurred or busy backdrops; it doesn't replace sufficient contrast."),
        .reduceMotion("No motion."),
    ]
}

/// Title and an optional leading symbol, live.
private struct PageHeaderPlayground: View {
    @State private var title = "Library"
    @State private var showsIcon = false

    var body: some View {
        Playground {
            if showsIcon {
                IMPageHeader {
                    Label(title, systemImage: "books.vertical")
                }
            } else {
                IMPageHeader(title)
            }
        } controls: {
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Title")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $title, placeholder: "Title", autocapitalization: .words)
            }
            Toggle("Leading symbol", isOn: $showsIcon)
                .toggleStyle(.imRow)
        } code: {
            if showsIcon {
                "IMPageHeader {"
                "    Label(\(title.swiftLiteral), systemImage: \"books.vertical\")"
                "}"
            } else {
                "IMPageHeader(\(title.swiftLiteral))"
            }
        }
    }
}
