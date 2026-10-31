import SwiftUI
import iOSMtrls

struct RemoteImagePage: View {
    static let entry = ComponentEntry(
        id: "remoteImage",
        category: .dataDisplay,
        title: "Remote Image",
        summary: "Cached async image with a fallback",
        systemImage: "photo",
        keywords: ["IMRemoteImage", "IMRemoteImageFallback", "AsyncImage", "url", "thumbnail", "placeholder", "cache"],
        related: ["avatar", "carousel", "skeleton", "galleryScene"]
    ) { RemoteImagePage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewRemoteImage()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewRemoteImage()
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
        } playground: {
            RemoteImagePlayground()
        } examples: {
            ExampleGroup("Variants") {
                ExamplePair("Loaded image") {
                    // example: Loaded image / Flat
                    IMRemoteImage(
                        url: URL(string: "https://picsum.photos/seed/mountain/400"),
                        size: 120
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Loaded image / Card
                    IMRemoteImage(
                        url: URL(string: "https://picsum.photos/seed/mountain/400"),
                        size: 120
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Fallback when the URL is missing") {
                    // example: Fallback when the URL is missing / Flat
                    IMRemoteImage(url: nil, size: 120)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Fallback when the URL is missing / Card
                    IMRemoteImage(url: nil, size: 120)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Custom fallback symbol") {
                    // example: Custom fallback symbol / Flat
                    IMRemoteImage(url: nil, size: 120, fallbackSystemImage: "mountain.2")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Custom fallback symbol / Card
                    IMRemoteImage(url: nil, size: 120, fallbackSystemImage: "mountain.2")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Custom fallback view") {
                    // example: Custom fallback view / Flat
                    IMRemoteImage(url: nil, size: 120) {
                        ZStack {
                            IMTheme.neutralFill
                            Text("No cover")
                                .font(.caption)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Custom fallback view / Card
                    IMRemoteImage(url: nil, size: 120) {
                        ZStack {
                            IMTheme.neutralFill
                            Text("No cover")
                                .font(.caption)
                                .foregroundStyle(IMTheme.Text.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Sizes") {
                ExamplePair("Corner radius and size") {
                    // example: Corner radius and size / Flat
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMRemoteImage(
                            url: URL(string: "https://picsum.photos/seed/mountain/400"),
                            size: 96,
                            cornerRadius: IMTheme.Radius.lg
                        )
                        IMRemoteImage(
                            url: URL(string: "https://picsum.photos/seed/mountain/400"),
                            size: 64,
                            cornerRadius: IMTheme.Radius.md
                        )
                        IMRemoteImage(
                            url: URL(string: "https://picsum.photos/seed/mountain/400"),
                            size: 40,
                            cornerRadius: IMTheme.Radius.sm
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Corner radius and size / Card
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMRemoteImage(
                            url: URL(string: "https://picsum.photos/seed/mountain/400"),
                            size: 96,
                            cornerRadius: IMTheme.Radius.lg
                        )
                        IMRemoteImage(
                            url: URL(string: "https://picsum.photos/seed/mountain/400"),
                            size: 64,
                            cornerRadius: IMTheme.Radius.md
                        )
                        IMRemoteImage(
                            url: URL(string: "https://picsum.photos/seed/mountain/400"),
                            size: 40,
                            cornerRadius: IMTheme.Radius.sm
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Content") {
                ExamplePair("Fit instead of fill") {
                    // example: Fit instead of fill / Flat
                    IMRemoteImage(
                        url: URL(string: "https://picsum.photos/seed/mountain/600/300"),
                        size: 120,
                        contentMode: .fit
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Fit instead of fill / Card
                    IMRemoteImage(
                        url: URL(string: "https://picsum.photos/seed/mountain/600/300"),
                        size: 120,
                        contentMode: .fit
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Accessibility label") {
                    // example: Accessibility label / Flat
                    IMRemoteImage(
                        url: URL(string: "https://picsum.photos/seed/mountain/400"),
                        size: 120,
                        accessibilityLabel: "Snow-capped mountain at sunrise"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Accessibility label / Card
                    IMRemoteImage(
                        url: URL(string: "https://picsum.photos/seed/mountain/400"),
                        size: 120,
                        accessibilityLabel: "Snow-capped mountain at sunrise"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }
        }
    }

    static let parameters: [ComponentParameter] = [
        .init(
            "url", type: "URL?",
            "Image source. `nil`, loading, and failure all show the fallback; a failed load retries when the view reappears."
        ),
        .init(
            "size", type: "CGFloat",
            "Edge length of the square frame, in points."
        ),
        .init(
            "cornerRadius", type: "CGFloat?", default: "nil",
            "Corner radius of the clip. `nil` uses the token set's `radius.sm`."
        ),
        .init(
            "contentMode", type: "ContentMode", default: ".fill",
            "`.fill` crops to the square; `.fit` letterboxes the whole image."
        ),
        .init(
            "fallbackSystemImage", type: "String", default: "\"photo\"",
            "Symbol for the default fallback glyph, centered on a faint wash."
        ),
        .init(
            "accessibilityLabel", type: "String?", default: "nil",
            "What VoiceOver reads for the picture, loaded or not. `nil` treats the image as decorative and hides it from VoiceOver."
        ),
        .init(
            "fallback", type: "() -> some View",
            "Trailing builder form: any fallback view, built once. Replaces `fallbackSystemImage`."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("With `accessibilityLabel`, the frame is one image VoiceOver reads by that label, whether the photo or the fallback is showing. Without it, the image is decorative and hidden from VoiceOver."),
        .dynamicType("The frame is a fixed point size and does not scale with text size."),
        .reduceMotion("No motion. The image appears when it loads, and a cached image shows on the first frame."),
    ]
}

private let mountainURL = URL(string: "https://picsum.photos/seed/mountain/400")

/// Source, size, corner radius, and content mode, live.
private struct RemoteImagePlayground: View {
    @State private var loadsImage = true
    @State private var size = 140
    @State private var rounded = true
    @State private var fits = false

    var body: some View {
        Playground {
            IMRemoteImage(
                url: loadsImage ? mountainURL : nil,
                size: CGFloat(size),
                cornerRadius: rounded ? IMTheme.Radius.lg : nil,
                contentMode: fits ? .fit : .fill
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: .imBlock)
        } controls: {
            Toggle("Load image", isOn: $loadsImage)
                .toggleStyle(.imRow)
            Toggle("Large corner radius", isOn: $rounded)
                .toggleStyle(.imRow)
            Toggle("Fit", isOn: $fits)
                .toggleStyle(.imRow)
            IMStepper("Size", value: $size, in: 60...200, step: 20)
        } code: {
            codeText
        }
    }

    private var codeText: String {
        var args = [
            loadsImage ? "url: URL(string: \"https://picsum.photos/seed/mountain/400\")" : "url: nil",
            "size: \(size)",
        ]
        if rounded { args.append("cornerRadius: IMTheme.Radius.lg") }
        if fits { args.append("contentMode: .fit") }
        return "IMRemoteImage(\n" + args.map { "    " + $0 }.joined(separator: ",\n") + "\n)"
    }
}

private struct PreviewRemoteImage: View {
    var body: some View {
        IMRemoteImage(url: mountainURL, size: 160, cornerRadius: IMTheme.Radius.md)
    }
}
