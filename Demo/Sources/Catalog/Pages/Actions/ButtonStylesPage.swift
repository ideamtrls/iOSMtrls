import SwiftUI
import iOSMtrls

struct ButtonStylesPage: View {
    static let entry = ComponentEntry(
        id: "buttonStyles",
        category: .actions,
        title: "Button Styles",
        summary: "Primary, secondary, and ghost button styles",
        systemImage: "button.horizontal.top.press",
        keywords: ["imPrimary", "imSecondary", "imGhost", "ButtonStyle", "buttonStyle", "CTA", "destructive", "disabled", "frosted", "frost", "IMSurfaceFill"]
    ) { ButtonStylesPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewButtons()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .background(IMTheme.Surface.primary)
        } loaded: {
            PlaylistActions()
        }
    }

}

// Stand-ins for your own actions.
private func save() {}
private func saveDraft() {}
private func cancel() {}
private func play() {}
private func shuffle() {}
private func download() {}
private func share() {}
private func deletePlaylist() {}

private struct PreviewButtons: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            Button("Continue", action: save)
                .buttonStyle(.imPrimary)
            Button("Save Draft", action: saveDraft)
                .buttonStyle(.imSecondary)
            Button("Cancel", action: cancel)
                .buttonStyle(.imGhost)
        }
    }
}

private struct PlaylistActions: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            FrostedOverArt(art: .mountain) {
                IMButtonPair {
                    Button("Play", systemImage: "play.fill", action: play)
                        .buttonStyle(.imPrimary)
                    Button("Shuffle", systemImage: "shuffle", action: shuffle)
                        .buttonStyle(.imSecondary)
                }
                .padding(.top, 120)
            }

            IMButtonPair {
                Button("Download", action: download)
                    .buttonStyle(.imSecondary)
                    .disabled(true)
                Button("Share", action: share)
                    .buttonStyle(.imSecondary)
            }

            Button("Delete Playlist", role: .destructive, action: deletePlaylist)
                .buttonStyle(.imSecondary)
        }
    }
}
