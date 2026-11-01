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
        related: ["progress", "alert", "banner", "accountScene"]
    ) { LoadingOverlayPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            OverlayDemoLauncher("Open Loading Demo") { EditProfileScreen() }
        } examples: {
            ExampleGroup("Variants") {
                Example("Default message") {
                    OverlayDemoLauncher { FeedScreen() }
                }
                Example("Custom message") {
                    OverlayDemoLauncher { EditProfileScreen() }
                }
                Example("Upload") {
                    OverlayDemoLauncher { PhotoScreen() }
                }
            }
        }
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

// Stand-ins for your own async work.
private func refreshFeed() async { try? await Task.sleep(for: .seconds(2)) }
private func saveChanges() async { try? await Task.sleep(for: .seconds(2)) }
private func uploadPhoto() async { try? await Task.sleep(for: .seconds(2)) }

// MARK: - Examples

// example: Default message
private struct FeedScreen: View {
    @State private var isLoading = false

    var body: some View {
        Button("Refresh") {
            Task {
                isLoading = true
                await refreshFeed()
                isLoading = false
            }
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imLoadingOverlay(isPresented: $isLoading)
    }
}
// end example

// example: Custom message
private struct EditProfileScreen: View {
    @State private var isSaving = false

    var body: some View {
        Button("Save Changes") {
            Task {
                isSaving = true
                await saveChanges()
                isSaving = false
            }
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imLoadingOverlay(isPresented: $isSaving, message: "Saving…")
    }
}
// end example

// example: Upload
private struct PhotoScreen: View {
    @State private var isUploading = false

    var body: some View {
        Button("Upload Photo") {
            Task {
                isUploading = true
                await uploadPhoto()
                isUploading = false
            }
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imLoadingOverlay(isPresented: $isUploading, message: "Uploading photo…")
    }
}
// end example
