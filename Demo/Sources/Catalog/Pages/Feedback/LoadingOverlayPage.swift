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
private func saveChanges() async { try? await Task.sleep(for: .seconds(2)) }
private func uploadPhoto() async { try? await Task.sleep(for: .seconds(2)) }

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

private struct NewPostScreen: View {
    @State private var caption = "Morning light over the harbor"
    @State private var isUploading = false

    var body: some View {
        VStack(spacing: IMTheme.Spacing.lg) {
            IMRemoteImage(
                url: URL(string: "https://picsum.photos/seed/harbor/800"),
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
