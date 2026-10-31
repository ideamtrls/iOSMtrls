import SwiftUI
import iOSMtrls

struct ToastPage: View {
    static let entry = ComponentEntry(
        id: "toast",
        category: .feedback,
        title: "Toast",
        summary: "Small neutral pill for quick confirmations",
        systemImage: "capsule.bottomhalf.filled",
        keywords: ["imToast", "IMToast", "IMToast.Item", "IMToast.Anchor", "snackbar", "confirmation", "copied", "transient"],
        related: ["banner", "alert", "loadingOverlay", "galleryScene"]
    ) { ToastPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            OverlayDemoLauncher("Open Toast Demo") { ShareScreen() }
        } playground: {
            ToastPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Text only") {
                    OverlayDemoLauncher { TasksScreen() }
                }
                Example("With an icon") {
                    OverlayDemoLauncher { ShareScreen() }
                }
                Example("Longer duration") {
                    OverlayDemoLauncher { QueueScreen() }
                }
            }

            ExampleGroup("Anchors") {
                Example("Center") {
                    OverlayDemoLauncher { DraftScreen() }
                }
                Example("Trailing corner") {
                    OverlayDemoLauncher { FavoritesScreen() }
                }
                Example("Leading corner") {
                    OverlayDemoLauncher { ReaderScreen() }
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imToast(item:anchor:)", type: "Binding<IMToast.Item?>",
            "Presents a toast while the binding is non-nil and clears it on dismissal. Attach it to the scene-root view so the toast sits at screen level."
        ),
        .init(
            "anchor", type: "IMToast.Anchor", default: ".center",
            "Where the pill rides along the bottom edge: `.center`, `.leading`, or `.trailing`. The corner anchors keep centered content clear."
        ),
        .init(
            "id", type: "UUID", default: "UUID()",
            "Identity of the presentation. A new item with a new id replaces the toast and restarts the timer."
        ),
        .init("text", type: "String", "The single line shown in the pill."),
        .init(
            "systemImage", type: "String?", default: "nil",
            "Optional SF Symbol shown before the text."
        ),
        .init(
            "duration", type: "Duration", default: ".seconds(2)",
            "How long the toast stays before dismissing itself."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The toast is a plain element: VoiceOver reads the text. Tapping it, or swiping down, dismisses it. It leaves after two seconds by default, so use it only for confirmations that don't need to be heard."),
        .dynamicType("The text scales with text size and the pill grows to fit."),
        .reduceMotion("The slide-up from the bottom becomes a cross-dissolve, and the spring softens to a gentle ease."),
    ]
}

// MARK: - Examples

// example: Text only
private struct TasksScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Mark as Done") {
            toast = IMToast.Item(text: "Marked as done")
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast)
    }
}
// end example

// example: With an icon
private struct ShareScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Copy Link") {
            toast = IMToast.Item(text: "Link copied", systemImage: "link")
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast)
    }
}
// end example

// example: Longer duration
private struct QueueScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Add to Queue") {
            toast = IMToast.Item(
                text: "Added to queue",
                systemImage: "text.badge.plus",
                duration: .seconds(4)
            )
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast)
    }
}
// end example

// example: Center
private struct DraftScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Save Draft") {
            toast = IMToast.Item(text: "Draft saved", systemImage: "checkmark")
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast, anchor: .center)
    }
}
// end example

// example: Trailing corner
private struct FavoritesScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Favorite") {
            toast = IMToast.Item(text: "Added to favorites", systemImage: "heart.fill")
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast, anchor: .trailing)
    }
}
// end example

// example: Leading corner
private struct ReaderScreen: View {
    @State private var toast: IMToast.Item?

    var body: some View {
        Button("Bookmark") {
            toast = IMToast.Item(text: "Bookmarked", systemImage: "bookmark.fill")
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imToast(item: $toast, anchor: .leading)
    }
}
// end example

// MARK: - Playground

/// Anchor, text, icon, and duration, live. The launched screen and the
/// generated code are built from the same values.
private struct ToastPlayground: View {
    @State private var choice = Choice.center
    @State private var text = "Link copied"
    @State private var hasIcon = true
    @State private var seconds = 2

    var body: some View {
        Playground {
            OverlayDemoLauncher {
                PlaygroundScreen(
                    text: text,
                    systemImage: hasIcon ? "link" : nil,
                    duration: .seconds(seconds),
                    anchor: choice.value
                )
            }
        } controls: {
            PlaygroundRow("Anchor") {
                IMSegmentedControl(
                    selection: $choice,
                    options: Choice.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Text")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $text, placeholder: "Toast text", autocapitalization: .sentences)
            }
            Toggle("Icon", isOn: $hasIcon)
                .toggleStyle(.imRow)
            IMStepper("Duration (seconds)", value: $seconds, in: 1...10)
        } code: {
            "struct ConfirmationScreen: View {"
            "    @State private var toast: IMToast.Item?"
            ""
            "    var body: some View {"
            "        Button(\"Show Toast\") {"
            "            toast = IMToast.Item("
            "                text: \(text.swiftLiteral)\(trailingComma(hasIcon || seconds != 2))"
            if hasIcon {
                "                systemImage: \"link\"\(trailingComma(seconds != 2))"
            }
            if seconds != 2 {
                "                duration: .seconds(\(seconds))"
            }
            "            )"
            "        }"
            "        .buttonStyle(.imPrimary)"
            "        .padding(IMTheme.Spacing.lg)"
            "        .frame(maxWidth: .infinity, maxHeight: .infinity)"
            if choice == .center {
                "        .imToast(item: $toast)"
            } else {
                "        .imToast(item: $toast, anchor: .\(choice.accessor))"
            }
            "    }"
            "}"
        }
    }

    private func trailingComma(_ more: Bool) -> String { more ? "," : "" }

    /// The generated code's screen, live.
    private struct PlaygroundScreen: View {
        let text: String
        let systemImage: String?
        let duration: Duration
        let anchor: IMToast.Anchor

        @State private var toast: IMToast.Item?

        var body: some View {
            Button("Show Toast") {
                toast = IMToast.Item(text: text, systemImage: systemImage, duration: duration)
            }
            .buttonStyle(.imPrimary)
            .padding(IMTheme.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .imToast(item: $toast, anchor: anchor)
        }
    }

    enum Choice: CaseIterable {
        case leading, center, trailing

        var title: String {
            switch self {
            case .leading: "Leading"
            case .center: "Center"
            case .trailing: "Trailing"
            }
        }

        var accessor: String {
            switch self {
            case .leading: "leading"
            case .center: "center"
            case .trailing: "trailing"
            }
        }

        var value: IMToast.Anchor {
            switch self {
            case .leading: .leading
            case .center: .center
            case .trailing: .trailing
            }
        }
    }
}
