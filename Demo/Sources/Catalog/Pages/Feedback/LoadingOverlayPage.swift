import SwiftUI
import iOSMtrls

struct LoadingOverlayPage: View {
    static let entry = ComponentEntry(
        id: "loadingOverlay",
        category: .feedback,
        title: "Loading Overlay",
        summary: "Full-screen blocking spinner for async work",
        systemImage: "hourglass",
        keywords: ["imLoadingOverlay", "IMLoadingOverlay", "spinner", "blocking", "saving", "uploading", "modal", "progress"]
    ) { LoadingOverlayPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            OverlayDemoLauncher("Open Loading Demo") { EditProfileScreen() }
        } loaded: {
            OverlayDemoLauncher("Open Upload Demo") { NewPostScreen() }
        }
    }

}

// Stand-ins for your own async work.
private func work() async { try? await Task.sleep(for: .seconds(2)) }
private func uploadPhoto() async { try? await Task.sleep(for: .seconds(2)) }

private struct EditProfileScreen: View {
    @State private var isSaving = false

    var body: some View {
        Button("Show Loading Overlay") {
            Task {
                isSaving = true
                await work()
                isSaving = false
            }
        }
        .buttonStyle(.imPrimary)
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imLoadingOverlay(isPresented: $isSaving, message: "Loading…")
    }
}

private struct NewPostScreen: View {
    @State private var caption = "Morning light"
    @State private var isUploading = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMRemoteImage(
                url: CatalogArt.forest.url(for: colorScheme),
                cornerRadius: IMTheme.Radius.lg
            )
            .frame(height: 240)
            IMTextField(text: $caption, placeholder: "Caption")
                .imCard()
            Button("Share Post") {
                Task {
                    isUploading = true
                    await uploadPhoto()
                    isUploading = false
                }
            }
            .buttonStyle(.imPrimary)
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .imLoadingOverlay(isPresented: $isUploading, message: "Uploading photo…")
    }
}
