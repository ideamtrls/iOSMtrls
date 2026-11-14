import SwiftUI
import iOSMtrls

struct ButtonPairPage: View {
    static let entry = ComponentEntry(
        id: "buttonPair",
        category: .actions,
        title: "Button Pair",
        summary: "Two buttons that share a row or stack",
        systemImage: "rectangle.split.2x1",
        keywords: ["IMButtonPair", "pair", "split", "equal width", "stack", "Dynamic Type", "large text"]
    ) { ButtonPairPage() }

    var body: some View {
        ComponentPage(Self.entry) {
            IMButtonPair {
                Button("Play", action: play)
                    .buttonStyle(.imPrimary)
                Button("Shuffle", action: shuffle)
                    .buttonStyle(.imSecondary)
            }
        } loaded: {
            EpisodeActions()
        }
    }
}

// Stand-ins for your own actions.
private func play() {}
private func shuffle() {}
private func queue() {}
private func share() {}
private func removeDownload() {}

/// A downloaded episode: Play and Queue share a row, while Remove Download,
/// too long for half a phone's row, stacks its pair.
private struct EpisodeActions: View {
    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text("The Long Way Round")
                    .font(.headline)
                Text("Episode 42 · 38 min · Downloaded")
                    .font(.caption)
                    .foregroundStyle(IMTheme.Text.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .imRowPadding()
            .imCard()

            IMButtonPair {
                Button("Play", systemImage: "play.fill", action: play)
                    .buttonStyle(.imPrimary)
                Button("Queue", systemImage: "text.badge.plus", action: queue)
                    .buttonStyle(.imSecondary)
            }

            IMButtonPair {
                Button("Share", systemImage: "square.and.arrow.up", action: share)
                    .buttonStyle(.imSecondary)
                Button("Remove Download", systemImage: "trash", role: .destructive, action: removeDownload)
                    .buttonStyle(.imSecondary)
            }
        }
    }
}
