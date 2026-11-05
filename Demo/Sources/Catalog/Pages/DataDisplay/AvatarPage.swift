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
        } examples: {
            ExampleGroup("Variants") {
                ExamplePair("Photo") {
                    IMAvatar(
                        url: URL(string: "https://picsum.photos/seed/ada/200"),
                        name: "Ada Lovelace"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                } card: {
                    IMAvatar(
                        url: URL(string: "https://picsum.photos/seed/ada/200"),
                        name: "Ada Lovelace"
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                }
                ExamplePair("Initials from a name") {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Katherine Johnson")
                        IMAvatar(url: nil, name: "Linus")
                        IMAvatar(url: nil, name: "Margaret Heafield Hamilton")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                } card: {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Katherine Johnson")
                        IMAvatar(url: nil, name: "Linus")
                        IMAvatar(url: nil, name: "Margaret Heafield Hamilton")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                }
                ExamplePair("No name") {
                    IMAvatar(url: nil)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                } card: {
                    IMAvatar(url: nil)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                }
            }

            ExampleGroup("Sizes") {
                ExamplePair("Large, medium, small") {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .lg)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .md)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .sm)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                } card: {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .lg)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .md)
                        IMAvatar(url: nil, name: "Ada Lovelace", size: .sm)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                }
            }

            ExampleGroup("Shapes") {
                ExamplePair("Rounded squares") {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.lg))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.md))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.sm))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.imBlock)
                    .background(IMTheme.Surface.primary)
                } card: {
                    HStack(spacing: IMTheme.Spacing.md) {
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.lg))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.md))
                        IMAvatar(url: nil, name: "Grace Hopper", size: .lg, shape: .square(cornerRadius: IMTheme.Radius.sm))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .imCard(padding: .imBlock)
                }
            }

            ExampleGroup("Composition") {
                ExamplePair("With an unread badge") {
                    IMAvatar(url: nil, name: "Alan Turing", size: .lg)
                        .imBadge(count: 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                } card: {
                    IMAvatar(url: nil, name: "Alan Turing", size: .lg)
                        .imBadge(count: 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
                }
                ExamplePair("Matching placeholder") {
                    Circle()
                        .fill(IMTheme.neutralFill)
                        .frame(
                            width: IMAvatar.Size.lg.diameter,
                            height: IMAvatar.Size.lg.diameter
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.imBlock)
                        .background(IMTheme.Surface.primary)
                } card: {
                    Circle()
                        .fill(IMTheme.neutralFill)
                        .frame(
                            width: IMAvatar.Size.lg.diameter,
                            height: IMAvatar.Size.lg.diameter
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .imCard(padding: .imBlock)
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
