import SwiftUI
import iOSMtrls

struct PausedBackdropPage: View {
    static let entry = ComponentEntry(
        id: "pausedBackdrop",
        category: .overlays,
        title: "Paused Backdrop",
        summary: "Blur and scrim that still a substrate",
        systemImage: "pause.rectangle",
        keywords: ["imPausedBackdrop", "IMPausedScrim", "modal", "page", "crossfading", "blur", "scrim", "substrate"],
        related: ["backdropBlur", "actionsOverlay", "alert", "galleryScene", "nowPlayingScene"]
    ) { PausedBackdropPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PausedPreview(scrim: .modal, blurRadius: IMTheme.Overlay.blurRadius)
        } playground: {
            PausedBackdropPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Modal scrim") {
                    // example: Modal scrim
                    ZStack {
                        Color.clear
                            .overlay {
                                IMRemoteImage(url: URL(string: "https://picsum.photos/seed/orchard/600"), size: 300)
                            }
                            .imPausedBackdrop(.modal)
                        Text("Paused")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg))
                    // end example
                }
                Example("Page wash") {
                    // example: Page wash
                    ZStack {
                        Color.clear
                            .overlay {
                                IMRemoteImage(url: URL(string: "https://picsum.photos/seed/orchard/600"), size: 300)
                            }
                            .imPausedBackdrop(.page)
                        Text("Photo detail")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(IMTheme.Text.primary)
                    }
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg))
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Crossfading substrates") {
                    CrossfadingBackdrop()
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "scrim", type: "IMPausedScrim", default: ".modal",
            "`.modal` is the standard modal backdrop: blur plus a dark scrim, dark mode only. `.page` is the photo-detail wash: blur plus a page-colored tint at 55%, so the substrate's color bleeds through."
        ),
        .init(
            "blurRadius", type: "CGFloat", default: "IMTheme.Overlay.blurRadius",
            "Gaussian blur radius in points."
        ),
        .init(
            "crossfading", type: "some Hashable", default: "none",
            "Second form only: the identity of the current substrate. When it changes, the receiver cross-dissolves to its new content behind the stable blur. The call site writes no animation code."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("The backdrop is decorative and non-interactive, so it adds nothing to the VoiceOver tree. Foreground views you stack above it read normally; hide the substrate if it's purely decorative."),
        .dynamicType("Not applicable. It fills the receiver and ignores the safe area."),
        .reduceMotion("The `crossfading:` form swaps the substrate instantly instead of dissolving. The static form has no motion."),
        .contrast("Put readable foreground text on `.modal` (the scrim lowers the substrate's brightness) rather than `.page`, which keeps the photo's color."),
    ]
}

// MARK: - Examples

// example: Crossfading substrates
private struct CrossfadingBackdrop: View {
    @State private var photo = 0
    private let seeds = ["orchard", "harbor", "glacier"]

    var body: some View {
        ZStack {
            Color.clear
                .overlay {
                    IMRemoteImage(
                        url: URL(string: "https://picsum.photos/seed/\(seeds[photo])/600"),
                        size: 300
                    )
                }
                .imPausedBackdrop(.modal, crossfading: photo)
            Button("Next Photo") { photo = (photo + 1) % seeds.count }
                .buttonStyle(.imSecondary)
                .fixedSize()
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg))
    }
}
// end example

/// Preview and playground share this view.
private struct PausedPreview: View {
    let scrim: IMPausedScrim
    let blurRadius: CGFloat

    var body: some View {
        ZStack {
            Color.clear
                .overlay {
                    IMRemoteImage(url: URL(string: "https://picsum.photos/seed/orchard/600"), size: 300)
                }
                .imPausedBackdrop(scrim, blurRadius: blurRadius)
            Text("Paused")
                .font(.title2.weight(.semibold))
                .foregroundStyle(scrim == .modal ? Color.white : IMTheme.Text.primary)
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.lg))
    }
}

/// Scrim and blur radius, live.
private struct PausedBackdropPlayground: View {
    @State private var scrim = IMPausedScrim.modal
    @State private var blurRadius = IMTheme.Overlay.blurRadius

    var body: some View {
        Playground {
            PausedPreview(scrim: scrim, blurRadius: blurRadius)
        } controls: {
            PlaygroundRow("Scrim") {
                IMSegmentedControl(
                    selection: $scrim,
                    options: [
                        .init(label: "Modal", value: IMPausedScrim.modal),
                        .init(label: "Page", value: IMPausedScrim.page),
                    ]
                )
            }
            IMSlider(value: $blurRadius.asDouble, in: 0...60, label: "Blur radius")
        } code: {
            "photo"
            if scrim == .page {
                ".imPausedBackdrop(.page, blurRadius: \(Int(blurRadius)))"
            } else {
                ".imPausedBackdrop(blurRadius: \(Int(blurRadius)))"
            }
        }
    }
}

private extension Binding where Value == CGFloat {
    var asDouble: Binding<Double> {
        Binding<Double>(get: { Double(wrappedValue) }, set: { wrappedValue = CGFloat($0) })
    }
}
