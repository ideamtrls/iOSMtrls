import SwiftUI
import iOSMtrls

struct LoadingOverlayPage: View {
    static let entry = ComponentEntry(
        id: "loadingOverlay",
        category: .feedback,
        title: "Loading Overlay",
        summary: "Full-screen blocking spinner for async work",
        systemImage: "hourglass",
        keywords: ["imLoadingOverlay", "IMLoadingOverlay", "spinner", "blocking", "saving", "uploading", "modal", "progress"],
        related: ["progress", "alert", "banner", "authScene"]
    ) { LoadingOverlayPage() }

    var body: some View {
        LoadingOverlayPageContent()
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imLoadingOverlay(isPresented:message:)", type: "Binding<Bool>",
            "Shows the overlay while `isPresented` is `true`. There is no user dismissal: set it back to `false` when the work finishes. Attach it to the scene-root view so the blur covers the whole screen."
        ),
        .init(
            "message", type: "String?", default: "nil",
            "Caption under the spinner. `nil` shows “Loading”."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The overlay is marked modal, so VoiceOver skips the content behind it and reads only the spinner's caption. It has no escape gesture on purpose: it waits on work, so make sure `isPresented` always returns to `false`, including on failure."),
        .dynamicType("The caption scales with text size; the card grows to fit."),
        .reduceMotion("The overlay fades in and out rather than moving, so it is the same with Reduce Motion on."),
    ]
}

/// Owns the loading state and attaches `.imLoadingOverlay` at the page's
/// outermost view, so the blur covers the whole screen. A `.task` stands in
/// for real work and ends the overlay after two seconds.
private struct LoadingOverlayPageContent: View {
    @State private var isLoading = false
    @State private var message: String?

    var body: some View {
        ComponentPage(LoadingOverlayPage.entry, parameters: LoadingOverlayPage.parameters, accessibility: LoadingOverlayPage.accessibility) {
            Button("Show Overlay") {
                message = nil
                isLoading = true
            }
            .buttonStyle(.imPrimary)
        } examples: {
            ExampleGroup("Variants") {
                Example("Default message") {
                    // example: Default message
                    // On the screen's root view:
                    // .imLoadingOverlay(isPresented: $isLoading, message: message)
                    Button("Refresh") {
                        message = nil
                        isLoading = true
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Custom message") {
                    // example: Custom message
                    // On the screen's root view:
                    // .imLoadingOverlay(isPresented: $isLoading, message: message)
                    Button("Save Changes") {
                        message = "Saving…"
                        isLoading = true
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
                Example("Upload") {
                    // example: Upload
                    // On the screen's root view:
                    // .imLoadingOverlay(isPresented: $isLoading, message: message)
                    Button("Upload Photo") {
                        message = "Uploading photo…"
                        isLoading = true
                    }
                    .buttonStyle(.imSecondary)
                    // end example
                }
            }
        }
        .imLoadingOverlay(isPresented: $isLoading, message: message)
        .task(id: isLoading) {
            guard isLoading else { return }
            try? await Task.sleep(for: .seconds(2))
            isLoading = false
        }
    }
}
