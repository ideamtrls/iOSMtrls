import SwiftUI
import iOSMtrls

struct EmptyStatePage: View {
    static let entry = ComponentEntry(
        id: "emptyState",
        category: .feedback,
        title: "Empty State",
        summary: "Icon, title, and optional action for no content",
        systemImage: "tray",
        keywords: ["IMEmptyState", "IMEmptyStateAction", "ContentUnavailableView", "no results", "blank slate", "placeholder", "zero state"],
        related: ["skeleton", "progress", "banner", "listRow"]
    ) { EmptyStatePage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            IMEmptyState(
                "No Messages",
                systemImage: "tray",
                description: "New messages will appear here.",
                action: .init(title: "Compose", systemImage: "square.and.pencil", action: compose)
            )
        } playground: {
            EmptyStatePlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Title only") {
                    // example: Title only
                    IMEmptyState("No Favorites", systemImage: "heart")
                    // end example
                }
                Example("With a description") {
                    // example: With a description
                    IMEmptyState(
                        "No Results",
                        systemImage: "magnifyingglass",
                        description: "Try a different search term."
                    )
                    // end example
                }
                Example("With an action") {
                    // example: With an action
                    IMEmptyState(
                        "No Albums",
                        systemImage: "photo.on.rectangle",
                        description: "Create an album to organize your photos.",
                        action: .init(title: "New Album", systemImage: "plus", action: createAlbum)
                    )
                    // end example
                }
                Example("With several actions") {
                    // example: With several actions
                    IMEmptyState(
                        "No Contacts",
                        systemImage: "person.2",
                        description: "Add people to start a conversation."
                    ) {
                        Button("Add Contact", action: addContact)
                            .buttonStyle(.imPrimary)
                        Button("Import from Mail", action: importContacts)
                            .buttonStyle(.imGhost)
                    }
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Replacing a list") {
                    ReminderList()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init("title", type: "String", "Headline shown under the icon. Passed unlabeled, like `ContentUnavailableView`."),
        .init("systemImage", type: "String", "SF Symbol rendered large above the title."),
        .init(
            "description", type: "String?", default: "nil",
            "Optional supporting copy below the title."
        ),
        .init(
            "action", type: "IMEmptyState.Action",
            "One call-to-action, rendered as an `.imPrimary` button. Built with `.init(title:systemImage:action:)`; the closure runs on the main actor."
        ),
        .init(
            "systemImage (action)", type: "String?", default: "nil",
            "Optional SF Symbol before the action's title."
        ),
        .init(
            "actions", type: "@ViewBuilder () -> some View",
            "Your own buttons, laid out by `ContentUnavailableView`. Styles are not forced: choose `.imPrimary`, `.imGhost`, and so on yourself."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("Built on `ContentUnavailableView`, so VoiceOver reads the title, then the description, then the action buttons in order."),
        .dynamicType("The icon, title, and description scale with text size and wrap, as `ContentUnavailableView` does. The action button keeps its label on one line."),
        .reduceMotion("No motion."),
    ]
}

private func compose() {}
private func createAlbum() {}
private func addContact() {}
private func importContacts() {}

// example: Replacing a list
private struct ReminderList: View {
    @State private var reminders: [String] = []

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            if reminders.isEmpty {
                IMEmptyState(
                    "All Done",
                    systemImage: "checkmark.circle",
                    description: "You have no reminders left.",
                    action: .init(title: "Add Reminder") {
                        reminders = ["Water the plants", "Call the dentist"]
                    }
                )
            } else {
                VStack(spacing: 0) {
                    ForEach(reminders, id: \.self) { reminder in
                        IMListRow(title: reminder)
                    }
                }
                .imCard()
                Button("Clear All") { reminders = [] }
                    .buttonStyle(.imGhost)
            }
        }
    }
}
// end example

/// Icon, copy, and action, live.
private struct EmptyStatePlayground: View {
    @State private var icon = Icon.tray
    @State private var title = "No Messages"
    @State private var hasDescription = true
    @State private var hasAction = true

    var body: some View {
        Playground {
            if hasAction {
                IMEmptyState(
                    title,
                    systemImage: icon.symbol,
                    description: hasDescription ? Self.description : nil,
                    action: .init(title: "Compose", action: compose)
                )
            } else {
                IMEmptyState(
                    title,
                    systemImage: icon.symbol,
                    description: hasDescription ? Self.description : nil
                )
            }
        } controls: {
            IMMenuPicker("Icon", selection: $icon, options: Icon.allCases, display: \.title)
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Title")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $title, placeholder: "Title", autocapitalization: .words)
            }
            Toggle("Description", isOn: $hasDescription)
                .toggleStyle(.imRow)
            Toggle("Action", isOn: $hasAction)
                .toggleStyle(.imRow)
        } code: {
            "IMEmptyState("
            "    \(title.swiftLiteral),"
            "    systemImage: \(icon.symbol.swiftLiteral)\(trailingComma(hasDescription || hasAction))"
            if hasDescription {
                "    description: \(Self.description.swiftLiteral)\(trailingComma(hasAction))"
            }
            if hasAction {
                "    action: .init(title: \"Compose\", action: compose)"
            }
            ")"
        }
    }

    private static let description = "New messages will appear here."

    private func trailingComma(_ more: Bool) -> String { more ? "," : "" }

    enum Icon: CaseIterable {
        case tray, search, photo, person

        var title: String {
            switch self {
            case .tray: "Tray"
            case .search: "Magnifier"
            case .photo: "Photos"
            case .person: "People"
            }
        }

        var symbol: String {
            switch self {
            case .tray: "tray"
            case .search: "magnifyingglass"
            case .photo: "photo.on.rectangle"
            case .person: "person.2"
            }
        }
    }
}
