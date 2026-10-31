import SwiftUI
import iOSMtrls

struct BackdropBlurPage: View {
    static let entry = ComponentEntry(
        id: "backdropBlur",
        category: .overlays,
        title: "Backdrop Blur",
        summary: "Pure Gaussian blur with no tint",
        systemImage: "aqi.medium",
        keywords: ["IMBackdropBlur", "blur", "gaussian", "frosted", "material", "radius"],
        related: ["pausedBackdrop", "actionsOverlay", "alert", "galleryScene"]
    ) { BackdropBlurPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            CrispAndBlurred(radius: IMTheme.Overlay.blurRadius)
        } playground: {
            BackdropBlurPlayground()
        } examples: {
            ExampleGroup("Variants") {
                Example("Crisp and blurred") {
                    // example: Crisp and blurred
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/400"), size: 140)

                        ZStack {
                            IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/400"), size: 140)
                            IMBackdropBlur()
                        }
                        .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
                    }
                    // end example
                }
                Example("Heavier blur") {
                    // example: Heavier blur
                    ZStack {
                        IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/400"), size: 140)
                        IMBackdropBlur(radius: 40)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
                    // end example
                }
            }

            ExampleGroup("Composition") {
                Example("Foreground over the blur") {
                    // example: Foreground over the blur
                    ZStack {
                        IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/400"), size: 180)
                        IMBackdropBlur()
                        Text("Now Playing")
                            .font(.headline)
                            .foregroundStyle(.white)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "radius", type: "CGFloat", default: "IMTheme.Overlay.blurRadius",
            "Gaussian blur radius in points (20 by default). Larger values blur more. It renders only the blur, with no adaptive gray tint, so the substrate's own brightness comes through."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("It's a decorative effect view with no content of its own. Anything you stack above it is read normally; the blurred substrate beneath still is too, so hide it if it's decorative."),
        .dynamicType("Not applicable. It fills whatever frame it's given."),
        .reduceMotion("No motion."),
        .contrast("Blur lowers detail but not brightness. Put text over a blurred area on a scrim, or check its contrast against the substrate."),
    ]
}

/// The default blur next to its source, live.
private struct CrispAndBlurred: View {
    let radius: CGFloat

    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/400"), size: 140)
            ZStack {
                IMRemoteImage(url: URL(string: "https://picsum.photos/seed/harbor/400"), size: 140)
                IMBackdropBlur(radius: radius)
            }
            .clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.sm))
        }
    }
}

/// Radius, live.
private struct BackdropBlurPlayground: View {
    @State private var radius = 20.0

    var body: some View {
        Playground {
            CrispAndBlurred(radius: radius)
        } controls: {
            IMSlider(value: $radius, in: 0...60, label: "Radius")
        } code: {
            "ZStack {"
            "    IMRemoteImage(url: photoURL, size: 140)"
            "    IMBackdropBlur(radius: \(Int(radius)))"
            "}"
            ".clipShape(RoundedRectangle(cornerRadius: IMTheme.Radius.sm))"
        }
    }
}
