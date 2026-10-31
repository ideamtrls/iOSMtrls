import SwiftUI
import iOSMtrls

struct CardActionRowPage: View {
    static let entry = ComponentEntry(
        id: "cardActionRow",
        category: .actions,
        title: "Card Action Row",
        summary: "The fixed bottom row of a card's actions",
        systemImage: "rectangle.bottomthird.inset.filled",
        keywords: ["IMCardActionRow", "IMCardButton", "feed", "post", "share", "ellipsis", "layout rule"],
        related: ["cardButton", "card", "listCard", "socialScene"]
    ) { CardActionRowPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                Text("Shipped the new catalog today. Every component has a page now.")
                    .font(.subheadline)
                    .foregroundStyle(IMTheme.Text.primary)
                IMCardActionRow {
                    IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
                    IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like", action: like)
                    Spacer()
                    IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                    IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
                }
            }
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard()
        } examples: {
            ExampleGroup("Variants") {
                Example("Counts and icons") {
                    // example: Counts and icons
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                        Text("Counts cluster leading, icon-only actions trail.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.primary)
                        IMCardActionRow {
                            IMCardButton(systemImage: "bubble.left", label: "12", accessibilityLabel: "Reply", action: reply)
                            IMCardButton(systemImage: "heart", label: "48", accessibilityLabel: "Like", action: like)
                            Spacer()
                            IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                            IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
                        }
                    }
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard()
                    // end example
                }
                Example("Icons only") {
                    // example: Icons only
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                        Text("Without counts the row is a spacer and the trailing cluster.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.primary)
                        IMCardActionRow {
                            Spacer()
                            IMCardButton(systemImage: "square.and.arrow.up", accessibilityLabel: "Share", action: share)
                            IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
                        }
                    }
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard()
                    // end example
                }
            }

            ExampleGroup("States") {
                Example("Toggle actions") {
                    // example: Toggle actions
                    VStack(alignment: .leading, spacing: IMTheme.Spacing.sm) {
                        Text("Active buttons take their tint.")
                            .font(.subheadline)
                            .foregroundStyle(IMTheme.Text.primary)
                        IMCardActionRow {
                            IMCardButton(systemImage: "arrow.2.squarepath", label: "4", active: true, accessibilityLabel: "Reposted", action: repost)
                            IMCardButton(
                                systemImage: "heart.fill",
                                label: "49",
                                active: true,
                                activeTint: IMTheme.destructive,
                                accessibilityLabel: "Liked",
                                action: like
                            )
                            Spacer()
                            IMCardButton(systemImage: "ellipsis", accessibilityLabel: "More", action: more)
                        }
                    }
                    .padding(IMTheme.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard()
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("content", type: "@ViewBuilder () -> some View", "The row's `IMCardButton`s and one separating `Spacer()`, leading to trailing. Counted buttons first, then share, then ellipsis last."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the `spacing.xl` gap between buttons. The 2 pt top inset is fixed."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The row adds no accessibility element of its own. Each `IMCardButton` is read as a button in order, leading to trailing, so the fixed arrangement gives a predictable swipe order."),
        .dynamicType("Buttons scale with text size up to `.xxxLarge` and stop there while the card's text keeps growing, so counts never wrap or clip and the row stays on one line. Keep the count of buttons small so the row fits narrow columns, such as beside an avatar."),
        .touchTarget("Each button takes taps across at least 44 × 44 pt around its icon and count. Where neighbors' areas overlap, the `spacing.xl` gaps keep every glyph inside its own button's area, so a tap on a glyph always reaches that button."),
        .reduceMotion("No motion."),
    ]
}

// Stand-ins for your own actions.
private func reply() {}
private func repost() {}
private func like() {}
private func share() {}
private func more() {}
