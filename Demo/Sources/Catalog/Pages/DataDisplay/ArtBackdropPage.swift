import SwiftUI
import iOSMtrls

struct ArtBackdropPage: View {
    static let entry = ComponentEntry(
        id: "artBackdrop",
        category: .dataDisplay,
        title: "Art Backdrop",
        summary: "Heavy, saturated blur of art behind a screen",
        systemImage: "photo.artframe",
        keywords: ["imArtBackdrop", "imArtText", "imPageBackdrop", "page backdrop", "crossfading", "blur", "saturation", "wash", "cover", "album", "artwork", "backdrop"],
        related: ["musicScene", "pausedBackdrop", "remoteImage", "panel"]
    ) { ArtBackdropPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewArt()
        } examples: {
            ExampleGroup("Variants") {
                Example("With art text") {
                    // example: With art text
                    ZStack {
                        IMRemoteImage(
                            url: URL(string: "https://picsum.photos/seed/orchard/600"),
                            cornerRadius: 0
                        )
                        .imArtBackdrop()

                        VStack(spacing: IMTheme.Spacing.xs) {
                            Text("Orchard")
                                .font(.title3.bold())
                            Text("Field Notes · 9 songs · 38 min")
                                .font(.footnote.weight(.medium))
                        }
                        .imArtText()
                    }
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Crossfading between covers") {
                    CoverBackdrop()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            ".imPageBackdrop(blur:lightWash:darkWash:)", type: "some View",
            "A picture as a whole app's background: this backdrop, lighter in light mode and darker in dark mode, with `Text.primary` on it. Lower `blur` to keep the subject recognizable, and the washes to let more show through. `crossfading:` dissolves to new content."
        ),
        .init(
            ".imArtBackdrop()", type: "some View",
            "Turns the receiver into the backdrop: blurred very heavily with opaque edges, saturated, then dimmed by a black wash that is heavier in dark mode. Apply it to a substrate that fills its frame, usually an `IMRemoteImage` with `cornerRadius: 0`."
        ),
        .init(
            ".imArtBackdrop(crossfading:)", type: "some Hashable",
            "The identity of the current substrate. When it changes, the substrate dissolves to its new content under the stable blur and wash. The call site writes no animation code."
        ),
        .init(
            ".imArtText()", type: "some View",
            "Styles text that sits on the backdrop: white with a tight and a soft black shadow. Apply it to a `Text` or a stack of them."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The backdrop is hidden from VoiceOver and never takes touches. Text you stack above it reads normally."),
        .dynamicType("The backdrop fills the screen and ignores the safe area. Art text keeps whatever font you give it, so it scales with text size."),
        .reduceMotion("The `crossfading:` form swaps the substrate instantly instead of dissolving. The static form has no motion."),
        .contrast("The wash is tuned so white art text holds 4.5:1 or better over at least 90% of the backdrop for every cover and artist photo in the Music scene, in light and dark mode. Check unusually bright art of your own."),
    ]
}

// MARK: - Examples

// example: Crossfading between covers
private struct CoverBackdrop: View {
    @State private var cover = "orchard"

    var body: some View {
        ZStack {
            IMRemoteImage(
                url: URL(string: "https://picsum.photos/seed/\(cover)/600"),
                cornerRadius: 0
            )
            .imArtBackdrop(crossfading: cover)

            VStack(spacing: IMTheme.Spacing.lg) {
                Text(cover.capitalized)
                    .font(.title3.bold())
                    .imArtText()
                IMSegmentedControl(
                    selection: $cover,
                    options: [
                        .init(label: "Orchard", value: "orchard"),
                        .init(label: "Cobalt", value: "cobalt"),
                    ]
                )
                .padding(.horizontal, IMTheme.Spacing.lg)
            }
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}
// end example

/// The Preview: one cover behind an art-text title.
private struct PreviewArt: View {
    var body: some View {
        ZStack {
            IMRemoteImage(
                url: URL(string: "https://picsum.photos/seed/cobalt/600"),
                cornerRadius: 0
            )
            .imArtBackdrop()

            VStack(spacing: IMTheme.Spacing.xs) {
                Text("Cobalt")
                    .font(.title3.bold())
                Text("Field Notes · 9 songs · 38 min")
                    .font(.footnote.weight(.medium))
            }
            .imArtText()
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg, style: .continuous))
    }
}
