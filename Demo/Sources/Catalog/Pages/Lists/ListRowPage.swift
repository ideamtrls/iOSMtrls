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
            PreviewRows()
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewRows()
                .imCard()
        } playground: {
            ListRowPlayground()
        } examples: {
            ExampleGroup("Surfaces") {
                ExamplePair("Title only") {
                    FlatTitleOnly()
                } card: {
                    CardTitleOnly()
                }
                ExamplePair("Title and subtitle") {
                    FlatTitleSubtitle()
                } card: {
                    CardTitleSubtitle()
                }
                ExamplePair("Leading icon") {
                    FlatLeadingIcon()
                } card: {
                    CardLeadingIcon()
                }
                ExamplePair("Navigation chevron") {
                    FlatChevron()
                } card: {
                    CardChevron()
                }
                ExamplePair("Trailing tag") {
                    FlatTrailingTag()
                } card: {
                    CardTrailingTag()
                }
                ExamplePair("Selected") {
                    FlatSelected()
                } card: {
                    CardSelected()
                }
                ExamplePair("Custom content") {
                    FlatCustomContent()
                } card: {
                    CardCustomContent()
                }
                ExamplePair("Separated stack") {
                    FlatStack()
                } card: {
                    CardStack()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("title", type: "String", "String-convenience form: the headline line. Omit it to supply your own `content` slot instead."),
        .init("subtitle", type: "String?", default: "nil", "String-convenience form: caption line under the title. Empty or `nil` hides it."),
        .init("isSelected", type: "Bool", default: "false", "Draws a thicker `IMTheme.selectionRing` border inside the row's bounds."),
        .init("showsChevron", type: "Bool", default: "false", "Adds a trailing `chevron.right` after the trailing slot, the drill-down cue."),
        .init("leading", type: "() -> some View", default: "EmptyView", "Slot ahead of the text: an icon, avatar, or artwork. Omit it for no leading content; a leading-only row spells out `leading:`. Give SF Symbols a fixed width (`.frame(width: 28)`) so titles line up down a stack of rows."),
        .init("trailing", type: "() -> some View", default: "EmptyView", "Slot after the text: a tag or value label. Sits before the chevron. A lone unlabeled trailing closure fills this slot, like `LabeledContent`'s accessory: `IMListRow(title: \"Storage\") { … }`."),
        .init("content", type: "() -> some View", "Custom text-area content, in place of `title:`/`subtitle:`. Still pinned to a two-line height."),
        .init(".imTokens(_:)", type: "IMTokens", default: ".standard", "Re-tunes the row recipe's spacing (`spacing.lg` sides, `spacing.md` top and bottom) and the inner spacing for everything below it."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads the title and subtitle as text. The row is not a button and adds no traits; the chevron is decorative, and selection is only visual, so attach your own tap and `accessibilityAddTraits(.isSelected)` where needed."),
        .dynamicType("Title uses the headline style and subtitle the caption style, each limited to one line, so long text truncates rather than wraps. Every row keeps a two-line height, 64 pt at the default size whether or not it has a subtitle, that grows with text size."),
        .contrast("Title uses `IMTheme.Text.primary` and subtitle `IMTheme.Text.secondary` on `Surface.primary`."),
        .reduceMotion("No motion."),
    ]
}

private struct PreviewRows: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true, leading: {
                Image(systemName: "bell.fill")
                    .foregroundStyle(IMTheme.Semantic.destructive)
                    .frame(width: 28)
            })
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true, leading: {
                Image(systemName: "internaldrive.fill")
                    .foregroundStyle(IMTheme.Semantic.info)
                    .frame(width: 28)
            })
        }
    }
}

// example: Title only / Flat
private struct FlatTitleOnly: View {
    var body: some View {
        IMListRow(title: "Account")
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Title only / Card
private struct CardTitleOnly: View {
    var body: some View {
        IMListRow(title: "Account")
        .imCard()
    }
}
// end example

// example: Title and subtitle / Flat
private struct FlatTitleSubtitle: View {
    var body: some View {
        IMListRow(title: "Account", subtitle: "ada@example.com")
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Title and subtitle / Card
private struct CardTitleSubtitle: View {
    var body: some View {
        IMListRow(title: "Account", subtitle: "ada@example.com")
        .imCard()
    }
}
// end example

// example: Leading icon / Flat
private struct FlatLeadingIcon: View {
    var body: some View {
        IMListRow(title: "Account", subtitle: "ada@example.com", leading: {
            Image(systemName: "person.crop.circle.fill")
                .foregroundStyle(IMTheme.Semantic.info)
                .frame(width: 28)
        })
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Leading icon / Card
private struct CardLeadingIcon: View {
    var body: some View {
        IMListRow(title: "Account", subtitle: "ada@example.com", leading: {
            Image(systemName: "person.crop.circle.fill")
                .foregroundStyle(IMTheme.Semantic.info)
                .frame(width: 28)
        })
        .imCard()
    }
}
// end example

// example: Navigation chevron / Flat
private struct FlatChevron: View {
    var body: some View {
        IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true)
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Navigation chevron / Card
private struct CardChevron: View {
    var body: some View {
        IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true)
        .imCard()
    }
}
// end example

// example: Trailing tag / Flat
private struct FlatTrailingTag: View {
    var body: some View {
        IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true) {
            IMTag("82% full", tint: .warning)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Trailing tag / Card
private struct CardTrailingTag: View {
    var body: some View {
        IMListRow(title: "Storage", subtitle: "Downloads and cache", showsChevron: true) {
            IMTag("82% full", tint: .warning)
        }
        .imCard()
    }
}
// end example

// example: Selected / Flat
private struct FlatSelected: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Standard", subtitle: "Free for everyone")
            IMListRow(title: "Plus", subtitle: "Unlimited projects", isSelected: true)
            IMListRow(title: "Team", subtitle: "Shared workspaces")
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Selected / Card
private struct CardSelected: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Standard", subtitle: "Free for everyone")
            IMListRow(title: "Plus", subtitle: "Unlimited projects", isSelected: true)
            IMListRow(title: "Team", subtitle: "Shared workspaces")
        }
        .imCard()
    }
}
// end example

// example: Custom content / Flat
private struct FlatCustomContent: View {
    var body: some View {
        IMListRow(showsChevron: true, leading: {
            Image(systemName: "waveform")
                .foregroundStyle(IMTheme.Semantic.info)
                .frame(width: 28)
        }, content: {
            Text("Reasoning about reasoning")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
        })
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Custom content / Card
private struct CardCustomContent: View {
    var body: some View {
        IMListRow(showsChevron: true, leading: {
            Image(systemName: "waveform")
                .foregroundStyle(IMTheme.Semantic.info)
                .frame(width: 28)
        }, content: {
            Text("Reasoning about reasoning")
                .font(.headline)
                .foregroundStyle(IMTheme.Text.primary)
        })
        .imCard()
    }
}
// end example

// example: Separated stack / Flat
private struct FlatStack: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Account", subtitle: "ada@example.com", showsChevron: true)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "About", showsChevron: true)
        }
        .background(IMTheme.Surface.primary)
    }
}
// end example

// example: Separated stack / Card
private struct CardStack: View {
    var body: some View {
        VStack(spacing: 0) {
            IMListRow(title: "Account", subtitle: "ada@example.com", showsChevron: true)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "Notifications", subtitle: "All sounds on", showsChevron: true)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMListRow(title: "About", showsChevron: true)
        }
        .imCard()
    }
}
// end example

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
                .imCard()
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
            ".imCard()"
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
