import SwiftUI
import iOSMtrls

struct SliderPage: View {
    static let entry = ComponentEntry(
        id: "slider",
        category: .inputs,
        title: "Slider",
        summary: "Flat row slider with icon or text ends",
        systemImage: "slider.horizontal.3",
        keywords: ["IMSlider", "IMSliderDecoration", "Slider", "range", "volume", "brightness", "scrubber"]
    ) { SliderPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewSlider()
                .background(IMTheme.Surface.primary)
        } loaded: {
            PlaybackControls()
        }
    }

}

private struct PreviewSlider: View {
    @State private var volume = 0.6

    var body: some View {
        IMSlider(value: $volume, in: 0...1, label: "Volume", leading: .icon("speaker.fill"), trailing: .icon("speaker.wave.3.fill"))
    }
}

private struct PlaybackControls: View {
    private let duration = 223
    @State private var position = 62.0
    @State private var volume = 0.6
    @State private var crossfade = 4.0

    var body: some View {
        let elapsed = Int(position.rounded())
        VStack(spacing: 0) {
            IMSlider(
                value: $position,
                in: 0...Double(duration),
                leading: .text(time(elapsed)),
                trailing: .text("−" + time(duration - elapsed)),
                accessibilityValue: "\(time(elapsed)) of \(time(duration))",
                accessibilityLabel: "Track position"
            )
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSlider(
                value: $volume,
                in: 0...1,
                leading: .icon("speaker.fill"),
                trailing: .icon("speaker.wave.3.fill"),
                accessibilityLabel: "Volume"
            )
            IMDivider(inset: IMTheme.Spacing.lg)
            IMSlider(
                value: $crossfade,
                in: 0...12,
                label: "Crossfade",
                leading: .text("Off"),
                trailing: .text("12 s"),
                accessibilityValue: "\(Int(crossfade.rounded())) seconds"
            )
        }
        .imCard()
    }

    private func time(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond))
    }
}
