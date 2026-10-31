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
        ToastPageContent()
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

/// Owns the toast state and attaches `.imToast` at the page's outermost view.
/// The anchor is state too, so each example picks where its toast rides.
private struct ToastPageContent: View {
    @State private var toast: IMToast.Item?
    @State private var anchor = IMToast.Anchor.center

    var body: some View {
        ComponentPage(ToastPage.entry, parameters: ToastPage.parameters, accessibility: ToastPage.accessibility) {
            Button("Copy Link") {
                anchor = .center
                toast = IMToast.Item(text: "Link copied", systemImage: "link")
            }
            .buttonStyle(.imPrimary)
        } playground: {
            ToastPlayground(toast: $toast, anchor: $anchor)
        } examples: {
            ExampleGroup("Variants") {
                Example("Text only") {
                    // example: Text only
                    // On the screen's root view: .imToast(item: $toast)
                    Button("Mark as Done") {
                        anchor = .center
                        toast = IMToast.Item(text: "Marked as done")
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("With an icon") {
                    // example: With an icon
                    // On the screen's root view: .imToast(item: $toast)
                    Button("Copy Link") {
                        anchor = .center
                        toast = IMToast.Item(text: "Link copied", systemImage: "link")
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Longer duration") {
                    // example: Longer duration
                    // On the screen's root view: .imToast(item: $toast)
                    Button("Add to Queue") {
                        anchor = .center
                        toast = IMToast.Item(
                            text: "Added to queue",
                            systemImage: "text.badge.plus",
                            duration: .seconds(4)
                        )
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
            }

            ExampleGroup("Anchors") {
                Example("Center") {
                    // example: Center
                    // On the screen's root view: .imToast(item: $toast, anchor: anchor)
                    Button("Save Draft") {
                        anchor = .center
                        toast = IMToast.Item(text: "Draft saved", systemImage: "checkmark")
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Trailing corner") {
                    // example: Trailing corner
                    // On the screen's root view: .imToast(item: $toast, anchor: anchor)
                    Button("Favorite") {
                        anchor = .trailing
                        toast = IMToast.Item(text: "Added to favorites", systemImage: "heart.fill")
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Leading corner") {
                    // example: Leading corner
                    // On the screen's root view: .imToast(item: $toast, anchor: anchor)
                    Button("Bookmark") {
                        anchor = .leading
                        toast = IMToast.Item(text: "Bookmarked", systemImage: "bookmark.fill")
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
            }
        }
        .imToast(item: $toast, anchor: anchor)
    }
}

/// Anchor, text, icon, and duration, live.
private struct ToastPlayground: View {
    @Binding var toast: IMToast.Item?
    @Binding var anchor: IMToast.Anchor
    @State private var choice = Choice.center
    @State private var text = "Link copied"
    @State private var hasIcon = true
    @State private var seconds = 2

    var body: some View {
        Playground {
            Button("Show Toast") {
                anchor = choice.value
                toast = IMToast.Item(
                    text: text,
                    systemImage: hasIcon ? "link" : nil,
                    duration: .seconds(seconds)
                )
            }
            .buttonStyle(.imPrimary)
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
            "toast = IMToast.Item("
            "    text: \(text.swiftLiteral)\(trailingComma(hasIcon || seconds != 2))"
            if hasIcon {
                "    systemImage: \"link\"\(trailingComma(seconds != 2))"
            }
            if seconds != 2 {
                "    duration: .seconds(\(seconds))"
            }
            ")"
            ""
            "// On the screen's root view:"
            if choice == .center {
                ".imToast(item: $toast)"
            } else {
                ".imToast(item: $toast, anchor: .\(choice.accessor))"
            }
        }
    }

    private func trailingComma(_ more: Bool) -> String { more ? "," : "" }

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
