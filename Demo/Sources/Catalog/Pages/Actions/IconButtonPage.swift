import SwiftUI
import iOSMtrls

struct IconButtonPage: View {
    static let entry = ComponentEntry(
        id: "iconButton",
        category: .actions,
        title: "Icon Button",
        summary: "Bare SF Symbol with a proper tap target",
        systemImage: "play.circle",
        keywords: ["IMIconButton", "IMIconButtonSize", "glyph", "transport", "badge", "active", "muted", "toggle", "text", "speed", "on", "sleep timer", "imPickerSpotlight", "IMPickerOptions"]
    ) { IconButtonPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewControls()
                .padding(IMTheme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .background(IMTheme.Surface.primary)
        } loaded: {
            NowPlayingCard()
        }
    }

}

// Stand-ins for your own actions.
private func previous() {}
private func play() {}
private func next() {}
private func repeatOne() {}
private func openAirPlay() {}

private struct PreviewControls: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.lg) {
            IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous", action: previous)
            IMIconButton(systemImage: "play.fill", size: .large, accessibilityLabel: "Play", action: play)
            IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next", action: next)
        }
    }
}

private struct NowPlayingCard: View {
    @State private var isShuffling = false
    @State private var speed = 0
    @State private var choosingSpeed = false
    @State private var sleepTimerRuns = false

    /// Playback speeds as shown and as spoken.
    private static let speeds = [
        ("1×", "1 times"), ("1.25×", "1.25 times"), ("1.5×", "1.5 times"), ("2×", "2 times"),
    ]

    var body: some View {
        VStack(spacing: IMTheme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Harbor Lights")
                        .font(.headline)
                        .foregroundStyle(IMTheme.Text.primary)
                    Text("The Tides")
                        .font(.caption)
                        .foregroundStyle(IMTheme.Text.secondary)
                }
                Spacer()
                IMIconButton(
                    label: Self.speeds[speed].0,
                    size: .small,
                    accessibilityLabel: "Playback speed, \(Self.speeds[speed].1)"
                ) {
                    choosingSpeed = true
                }
                .imPickerSpotlight(isPresented: $choosingSpeed, title: "Playback speed") {
                    IMPickerOptions(selection: $speed, options: Array(Self.speeds.indices)) { Self.speeds[$0].0 }
                }
                IMIconButton(systemImage: "moon.zzz", size: .small, isOn: sleepTimerRuns, accessibilityLabel: "Sleep timer") {
                    sleepTimerRuns.toggle()
                }
                IMIconButton(systemImage: "airplayaudio", accessibilityLabel: "AirPlay unavailable", action: openAirPlay)
                    .disabled(true)
            }

            HStack(spacing: IMTheme.Spacing.md) {
                IMIconButton(
                    systemImage: "shuffle",
                    size: .small,
                    active: isShuffling,
                    accessibilityLabel: isShuffling ? "Shuffle on" : "Shuffle off"
                ) {
                    isShuffling.toggle()
                }
                IMIconButton(systemImage: "backward.fill", accessibilityLabel: "Previous", action: previous)
                IMIconButton(systemImage: "pause.fill", size: .large, accessibilityLabel: "Pause", action: play)
                IMIconButton(systemImage: "forward.fill", accessibilityLabel: "Next", action: next)
                IMIconButton(systemImage: "repeat", size: .small, badge: .count(1), accessibilityLabel: "Repeat one", action: repeatOne)
            }
        }
        .padding(IMTheme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .imCard()
    }
}
