import SwiftUI
import iOSMtrls

struct ActionGridButtonPage: View {
    static let entry = ComponentEntry(
        id: "actionGridButton",
        category: .actions,
        title: "Action Grid Button",
        summary: "Big icon-over-title tile for action menus",
        systemImage: "square.grid.2x2.fill",
        keywords: ["IMActionGridButton", "tile", "menu", "filter", "active", "destructive", "elevation", "imActionsOverlay"],
        related: ["actionGrid", "floatingActionButton", "cardButton", "actionsOverlay"]
    ) { ActionGridButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            HStack(spacing: IMTheme.Spacing.md) {
                IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share", action: share)
                IMActionGridButton(systemImage: "doc.on.doc", title: "Copy", action: copy)
                IMActionGridButton(systemImage: "pin", title: "Pin", action: pin)
            }
        } playground: {
            ActionGridButtonPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Icon over title") {
                    // example: Icon over title
                    IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share", action: share)
                    // end example
                }
                Example("Destructive") {
                    // example: Destructive
                    IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive, action: delete)
                    // end example
                }
                Example("Custom label") {
                    // example: Custom label
                    IMActionGridButton(accessibilityLabel: "Storage, 80 percent full", action: share) {
                        VStack(spacing: IMTheme.Spacing.xs) {
                            Text("80%")
                                .font(.title3.weight(.semibold))
                            Text("Storage")
                                .font(.caption)
                        }
                    }
                    // end example
                }
            }

            ExampleGroup("States") {
                Example("Active") {
                    // example: Active
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMActionGridButton(systemImage: "line.3.horizontal.decrease", title: "All", active: true, action: showAll)
                        IMActionGridButton(systemImage: "star", title: "Starred", action: showStarred)
                    }
                    // end example
                }
                Example("Filter tiles") { FilterTiles() }
                Example("Disabled") {
                    // example: Disabled
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMActionGridButton(systemImage: "archivebox", title: "Archive", action: archive)
                            .disabled(true)
                        IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive, action: delete)
                            .disabled(true)
                    }
                    // end example
                }
            }

            ExampleGroup("Layouts") {
                Example("Shadowless") {
                    // example: Shadowless
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share", elevation: .none, action: share)
                        IMActionGridButton(systemImage: "doc.on.doc", title: "Copy", elevation: .none, action: copy)
                        IMActionGridButton(systemImage: "pin", title: "Pin", elevation: .none, action: pin)
                    }
                    // end example
                }
                Example("Rows of different sizes") {
                    // example: Rows of different sizes
                    VStack(spacing: IMTheme.Spacing.md) {
                        HStack(spacing: IMTheme.Spacing.md) {
                            IMActionGridButton(systemImage: "square.and.arrow.up", title: "Share", action: share)
                            IMActionGridButton(systemImage: "doc.on.doc", title: "Copy", action: copy)
                        }
                        HStack(spacing: IMTheme.Spacing.md) {
                            IMActionGridButton(systemImage: "arrowshape.turn.up.left", title: "Reply", action: share)
                            IMActionGridButton(systemImage: "pin", title: "Pin", action: pin)
                            IMActionGridButton(systemImage: "trash", title: "Delete", role: .destructive, action: delete)
                        }
                    }
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("systemImage", type: "String", "SF Symbol name for the glyph above the title. String convenience init only."),
        .init("title", type: "String", "Caption under the glyph, one line, truncated if long. String convenience init only."),
        .init("role", type: "ButtonRole?", default: "nil", "`.destructive` tints the glyph and title with the destructive color."),
        .init("active", type: "Bool", default: "false", "`true` draws an accent selection ring and tints the label with the accent color, marking the chosen tile in a filter grid."),
        .init("elevation", type: "IMElevation", default: ".low", "Shadow under the tile. `.none` for grids where per-tile shadows add noise."),
        .init("accessibilityLabel", type: "String?", default: "title", "What VoiceOver reads. The string init defaults it to `title`. Required on the custom label init, where its type is `String`."),
        .init("action", type: "() -> Void", "Runs when the tile is tapped."),
        .init("label", type: "@ViewBuilder () -> some View", "Custom interior in place of `systemImage` and `title`. Tile chrome, the active ring, and the disabled dim still apply."),
        .init(".disabled(_:)", type: "Bool", default: "false", "SwiftUI's enabled environment. Greys the label to `IMTheme.Icon.disabled` and stops taps."),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Reads `accessibilityLabel` as a button, which is the title unless you pass another. The `active` ring isn't announced; set a richer label (“Starred, selected”) or add the selected trait yourself. The destructive role isn't announced, so make the title say what it destroys."),
        .dynamicType("The caption uses the caption style and truncates to one line inside a fixed 76 pt tile (`IMTheme.ActionGrid.tileHeight`); the glyph doesn't scale. Keep titles to a word or two."),
        .touchTarget("The whole 76 pt tall tile is tappable, including its padding."),
        .reduceMotion("No motion. Tiles have no press animation."),
    ]
}

