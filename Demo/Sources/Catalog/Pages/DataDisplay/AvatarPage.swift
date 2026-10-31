import SwiftUI
import iOSMtrls

struct AvatarPage: View {
    static let entry = ComponentEntry(
        id: "avatar",
        category: .dataDisplay,
        title: "Avatar",
        summary: "Profile image with an initials fallback",
        systemImage: "person.crop.circle",
        keywords: ["IMAvatar", "profile", "initials", "user", "photo", "circle", "square"],
        related: ["remoteImage", "badge", "timeline", "socialScene"]
    ) { AvatarPage() }

    var body: some View {
        ComponentPage(Self.entry, parameters: Self.parameters, accessibility: Self.accessibility) {
            PreviewAvatars()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.imBlock)
                .background(IMTheme.Surface.primary)
        } card: {
            PreviewAvatars()
                .frame(maxWidth: .infinity, alignment: .leading)
                .imCard(padding: .imBlock)
        } playground: {
            AvatarPlayground()
        } examples: {
            ExampleGroup("Variants") {
                ExamplePair("Photo") {
                    // example: Photo / Flat
                    IMAvatar(
                        url: URL(string: "https://picsum.photos/seed/ada/200"),
                        name: "Ada Lovelace"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Photo / Card
                    IMAvatar(
                        url: URL(string: "https://picsum.photos/seed/ada/200"),
                        name: "Ada Lovelace"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Initials from a name") {
                    // example: Initials from a name / Flat
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Katherine Johnson")
                        IMAvatar(url: nil, name: "Linus")
                        IMAvatar(url: nil, name: "Margaret Heafield Hamilton")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Initials from a name / Card
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Katherine Johnson")
                        IMAvatar(url: nil, name: "Linus")
                        IMAvatar(url: nil, name: "Margaret Heafield Hamilton")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("No name") {
                    // example: No name / Flat
                    IMAvatar(url: nil)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: No name / Card
                    IMAvatar(url: nil)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Sizes") {
                ExamplePair("Large, medium, small") {
                    // example: Large, medium, small / Flat
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .lg)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .md)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .sm)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Large, medium, small / Card
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .lg)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .md)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .sm)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Shapes") {
                ExamplePair("Rounded squares") {
                    // example: Rounded squares / Flat
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.lg))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.md))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.sm))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Rounded squares / Card
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.lg))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.md))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.sm))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                    // end example
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("With an unread badge") {
                    // example: With an unread badge / Flat
                    IMAvatar(url: nil, name: "Alan Turing", size: .lg)
                        .imBadge(count: 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: With an unread badge / Card
                    IMAvatar(url: nil, name: "Alan Turing", size: .lg)
                        .imBadge(count: 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                    // end example
                }
                ExamplePair("Matching placeholder") {
                    // example: Matching placeholder / Flat
                    Circle()
                        .fill(IMTheme.neutralFill)
                        .frame(
                            width: IMAvatar.Size.lg.diameter,
                            height: IMAvatar.Size.lg.diameter
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                    // end example
                } card: {
                    // example: Matching placeholder / Card
                    Circle()
                        .fill(IMTheme.neutralFill)
                        .frame(
                            width: IMAvatar.Size.lg.diameter,
                            height: IMAvatar.Size.lg.diameter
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
            "Image source. `nil`, loading, and failure all show the fallback."
        ),
        .init(
            "name", type: "String?", default: "nil",
            "The person's full name. The fallback shows the first letter of up to two words and hashes the whole string into a stable fill color; it's also the avatar's accessibility label. `nil` shows a person glyph."
        ),
        .init(
            "size", type: "IMAvatar.Size", default: ".md",
            "Diameter preset: `.lg` (64 pt), `.md` (44 pt), or `.sm` (32 pt). `size.diameter` is public for matching placeholders."
        ),
        .init(
            "shape", type: "IMAvatar.Shape", default: ".circle",
            "`.circle` or `.square(cornerRadius:)`. Pass an `IMTheme.Radius` value so squares stay on the radius scale."
        ),
    ]

    static let accessibility: [AccessibilityNote] = [
        .voiceOver("With a `name`, the avatar is one image labeled with that name, whether the photo or the initials are showing. With no name it adds no label of its own; give it one with `.accessibilityLabel`, or hide it with `.accessibilityHidden(true)` when an adjacent `Text` already names the person."),
        .dynamicType("The diameter and initials are fixed point sizes and do not scale with text size."),
        .contrast("Initials are white on a mid-pastel fill, and a hairline outline separates the avatar from its surface."),
        .reduceMotion("No motion."),
    ]
}

private func photoURL(seed: String) -> URL? {
    URL(string: "https://picsum.photos/seed/\(seed)/200")
}

private struct PreviewAvatars: View {
    var body: some View {
        HStack(spacing: IMTheme.Spacing.md) {
            IMAvatar(url: photoURL(seed: "ada"), name: "Ada Lovelace", size: .lg)
            IMAvatar(url: nil, name: "Grace Hopper", size: .lg)
            IMAvatar(url: nil, name: "Alan Turing", size: .lg)
        }
    }
}

/// Photo or initials, size, shape, and name, live.
private struct AvatarPlayground: View {
    @State private var source = Source.initials
    @State private var size = Size.lg
    @State private var shape = Shape.circle
    @State private var name = "Ada Lovelace"

    var body: some View {
        Playground {
            IMAvatar(
                url: source == .photo ? photoURL(seed: "ada") : nil,
                name: name.isEmpty ? nil : name,
                size: size.value,
                shape: shape.value
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .imCard(padding: .imBlock)
        } controls: {
            PlaygroundRow("Source") {
                IMSegmentedControl(
                    selection: $source,
                    options: Source.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Size") {
                IMSegmentedControl(
                    selection: $size,
                    options: Size.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            PlaygroundRow("Shape") {
                IMSegmentedControl(
                    selection: $shape,
                    options: Shape.allCases.map { .init(label: $0.title, value: $0) }
                )
            }
            VStack(alignment: .leading, spacing: 0) {
                IMFieldLabel("Name")
                    .padding(.top, IMTheme.Spacing.md)
                IMTextField(text: $name, placeholder: "Full name", autocapitalization: .words)
            }
        } code: {
            codeText
        }
    }

    private var codeText: String {
        var args = [
            source == .photo ? "url: URL(string: \"https://picsum.photos/seed/ada/200\")" : "url: nil",
            "name: \(name.isEmpty ? "nil" : name.swiftLiteral)",
        ]
        if let argument = size.argument { args.append(argument) }
        if let argument = shape.argument { args.append(argument) }
        return "IMAvatar(\n" + args.map { "    " + $0 }.joined(separator: ",\n") + "\n)"
    }

    enum Source: CaseIterable {
        case initials, photo

        var title: String { self == .photo ? "Photo" : "Initials" }
    }

    enum Size: CaseIterable {
        case lg, md, sm

        var title: String {
            switch self {
            case .lg: "Large"
            case .md: "Medium"
            case .sm: "Small"
            }
        }

        var value: IMAvatar.Size {
            switch self {
            case .lg: .lg
            case .md: .md
            case .sm: .sm
            }
        }

        /// `nil` at the default (`.md`).
        var argument: String? {
            switch self {
            case .lg: "size: .lg"
            case .md: nil
            case .sm: "size: .sm"
            }
        }
    }

    enum Shape: CaseIterable {
        case circle, small, medium

        var title: String {
            switch self {
            case .circle: "Circle"
            case .small: "Square S"
            case .medium: "Square M"
            }
        }

        var value: IMAvatar.Shape {
            switch self {
            case .circle: .circle
            case .small: .square(cornerRadius: IMTheme.Radius.sm)
            case .medium: .square(cornerRadius: IMTheme.Radius.md)
            }
        }

        /// `nil` at the default (`.circle`).
        var argument: String? {
            switch self {
            case .circle: nil
            case .small: "shape: .square(cornerRadius: IMTheme.Radius.sm)"
            case .medium: "shape: .square(cornerRadius: IMTheme.Radius.md)"
            }
        }
    }
}
