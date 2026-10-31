import SwiftUI
import iOSMtrls

struct ListCardPage: View {
    static let entry = ComponentEntry(
        id: "listCard",
        category: .lists,
        title: "List Card",
        summary: "Card-shaped list item with block padding",
        systemImage: "rectangle.on.rectangle",
        keywords: ["IMListCard", "card", "imCard", "padding", "imRowPadding", "row", "cell"],
        related: ["listRow", "reorderableCardList", "card", "cardButton"]
    ) { ListCardPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMListCard {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Write the release notes")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("Due Friday · Docs")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
            }
        } examples: {
            ExampleGroup("Variants") {
                Example("Title and subtitle") {
                    // example: Title and subtitle
                    IMListCard {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Reasoning about reasoning")
                                .font(.headline)
                            Text("Notes on second-order metacognition.")
                                .font(.caption)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    }
                    // end example
                }
                Example("Article") {
                    // example: Article
                    IMListCard {
                        Text("Field survey wrapped early")
                            .font(.headline)
                        Text("The rain held off until evening, which gave the crew a clean window to finish the eastern fence line.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.secondary)
                    }
                    // end example
                }
                Example("Tags") {
                    // example: Tags
                    IMListCard {
                        Text("Cache-warm policies")
                            .font(.headline)
                        HStack(spacing: IMTheme.Spacing.sm) {
                            IMTag("Draft")
                            IMTag("Infra", tint: .info)
                            IMTag("P2", tint: .warning)
                        }
                    }
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Action row") {
                    // example: Action row
                    IMListCard {
                        Text("Recompute Mercury trajectory")
                            .font(.headline)
                        HStack(spacing: IMTheme.Spacing.md) {
                            IMCardButton(systemImage: "circle", accessibilityLabel: "Mark done", action: markDone)
                            IMTag("Mon", systemImage: "calendar", tint: .warning)
                            Spacer()
                            IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: showMore)
                        }
                    }
                    // end example
                }
                Example("Stacked cards") {
                    // example: Stacked cards
                    VStack(spacing: IMTheme.Spacing.md) {
                        IMListCard {
                            Text("Review the design tokens").font(.headline)
                        }
                        IMListCard {
                            Text("Ship the catalog pages").font(.headline)
                        }
                    }
                    // end example
                }
                Example("Custom padding") {
                    // example: Custom padding
                    IMListCard(padding: EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)) {
                        Text("Compact card").font(.headline)
                    }
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("padding", type: "EdgeInsets?", default: "nil", "Interior padding. `nil` uses the row recipe, `.imRowPadding()` (16 pt sides, 12 pt top and bottom, 64 pt minimum height), so a title and subtitle line up with every other row."),
        .init("content", type: "() -> some View", "The card's contents, stacked leading-aligned with small spacing. For a row's two lines, stack a headline title over a caption subtitle 2 pt apart. The card spans the available width."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the default padding, inner spacing, corner radius, and elevation for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Adds no label or traits of its own; VoiceOver reads the contents in order. Taps belong to the caller, so add a button or `accessibilityElement(children: .combine)` where the whole card acts as one."),
        .dynamicType("Padding is fixed, and the card grows vertically with its content at larger text sizes."),
        .reduceMotion("No motion."),
    ]
}

// Stand-ins for your own actions.
private func markDone() {}
private func showMore() {}
