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
        related: ["banner", "alert", "loadingOverlay", "photosScene"]
    ) { ToastPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            OverlayDemoLauncher("Open Toast Demo") { ShareScreen() }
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

