import SwiftUI
import iOSMtrls

struct ToolbarPage: View {
    static let entry = ComponentEntry(
        id: "toolbar",
        category: .navigation,
        title: "Toolbar",
        summary: "Floating action strip with a centered title",
        systemImage: "menubar.rectangle",
        keywords: ["IMToolbar", "navigation bar", "header", "title bar", "leading", "trailing", "center"],
        related: ["toolbarButton", "panel", "pageHeader", "nowPlayingScene"]
    ) { ToolbarPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility, previewLayout: .fullBleed) {
            IMToolbar(title: "Inbox") {
                IMToolbarButton(systemImage: "line.3.horizontal", accessibilityLabel: "Menu", action: openMenu)
            } trailing: {
                IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
            }
            .background(IMTheme.Surface.primary)
        } playground: {
            ToolbarPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Title with both edges", layout: .fullBleed) {
                    // example: Title with both edges
                    IMToolbar(title: "Inbox") {
                        IMToolbarButton(systemImage: "line.3.horizontal", accessibilityLabel: "Menu", action: openMenu)
                    } trailing: {
                        IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
                    }
                    .background(IMTheme.Surface.primary)
                    // end example
                }
                Example("Title only", layout: .fullBleed) {
                    // example: Title only
                    IMToolbar(title: "Settings")
                    .background(IMTheme.Surface.primary)
                    // end example
                }
                Example("Leading and title", layout: .fullBleed) {
                    // example: Leading and title
                    IMToolbar(title: "Photos", leading: {
                        IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: goBack)
                    })
                    .background(IMTheme.Surface.primary)
                    // end example
                }
                Example("Trailing, no title", layout: .fullBleed) {
                    // example: Trailing, no title
                    IMToolbar {
                        IMToolbarButton(systemImage: "magnifyingglass", accessibilityLabel: "Search", action: search)
                        IMToolbarButton(systemImage: "ellipsis", accessibilityLabel: "More", action: openMenu)
                    }
                    .background(IMTheme.Surface.primary)
                    // end example
                }
            }

            ExampleGroup("Content") {
                Example("Custom center", layout: .fullBleed) {
                    // example: Custom center
                    IMToolbar {
                        IMToolbarButton(systemImage: "chevron.left", accessibilityLabel: "Back", action: goBack)
                    } trailing: {
                        IMToolbarButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: compose)
                    } center: {
                        VStack(spacing: 0) {
                            Text("Now Playing")
                                .font(.headline)
                            Text("Recently Added")
                                .font(.caption)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    }
                    .background(IMTheme.Surface.primary)
                    // end example
                }
                Example("Plain buttons as actions", layout: .fullBleed) {
                    // example: Plain buttons as actions
                    IMToolbar(title: "Edit Profile") {
                        Button("Cancel", action: goBack)
                    } trailing: {
                        Button("Save", action: compose)
                            .fontWeight(.semibold)
                    }
                    .background(IMTheme.Surface.primary)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "title", type: "String",
            "Centered headline text in `IMTheme.Text.primary`. Omit it for a toolbar with no title; use `center:` for custom center content."
        ),
        .init(
            "leading", type: "some View", default: "EmptyView",
            "Leading-edge cluster, built once at init. Leave the argument out for no leading slot. A leading-only toolbar spells out `leading:`."
        ),
        .init(
            "trailing", type: "some View", default: "EmptyView",
            "Trailing-edge cluster, built once at init. Leave the argument out for no trailing slot. A lone unlabeled trailing closure fills this slot, like `LabeledContent`'s accessory: `IMToolbar(title: \"Inbox\") { … }`."
        ),
        .init(
            "center", type: "some View",
            "Fully custom center content. Only the designated `init(leading:trailing:center:)` takes it, and it spells out every slot."
        ),
        .init(
            ".imTokens(_:)", type: "IMTokens", default: ".standard",
            "Sets the gap between the edge clusters and the center. The bar's padding (`titleBarInsets`, 14 × 10) is fixed chrome."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The toolbar is visual only: each slot's own controls are read in order, leading then trailing. Give every `IMToolbarButton` a clear `accessibilityLabel`, since the chip shows only a glyph."),
        .dynamicType("The title uses the headline style and scales with text size. Chips stay 36 pt, so very large sizes can crowd a long title."),
        .reduceMotion("No motion."),
        .touchTarget("The toolbar adds no hit area of its own. `.regular` chips are 36 pt, under the 44 pt guideline, so keep clusters short."),
    ]
}

// Stand-ins for your own actions.
private func openMenu() {}
private func compose() {}
private func goBack() {}
private func search() {}

/// Title and edge clusters, live.
private struct ToolbarPlayground: View {
    @State private var hasTitle = true
    @State private var hasLeading = true
    @State private var hasTrailing = true

    var body: some View {
        Playground(layout: .fullBleed) {
            toolbar
                .frame(minHeight: 56)
                .background(IMTheme.Surface.primary)
        } controls: {
            Toggle("Title", isOn: $hasTitle)
                .toggleStyle(.imRow)
            Toggle("Leading button", isOn: $hasLeading)
                .toggleStyle(.imRow)
            Toggle("Trailing button", isOn: $hasTrailing)
                .toggleStyle(.imRow)
        } code: {
            if hasTitle && hasLeading && hasTrailing {
                "IMToolbar(title: \"Inbox\") {"
                "    IMToolbarButton(systemImage: \"line.3.horizontal\", accessibilityLabel: \"Menu\") { … }"
                "} trailing: {"
                "    IMToolbarButton(systemImage: \"square.and.pencil\", accessibilityLabel: \"Compose\") { … }"
                "}"
            } else if hasTitle && hasLeading {
                "IMToolbar(title: \"Inbox\", leading: {"
                "    IMToolbarButton(systemImage: \"line.3.horizontal\", accessibilityLabel: \"Menu\") { … }"
                "})"
            } else if hasTitle && hasTrailing {
                "IMToolbar(title: \"Inbox\") {"
                "    IMToolbarButton(systemImage: \"square.and.pencil\", accessibilityLabel: \"Compose\") { … }"
                "}"
            } else if hasTitle {
                "IMToolbar(title: \"Inbox\")"
            } else if hasLeading && hasTrailing {
                "IMToolbar(leading: {"
                "    IMToolbarButton(systemImage: \"line.3.horizontal\", accessibilityLabel: \"Menu\") { … }"
                "}, trailing: {"
                "    IMToolbarButton(systemImage: \"square.and.pencil\", accessibilityLabel: \"Compose\") { … }"
                "})"
            } else if hasLeading {
                "IMToolbar(leading: {"
                "    IMToolbarButton(systemImage: \"line.3.horizontal\", accessibilityLabel: \"Menu\") { … }"
                "})"
            } else if hasTrailing {
                "IMToolbar {"
                "    IMToolbarButton(systemImage: \"square.and.pencil\", accessibilityLabel: \"Compose\") { … }"
                "}"
            } else {
                "// A toolbar with no title and no buttons is empty."
            }
        }
    }

    @ViewBuilder
    private var toolbar: some View {
        let menu = IMToolbarButton(systemImage: "line.3.horizontal", accessibilityLabel: "Menu", action: openMenu)
        let write = IMToolbarButton(systemImage: "square.and.pencil", accessibilityLabel: "Compose", action: compose)
        IMToolbar(
            leading: { if hasLeading { menu } },
            trailing: { if hasTrailing { write } },
            center: { if hasTitle { Text("Inbox").font(.headline).foregroundStyle(IMTheme.Text.primary) } }
        )
    }
}
