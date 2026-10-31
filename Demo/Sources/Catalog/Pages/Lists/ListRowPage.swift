import SwiftUI
import iOSMtrls

struct ListRowPage: View {
    static let entry = ComponentEntry(
        id: "listRow",
        category: .lists,
        title: "List Row",
        summary: "Flat full-width row with leading and trailing slots",
        systemImage: "rectangle.grid.1x2",
        keywords: ["IMListRow", "IMListRowStringLabel", "row", "cell", "isSelected", "showsChevron", "title", "subtitle"],
        related: ["listCard", "swipeableRow", "reorderableRowList", "labeledContent", "socialScene"]
    ) { ListRowPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            VStack(spacing: 0) {
                IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true, leading: {
                    Image(systemName: "bell.fill").foregroundStyle(IMTheme.Semantic.destructive)
                })
                IMDivider(inset: 14)
                IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true, leading: {
                    Image(systemName: "internaldrive.fill").foregroundStyle(IMTheme.Semantic.info)
                })
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
        } playground: {
            ListRowPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Title only") {
                    // example: Title only
                    IMListRow(title: "Account")
                    // end example
                }
                Example("Title and subtitle") {
                    // example: Title and subtitle
                    IMListRow(title: "Account", subtitle: "ada@example.com")
                    // end example
                }
                Example("Leading icon") {
                    // example: Leading icon
                    IMListRow(title: "Account", subtitle: "ada@example.com", leading: {
                        Image(systemName: "person.crop.circle.fill")
                            .foregroundStyle(IMTheme.Semantic.info)
                    })
                    // end example
                }
                Example("Navigation chevron") {
                    // example: Navigation chevron
                    IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true)
                    // end example
                }
                Example("Trailing tag") {
                    // example: Trailing tag
                    IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true) {
                        IMTag("82% full", tint: .warning)
                    }
                    // end example
                }
            }

            ExampleGroup("States") {
                Example("Selected") {
                    // example: Selected
                    VStack(spacing: 0) {
                        IMListRow(title: "Standard", subtitle: "Free for everyone")
                        IMListRow(title: "Plus", subtitle: "Unlimited projects", isSelected: true)
                        IMListRow(title: "Team", subtitle: "Shared workspaces")
                    }
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Custom content") {
                    // example: Custom content
                    IMListRow(showsChevron: true, leading: {
                        Image(systemName: "waveform")
                            .foregroundStyle(IMTheme.Semantic.info)
                    }, content: {
                        Text("Reasoning about reasoning")
                            .font(.headline)
                            .foregroundStyle(IMTheme.Text.primary)
                    })
                    // end example
                }
                Example("Separated stack") {
                    // example: Separated stack
                    VStack(spacing: 0) {
                        IMListRow(title: "Account", subtitle: "ada@example.com", showsChevron: true)
                        IMDivider(inset: 14)
                        IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true)
                        IMDivider(inset: 14)
                        IMListRow(title: "About", showsChevron: true)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("title", type: "String", "String-convenience form: the headline line. Omit it to supply your own `content` slot instead."),
        .init("subtitle", type: "String?", default: "nil", "String-convenience form: caption line under the title. Empty or `nil` hides it."),
        .init("isSelected", type: "Bool", default: "false", "Draws a thicker `IMTheme.selectionRing` border inside the row's bounds."),
        .init("showsChevron", type: "Bool", default: "false", "Adds a trailing `chevron.right` after the trailing slot, the drill-down cue."),
        .init("leading", type: "() -> some View", default: "EmptyView", "Slot ahead of the text: an icon, avatar, or artwork. Omit it for no leading content; a leading-only row spells out `leading:`."),
        .init("trailing", type: "() -> some View", default: "EmptyView", "Slot after the text: a tag or value label. Sits before the chevron. A lone unlabeled trailing closure fills this slot, like `LabeledContent`'s accessory: `IMListRow(title: \"Storage\") { … }`."),
        .init("content", type: "() -> some View", "Custom text-area content, in place of `title:`/`subtitle:`. Still pinned to a two-line height."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the row's insets (`listRowInsets`) and inner spacing for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the title and subtitle as text. The row is not a button and adds no traits; the chevron is decorative, and selection is only visual, so attach your own tap and `accessibilityAddTraits(.isSelected)` where needed."),
        .dynamicType("Title uses the headline style and subtitle the caption style, each limited to one line, so long text truncates rather than wraps. Rows keep a two-line minimum height that grows with text size."),
        .contrast("Title uses `IMTheme.Text.primary` and subtitle `IMTheme.Text.secondary` on `Surface.primary`."),
        .reduceMotion("No motion."),
    ]
}

/// Subtitle, leading icon, trailing tag, chevron, and selection, live.
private struct ListRowPlayground: View {
    @State private var title = "Notifications"
    @State private var hasSubtitle = true
    @State private var hasLeading = true
    @State private var hasTrailing = false
    @State private var showsChevron = true
    @State private var isSelected = false

    var body: some View {
        Playground {
            row
        } controls: {
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Title")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $title, placeholder: "Row title", autocapitalization: .words)
            }
            Toggle("Subtitle", isOn: $hasSubtitle).toggleStyle(.imRow)
            Toggle("Leading icon", isOn: $hasLeading).toggleStyle(.imRow)
            Toggle("Trailing tag", isOn: $hasTrailing).toggleStyle(.imRow)
            Toggle("Chevron", isOn: $showsChevron).toggleStyle(.imRow)
            Toggle("Selected", isOn: $isSelected).toggleStyle(.imRow)
        } code: {
            "IMListRow("
            "    title: \(title.swiftLiteral),"
            if hasSubtitle {
                "    subtitle: \"Alerts and sounds\","
            }
            if isSelected {
                "    isSelected: true,"
            }
            if showsChevron {
                "    showsChevron: true,"
            }
            if hasLeading && hasTrailing {
                "    leading: { Image(systemName: \"bell.fill\") },"
                "    trailing: { IMTag(\"On\", tint: .success) }"
                ")"
            } else if hasLeading {
                "    leading: { Image(systemName: \"bell.fill\") }"
                ")"
            } else if hasTrailing {
                ") {"
                "    IMTag(\"On\", tint: .success)"
                "}"
            } else {
                ")"
            }
        }
    }

    @ViewBuilder
    private var row: some View {
        let subtitle = hasSubtitle ? "Alerts and sounds" : nil
        switch (hasLeading, hasTrailing) {
        case (true, true):
            IMListRow(title: title, subtitle: subtitle, isSelected: isSelected, showsChevron: showsChevron, leading: {
                leadingIcon
            }, trailing: {
                IMTag("On", tint: .success)
            })
        case (true, false):
            IMListRow(title: title, subtitle: subtitle, isSelected: isSelected, showsChevron: showsChevron, leading: {
                leadingIcon
            })
        case (false, true):
            IMListRow(title: title, subtitle: subtitle, isSelected: isSelected, showsChevron: showsChevron) {
                IMTag("On", tint: .success)
            }
        case (false, false):
            IMListRow(title: title, subtitle: subtitle, isSelected: isSelected, showsChevron: showsChevron)
        }
    }

    private var leadingIcon: some View {
        Image(systemName: "bell.fill").foregroundStyle(IMTheme.Semantic.destructive)
    }
}