// Stand-ins for your own actions.
private func share() {}
private func copy() {}
private func pin() {}
private func delete() {}
private func archive() {}
private func showAll() {}
private func showStarred() {}

// example: Filter tiles
private struct FilterTiles: View {
    @State private var filter = Filter.all

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMActionGridButton(systemImage: "line.3.horizontal.decrease", title: "All", active: filter == .all) {
                filter = .all
            }
            IMActionGridButton(systemImage: "star", title: "Starred", active: filter == .starred) {
                filter = .starred
            }
            IMActionGridButton(systemImage: "archivebox", title: "Archived", active: filter == .archived) {
                filter = .archived
            }
        }
    }

    private enum Filter {
        case all, starred, archived
    }
}
// end example

/// Role, active, disabled, and elevation, live.
private struct ActionGridButtonPlayground: View {
    @State private var role = Role.noRole
    @State private var isActive = false
    @State private var isDisabled = false
    @State private var hasShadow = true
    @State private var title = "Share"

    var body: some View {
        Playground {
            IMActionGridButton(
                systemImage: "square.and.arrow.up",
                title: title,
                role: role.buttonRole,
                active: isActive,
                elevation: hasShadow ? .low : .none,
                action: share
            )
            .disabled(isDisabled)
            .frame(maxWidth: 140)
        } controls: {
            PlaygroundRow("Role") {
                IMSegmentedControl(
                    selection: $role,
                    options: Role.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            Toggle("Active", isOn: $isActive)
                .toggleStyle(.imRow)
            Toggle("Shadow", isOn: $hasShadow)
                .toggleStyle(.imRow)
            Toggle("Disabled", isOn: $isDisabled)
                .toggleStyle(.imRow)
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Title")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $title, placeholder: "Tile title", autocapitalization: .words)
            }
        } code: {
            "IMActionGridButton("
            argumentLines
            ") {"
            "    // action"
            "}"
            if isDisabled {
                ".disabled(true)"
            }
        }
    }

    /// The init's arguments, one per line, comma-separated except the last.
    private var argumentLines: [String] {
        var arguments = ["systemImage: \"square.and.arrow.up\"", "title: \(title.swiftLiteral)"]
        if role == .destructive { arguments.append("role: .destructive") }
        if isActive { arguments.append("active: true") }
        if !hasShadow { arguments.append("elevation: .none") }
        return arguments.enumerated().map { index, argument in
            "    " + argument + (index < arguments.count - 1 ? "," : "")
        }
    }

    enum Role: CaseIterable {
        case noRole, destructive

        var title: String {
            switch self {
            case .noRole: "None"
            case .destructive: "Destructive"
            }
        }

        var buttonRole: ButtonRole? {
            switch self {
            case .noRole: nil
            case .destructive: .destructive
            }
        }
    }
}
